import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../core/i18n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/models.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/provider_card.dart';
import '../../shared/widgets/widgets.dart';

/// Holds the most recently created booking so the confirm screen can render it.
final lastBookingProvider = StateProvider<Booking?>((ref) => null);

class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key, required this.providerId});
  final String providerId;

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  int _step = 0;
  Service? _service;
  DateTime _date = DateTime.now();
  TimeSlot? _slot;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _date = _normalize(_date);
  }

  DateTime _normalize(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context).t;
    final scheme = Theme.of(context).colorScheme;
    final provider = ref.watch(providerDetailsProvider(widget.providerId));
    final services = ref.watch(providerServicesProvider(widget.providerId));

    return Scaffold(
      appBar: AppBar(title: Text(t('booking_title'))),
      body: provider.when(
        data: (p) => Column(
          children: [
            _StepperHeader(step: _step, onStep: (i) => setState(() => _step = i)),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                child: _buildStep(context, p, services),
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
          child: Row(
            children: [
              if (_step > 0)
                Expanded(
                  child: TonalButton(
                    label: t('back'),
                    icon: Icons.arrow_back_rounded,
                    onPressed: () => setState(() => _step--),
                  ),
                ),
              if (_step > 0) const SizedBox(width: 12),
              Expanded(
                child: _step == 3
                    ? PrimaryButton(
                        label: t('confirm_booking'),
                        icon: Icons.check_rounded,
                        loading: _submitting,
                        onPressed: _submit,
                      )
                    : PrimaryButton(
                        label: t('next'),
                        icon: Icons.arrow_forward_rounded,
                        onPressed: _canProceed() ? _next : null,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(
    BuildContext context,
    ServiceProvider p,
    AsyncValue<List<Service>> services,
  ) {
    final t = L10n.of(context).t;
    final scheme = Theme.of(context).colorScheme;
    switch (_step) {
      case 0:
        return services.when(
          data: (list) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Text(t('select_service'),
                  style: TextStyle(
                      color: scheme.onSurfaceVariant, fontSize: 14)),
              const SizedBox(height: 12),
              ...list.map((s) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ServiceTile(
                      service: s,
                      selected: _service?.id == s.id,
                      onTap: () => setState(() => _service = s),
                      trailing: _service?.id == s.id
                          ? Icon(Icons.check_circle_rounded,
                              color: scheme.primary)
                          : null,
                    ),
                  )),
            ],
          ),
          loading: () =>
              const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(e.toString())),
        );
      case 1:
        return _CalendarStep(
          firstDay: DateTime.now(),
          selected: _date,
          onSelected: (d) => setState(() => _date = _normalize(d)),
        );
      case 2:
        return _SlotsStep(
          providerId: p.id,
          date: _date,
          selected: _slot,
          onSelected: (s) => setState(() => _slot = s),
        );
      case 3:
        return _SummaryStep(
          provider: p,
          service: _service!,
          date: _date,
          slot: _slot!,
        );
      default:
        return const SizedBox();
    }
  }

  bool _canProceed() {
    switch (_step) {
      case 0:
        return _service != null;
      case 1:
        return true;
      case 2:
        return _slot != null && _slot!.available;
      default:
        return false;
    }
  }

  void _next() {
    if (_canProceed() && _step < 3) setState(() => _step++);
  }

  Future<void> _submit() async {
    final p = ref.read(providerDetailsProvider(widget.providerId)).valueOrNull;
    if (p == null || _service == null || _slot == null) return;
    setState(() => _submitting = true);
    try {
      final booking = await ref.read(myBookingsProvider.notifier).create(
            BookingInput(
              providerId: p.id,
              providerName: p.name,
              serviceName: _service!.name,
              start: _slot!.start,
              total: _service!.price,
            ),
          );
      ref.read(lastBookingProvider.notifier).state = booking;
      if (!mounted) return;
      context.go('/booking/confirm');
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(L10n.of(context).t('error_generic')),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}

class _StepperHeader extends StatelessWidget {
  const _StepperHeader({required this.step, required this.onStep});
  final int step;
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context).t;
    final scheme = Theme.of(context).colorScheme;
    final labels = [
      t('step_service'),
      t('step_date'),
      t('step_time'),
      t('step_confirm'),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
            bottom: BorderSide(color: scheme.outlineVariant, width: 1)),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final active = i == step;
          final done = i < step;
          return Expanded(
            child: GestureDetector(
              onTap: done ? () => onStep(i) : null,
              child: Column(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active
                          ? scheme.primary
                          : (done
                              ? scheme.primaryContainer
                              : scheme.surfaceContainerHighest),
                      shape: BoxShape.circle,
                    ),
                    child: done
                        ? Icon(Icons.check_rounded,
                            color: scheme.onPrimaryContainer, size: 16)
                        : Text(
                            '${i + 1}',
                            style: TextStyle(
                              color: active
                                  ? scheme.onPrimary
                                  : scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: active
                          ? scheme.onSurface
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).expand((w) => [w, const SizedBox(width: 4)]).toList()
          ..removeLast(),
      ),
    );
  }
}

class _CalendarStep extends StatelessWidget {
  const _CalendarStep({required this.firstDay, required this.selected, required this.onSelected});
  final DateTime firstDay;
  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = L10n.of(context).t;
    final today = DateTime.now();
    final first = DateTime(today.year, today.month, today.day);
    final last = first.add(const Duration(days: 60));
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(t('select_date'),
            style:
                TextStyle(color: scheme.onSurfaceVariant, fontSize: 14)),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: const BorderRadius.all(kCardRadius),
            border: Border.all(color: scheme.outlineVariant, width: 1),
          ),
          child: TableCalendar(
            firstDay: first,
            lastDay: last,
            focusedDay: selected.isBefore(first) ? first : selected,
            selectedDayPredicate: (d) => isSameDay(d, selected),
            onDaySelected: (a, _) => onSelected(a),
            availableCalendarFormats: const {CalendarFormat.month: 'Month'},
            calendarFormat: CalendarFormat.month,
            startingDayOfWeek: StartingDayOfWeek.saturday,
            locale: Localizations.localeOf(context).languageCode,
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),
            calendarStyle: CalendarStyle(
              selectedDecoration: BoxDecoration(
                color: scheme.primary,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              defaultDecoration: const BoxDecoration(shape: BoxShape.circle),
              weekendDecoration: const BoxDecoration(shape: BoxShape.circle),
              disabledTextStyle: TextStyle(color: scheme.outline),
              weekendTextStyle: TextStyle(color: scheme.error),
            ),
          ),
        ),
      ],
    );
  }
}

class _SlotsStep extends ConsumerWidget {
  const _SlotsStep({
    required this.providerId,
    required this.date,
    required this.selected,
    required this.onSelected,
  });
  final String providerId;
  final DateTime date;
  final TimeSlot? selected;
  final ValueChanged<TimeSlot> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context).t;
    final scheme = Theme.of(context).colorScheme;
    final slots =
        ref.watch(slotsProvider((providerId: providerId, date: date)));
    return slots.when(
      data: (list) {
        if (list.isEmpty) {
          return EmptyState(
            icon: Icons.event_busy_rounded,
            title: t('no_slots'),
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(t('select_time'),
                style: TextStyle(
                    color: scheme.onSurfaceVariant, fontSize: 14)),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: list.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.3,
              ),
              itemBuilder: (context, i) {
                final s = list[i];
                final active = selected?.start == s.start;
                return GestureDetector(
                  onTap: s.available ? () => onSelected(s) : null,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: !s.available
                          ? scheme.surfaceContainerHighest.withValues(alpha: 0.5)
                          : active
                              ? scheme.primary
                              : scheme.surface,
                      borderRadius:
                          const BorderRadius.all(kCardRadius),
                      border: active
                          ? null
                          : Border.all(
                              color: s.available
                                  ? scheme.outlineVariant
                                  : Colors.transparent,
                              width: 1),
                    ),
                    child: Text(
                      _fmt(s.start),
                      style: TextStyle(
                        color: !s.available
                            ? scheme.outline
                            : active
                                ? scheme.onPrimary
                                : scheme.onSurface,
                        fontWeight: FontWeight.w700,
                        decoration:
                            s.available ? null : TextDecoration.lineThrough,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(e.toString())),
    );
  }

  String _fmt(DateTime d) {
    final h = d.hour;
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

class _SummaryStep extends StatelessWidget {
  const _SummaryStep({
    required this.provider,
    required this.service,
    required this.date,
    required this.slot,
  });
  final ServiceProvider provider;
  final Service service;
  final DateTime date;
  final TimeSlot slot;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context).t;
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(t('summary'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: const BorderRadius.all(kCardRadius),
            border: Border.all(color: scheme.outlineVariant, width: 1),
          ),
          child: Column(
            children: [
              _Row(label: t('provider'), value: provider.name),
              const _Divider(),
              _Row(label: t('service'), value: service.name),
              const _Divider(),
              _Row(
                label: t('date'),
                value: _formatDate(date, context),
              ),
              const _Divider(),
              _Row(label: t('time'), value: _fmt(slot.start)),
              const _Divider(),
              _Row(
                  label: t('duration'),
                  value: '${service.durationMin} ${t('min')}'),
              const _Divider(),
              _Row(
                label: t('total'),
                value:
                    '${service.price.toStringAsFixed(0)} ${t('sar')}',
                valueColor: scheme.primary,
                bold: true,
              ),
            ],
          ),
        ),
      ],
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
