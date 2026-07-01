import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/widgets.dart';
import 'booking_screen.dart' show lastBookingProvider;

class BookingConfirmScreen extends ConsumerWidget {
  const BookingConfirmScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context).t;
    final scheme = Theme.of(context).colorScheme;
    final booking = ref.watch(lastBookingProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_rounded,
                    color: scheme.primary, size: 52),
              ),
              const SizedBox(height: 24),
              Text(
                t('booking_confirmed'),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                t('booking_confirmed_sub'),
                style: TextStyle(color: scheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              if (booking != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: const BorderRadius.all(kCardRadius),
                    border:
                        Border.all(color: scheme.outlineVariant, width: 1),
                  ),
                  child: Column(
                    children: [
                      _Row(label: t('provider'), value: booking.providerName),
                      const _Divider(),
                      _Row(label: t('service'), value: booking.serviceName),
                      const _Divider(),
                      _Row(
                        label: t('date'),
                        value: _formatDate(booking.start, context),
                      ),
                      const _Divider(),
                      _Row(
                        label: t('time'),
                        value: _fmt(booking.start),
                      ),
                      const _Divider(),
                      _Row(
                        label: t('total'),
                        value:
                            '${booking.total.toStringAsFixed(0)} ${t('sar')}',
                        valueColor: scheme.primary,
                        bold: true,
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              PrimaryButton(
                label: t('view_bookings'),
                icon: Icons.calendar_month_rounded,
                onPressed: () => context.go('/bookings'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/home'),
                child: Text(t('done')),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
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
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });
  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  color: scheme.onSurfaceVariant, fontSize: 14)),
          Text(value,
              style: TextStyle(
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                color: valueColor ?? scheme.onSurface,
                fontSize: 15,
              )),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) =>
      Divider(color: Theme.of(context).colorScheme.outlineVariant, height: 1);
}
