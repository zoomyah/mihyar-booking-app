import 'package:flutter/material.dart';

import '../../core/i18n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/models.dart';
import 'widgets.dart';

/// Compact provider card used in horizontal carousels and lists.
class ProviderCard extends StatelessWidget {
  const ProviderCard({
    super.key,
    required this.provider,
    this.onTap,
    this.onFavorite,
    this.compact = false,
    this.heroTag,
  });
  final ServiceProvider provider;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;
  final bool compact;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final width = compact ? 240.0 : double.infinity;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(kCardRadius),
        child: Container(
          width: width,
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: const BorderRadius.all(kCardRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16)),
                child: Hero(
                  tag: heroTag ?? 'provider-cover-${provider.id}',
                  child: AspectRatio(
                    aspectRatio: 16 / 10,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        NetImage(url: provider.coverUrl),
                        if (onFavorite != null)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: _FavoriteChip(
                              active: provider.favorite,
                              onTap: onFavorite!,
                            ),
                          ),
                        Positioned(
                          top: 8,
                          left: 8,
                          child: _CategoryChip(
                              label: _categoryLabel(provider.category)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      provider.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    RatingStars(
                      rating: provider.rating,
                      reviewsCount: provider.reviewsCount,
                      size: 15,
                    ),
                    if (!compact && provider.bio.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        provider.bio,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                    if (provider.distanceKm != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.location_on_rounded,
                              size: 15, color: scheme.secondary),
                          const SizedBox(width: 4),
                          Text(
                            '${provider.distanceKm!.toStringAsFixed(1)} ${_kmLabel(context)}',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Icon(Icons.arrow_forward_rounded,
                              size: 18, color: scheme.primary),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _categoryLabel(String id) => switch (id) {
        'salon' => '✂',
        'dental' => '🦷',
        'general' => '✚',
        'spa' => '✿',
        'craftsman' => '🔧',
        _ => '•',
      };

  String _kmLabel(BuildContext context) {
    final l10n = L10n.of(context);
    return l10n.t('distance_km');
  }
}

class _FavoriteChip extends StatelessWidget {
  const _FavoriteChip({required this.active, required this.onTap});
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.35),
            shape: BoxShape.circle,
          ),
          child: Icon(
            active ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            color: active ? const Color(0xFFE07856) : Colors.white,
            size: 18,
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 14),
      ),
    );
  }
}

/// A service row shown in provider details and booking flow.
class ServiceTile extends StatelessWidget {
  const ServiceTile({
    super.key,
    required this.service,
    this.selected = false,
    this.onTap,
    this.trailing,
  });
  final Service service;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(kCardRadius),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? scheme.secondaryContainer.withValues(alpha: 0.5)
                : scheme.surface,
            borderRadius: const BorderRadius.all(kCardRadius),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  service.icon ?? '•',
                  style: const TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.schedule_rounded,
                            size: 14, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 3),
                        Text(
                          '${service.durationMin} ${L10n.of(context).t('min')}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (trailing != null) trailing!,
              if (trailing == null)
                Text(
                  '${service.price.toStringAsFixed(0)} ${L10n.of(context).t('sar')}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                    fontSize: 15,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Constrains content to a phone width when running on the web/desktop so the
/// app reads as a mobile app preview in Chrome.
class MobileFrame extends StatelessWidget {
  const MobileFrame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Material(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: child,
        ),
      ),
    );
  }
}
