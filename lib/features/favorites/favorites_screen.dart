import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/strings.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/provider_card.dart';
import '../../shared/widgets/widgets.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context).t;
    final async = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(t('favorites'))),
      body: async.when(
        data: (list) => list.isEmpty
            ? EmptyState(
                icon: Icons.favorite_border_rounded,
                title: t('no_favorites'),
                subtitle: t('no_favorites_sub'),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final p = list[i];
                  return ProviderCard(
                    provider: p,
                    heroTag: 'fav-cover-${p.id}',
                    onTap: () => context.push('/provider/${p.id}'),
                    onFavorite: () => ref
                        .read(providersProvider.notifier)
                        .toggleFavorite(p.id),
                  );
                },
              ),
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(
          icon: Icons.error_outline_rounded,
          title: t('error_generic'),
          subtitle: e.toString(),
        ),
      ),
    );
  }
}
