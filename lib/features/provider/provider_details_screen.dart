import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/provider_card.dart';
import '../../shared/widgets/widgets.dart';

class ProviderDetailsScreen extends ConsumerWidget {
  const ProviderDetailsScreen({super.key, required this.providerId});
  final String providerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context).t;
    final scheme = Theme.of(context).colorScheme;
    final provider = ref.watch(providerDetailsProvider(providerId));
    final services = ref.watch(providerServicesProvider(providerId));

    return Scaffold(
      body: provider.when(
        data: (p) => CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 260,
              pinned: true,
              stretch: true,
              automaticallyImplyLeading: false,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: 'home-cover-$providerId',
                      child: NetImage(
                        url: p.coverUrl,
                        borderRadius: 0,
                      ),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.black45, Colors.transparent],
                        ),
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                        child: Row(
                          children: [
                            _CircleIcon(
                              icon: Icons.arrow_back_rounded,
                              onTap: () => context.pop(),
                            ),
                            const Spacer(),
                            _CircleIcon(
                              icon: p.favorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              iconColor: p.favorite
                                  ? const Color(0xFFE07856)
                                  : Colors.white,
                              onTap: () => ref
                                  .read(providersProvider.notifier)
                                  .toggleFavorite(p.id),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Container(
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              p.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          RatingStars(
                              rating: p.rating,
                              reviewsCount: p.reviewsCount),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.location_on_rounded,
                              size: 16, color: scheme.secondary),
                          const SizedBox(width: 4),
                          if (p.distanceKm != null)
                            Text(
                              '${p.distanceKm!.toStringAsFixed(1)} ${t('distance_km')}',
                              style: TextStyle(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          if (p.distanceKm != null && p.location != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6),
                              child: Text('•',
                                  style: TextStyle(
                                      color: scheme.onSurfaceVariant)),
                            ),
                          if (p.location != null)
                            Text(
                              p.location!,
                              style: TextStyle(
                                  color: scheme.onSurfaceVariant),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(t('about'),
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      Text(
                        p.bio,
                        style: TextStyle(
                          height: 1.6,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Gallery
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: SectionHeader(title: t('gallery')),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _Gallery(urls: p.gallery),
              ),
            ),
            // Services
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: SectionHeader(title: t('services')),
              ),
            ),
            services.when(
              data: (list) => SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                sliver: SliverList.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final s = list[i];
                    return ServiceTile(
                      service: s,
                      onTap: () => context.push('/booking/$providerId'),
                    );
                  },
                ),
              ),
              loading: () => const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
              error: (e, _) => const SliverToBoxAdapter(child: SizedBox()),
            ),
            // Reviews mock
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: SectionHeader(title: t('reviews')),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => _ReviewTile(review: _mockReviews[i]),
                  childCount: _mockReviews.length,
                ),
              ),
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          decoration: BoxDecoration(
            color: scheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: PrimaryButton(
            label: t('book_now'),
            icon: Icons.calendar_month_rounded,
            onPressed: () => context.push('/booking/$providerId'),
          ),
        ),
      ),
    );
  }
}

class _CircleIcon extends StatelessWidget {
  const _CircleIcon({required this.icon, this.onTap, this.iconColor});
  final IconData icon;
  final VoidCallback? onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Colors.black38,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor ?? Colors.white, size: 22),
        ),
      ),
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({required this.urls});
  final List<String> urls;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _page = 0;
  late final PageController _pc;

  @override
  void initState() {
    super.initState();
    _pc = PageController(viewportFraction: 0.92);
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.urls.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PageView.builder(
            controller: _pc,
            itemCount: widget.urls.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsetsDirectional.only(end: 10),
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.all(Radius.circular(16)),
                child: NetImage(url: widget.urls[i]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.urls.length, (i) {
            final active = i == _page;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: active ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: active
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});
  final ({String name, double rating, String text}) review;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.all(kCardRadius),
        border: Border.all(color: scheme.outlineVariant, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: scheme.secondaryContainer,
                child: Text(review.name[0],
                    style: TextStyle(color: scheme.onSecondaryContainer)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(review.name,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              RatingStars(rating: review.rating, size: 14, showValue: false),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            review.text,
            style: TextStyle(color: scheme.onSurfaceVariant, height: 1.5),
          ),
        ],
      ),
    );
  }
}

const _mockReviews = <({String name, double rating, String text})>[
  (name: 'سارة', rating: 5, text: 'خدمة ممتازة وموعد دقيق. الأجواء مريحة جداً والموظفون محترفون.'),
  (name: 'أحمد', rating: 4.5, text: 'تجربة جيدة جداً، الانتظار كان قصيراً والنتيجة فاقت توقعاتي.'),
  (name: 'نورة', rating: 5, text: 'أنصح به بشدة، التعامل راقٍ والأسعار مناسبة.'),
];
