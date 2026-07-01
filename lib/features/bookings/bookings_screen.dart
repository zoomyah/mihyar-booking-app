import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/models.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/widgets.dart';

class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tc;

  @override
  void initState() {
    super.initState();
    _tc = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context).t;
    final scheme = Theme.of(context).colorScheme;
    final async = ref.watch(myBookingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(t('my_bookings')),
        bottom: TabBar(
          controller: _tc,
          labelColor: scheme.primary,
          unselectedLabelColor: scheme.onSurfaceVariant,
          indicatorColor: scheme.primary,
          indicatorSize: TabBarIndicatorSize.label,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          tabs: [
            Tab(text: t('upcoming')),
            Tab(text: t('past')),
          ],
        ),
      ),
      body: async.when(
        data: (list) {
          final now = DateTime.now();
          final upcoming = list
              .where((b) =>
                  !b.status.isCancelled &&
                  (b.start.isAfter(now) || b.status == BookingStatus.confirmed))
              .toList();
          final past = list
              .where((b) =>
                  b.status.isCancelled || b.start.isBefore(now))
              .toList();
          return TabBarView(
            controller: _tc,
            children: [
              _BookingsList(
                bookings: upcoming,
                emptyTitle: t('no_upcoming'),
                emptySub: t('no_upcoming_sub'),
                onAction: () => context.go('/home'),
                actionLabel: t('home'),
                cancellable: true,
              ),
              _BookingsList(
                bookings: past,
                emptyTitle: t('no_past'),
                emptySub: t('no_upcoming_sub'),
              ),
            ],
          );
        },
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
      ),
    );
  }
}

class _BookingsList extends ConsumerWidget {
  const _BookingsList({
    required this.bookings,
    required this.emptyTitle,
    required this.emptySub,
    this.onAction,
    this.actionLabel,
    this.cancellable = false,
  });
  final List<Booking> bookings;
  final String emptyTitle;
  final String emptySub;
  final VoidCallback? onAction;
  final String? actionLabel;
  final bool cancellable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (bookings.isEmpty) {
      return EmptyState(
        icon: Icons.event_note_rounded,
        title: emptyTitle,
        subtitle: emptySub,
      );
    }
    return RefreshIndicator(
      onRefresh: () => ref.read(myBookingsProvider.notifier).refresh(),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: bookings.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final b = bookings[i];
          return _BookingCard(
            booking: b,
            cancellable: cancellable,
            onCancel: () => _confirmCancel(context, ref, b.id),
          );
        },
      ),
    );
  }

  Future<void> _confirmCancel(
      BuildContext context, WidgetRef ref, String id) async {
    final t = L10n.of(context).t;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20))),
        title: Text(t('cancel_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t('cancel_no')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t('cancel_yes')),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(myBookingsProvider.notifier).cancel(id);
    }
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.booking,
    required this.cancellable,
    this.onCancel,
  });
  final Booking booking;
  final bool cancellable;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context).t;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.event_rounded, color: scheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.providerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      booking.serviceName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: scheme.onSurfaceVariant, fontSize: 13),
                    ),
                  ],
                ),
              ),
              StatusBadge(status: booking.status),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today_rounded,
                    size: 15, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Text(
                  _formatDate(booking.start, context),
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 12),
                Icon(Icons.schedule_rounded,
                    size: 15, color: scheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(
                  _fmt(booking.start),
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '${booking.total.toStringAsFixed(0)} ${t('sar')}',
                  style: TextStyle(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          if (cancellable &&
              booking.status != BookingStatus.cancelled &&
              booking.status != BookingStatus.completed)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: onCancel,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: Text(t('cancel')),
                  style: TextButton.styleFrom(foregroundColor: scheme.error),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _fmt(DateTime d) {
    final h = d.hour;
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _formatDate(DateTime d, BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final months = locale == 'ar'
        ? ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر']
        : ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month - 1]}';
  }
}
