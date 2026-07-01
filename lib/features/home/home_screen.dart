import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/models.dart';
import '../../domain/repositories.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/provider_card.dart';
import '../../shared/widgets/widgets.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _search = '';
  String _category = 'all';

  @override
  void initState() {
    super.initState();
    // Kick off the first load.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(providersProvider.notifier).applyFilter();
    });
  }

  void _apply() {
    ref
        .read(providersProvider.notifier)
        .applyFilter(category: _category, search: _search);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context).t;
    final auth = ref.watch(authProvider);
    final online = ref.watch(connectivityProvider);
    final async = ref.watch(providersProvider);
    final name = auth.user?.name.split(' ').first ?? t('home_guest');

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _Header(name: name, online: online)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: _SearchField(
                  hint: t('search_hint'),
                  onChanged: (v) {
                    _search = v;
                    _apply();
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: SectionHeader(title: t('categories')),
              ),
            ),
            SliverToBoxAdapter(
              child: _CategoryChips(
                selected: _category,
                onSelected: (c) {
                  setState(() => _category = c);
                  _apply();
                },
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: SectionHeader(title: t('featured')),
              ),
            ),
            // Featured (top-rated) horizontal list
            async.maybeWhen(
              data: (list) => SliverToBoxAdapter(
                child: _FeaturedCarousel(
                  providers: [...list]..sort((a, b) => b.rating.compareTo(a.rating)),
                ),
              ),
              orElse: () => const SliverToBoxAdapter(
                child: _CarouselSkeleton(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: SectionHeader(title: t('all_providers')),
              ),
            ),
            async.when(
              data: (list) => list.isEmpty
                  ? SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        icon: Icons.search_off_rounded,
                        title: t('no_results'),
                        subtitle: t('no_results_sub'),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      sliver: SliverList.separated(
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final p = list[i];
                          return ProviderCard(
                            provider: p,
                            heroTag: 'home-cover-${p.id}',
                            onTap: () => context.push('/provider/${p.id}'),
                            onFavorite: () => ref
                                .read(providersProvider.notifier)
                                .toggleFavorite(p.id),
                          );
                        },
                      ),
                    ),
              loading: () => SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                sliver: SliverList.separated(
                  itemCount: 4,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, __) => const _CardSkeleton(),
                ),
              ),
              error: (e, _) => SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.wifi_off_rounded,
                  title: t('error_generic'),
                  subtitle: e.toString(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name, required this.online});
  final String name;
  final bool online;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = L10n.of(context).t;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${t('home_greeting')} $name',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    online ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                    size: 14,
                    color: online ? scheme.primary : scheme.error,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    online ? t('online') : t('offline'),
                    style: TextStyle(
                      fontSize: 12,
                      color: online ? scheme.primary : scheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => context.push('/profile'),
            child: CircleAvatar(
              radius: 22,
              backgroundColor: scheme.primaryContainer,
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: TextStyle(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.hint, required this.onChanged});
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.all(kCardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon:
              Icon(Icons.search_rounded, color: scheme.onSurfaceVariant),
          border: OutlineInputBorder(
            borderRadius: const BorderRadius.all(kCardRadius),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: const BorderRadius.all(kCardRadius),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: const BorderRadius.all(kCardRadius),
            borderSide: BorderSide(color: scheme.primary, width: 1.5),
          ),
          filled: true,
          fillColor: scheme.surface,
        ),
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.selected, required this.onSelected});
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context).t;
    final scheme = Theme.of(context).colorScheme;
    final items = [
      ('all', t('category_all'), null),
      ...ProviderCategory.all.map((c) => (c.id, t(c.nameKey), c.icon)),
    ];
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (id, label, icon) = items[i];
          final active = id == selected;
          return GestureDetector(
            onTap: () => onSelected(id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: active
                    ? scheme.primary
                    : scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                borderRadius: const BorderRadius.all(kPillRadius),
                border: active
                    ? null
                    : Border.all(color: scheme.outlineVariant, width: 1),
              ),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Text(icon, style: const TextStyle(fontSize: 15)),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      color: active ? scheme.onPrimary : scheme.onSurface,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FeaturedCarousel extends ConsumerWidget {
  const _FeaturedCarousel({required this.providers});
  final List<ServiceProvider> providers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final top = providers.take(5).toList();
    return SizedBox(
      height: 210,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: top.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final p = top[i];
          return SizedBox(
            width: 220,
            child: ProviderCard(
              provider: p,
              compact: true,
              heroTag: 'featured-cover-${p.id}',
              onTap: () => context.push('/provider/${p.id}'),
              onFavorite: () => ref
                  .read(providersProvider.notifier)
                  .toggleFavorite(p.id),
            ),
          );
        },
      ),
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.all(kCardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(
              width: double.infinity,
              height: 130,
              borderRadius: 0),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerBox(width: 160, height: 16),
                const SizedBox(height: 8),
                ShimmerBox(width: 90, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CarouselSkeleton extends StatelessWidget {
  const _CarouselSkeleton();
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 210,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 3,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, __) => SizedBox(
          width: 220,
          child: _CardSkeleton(),
        ),
      ),
    );
  }
}
