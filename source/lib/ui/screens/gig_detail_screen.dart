import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/ledger.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/store.dart';
import '../dialogs.dart';
import '../widgets/common.dart';
import 'client_detail_screen.dart';

Future<void> openGig(BuildContext context, LedgerStore store, String gigId) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => GigDetailScreen(store: store, gigId: gigId)));

/// One gig in full: the price, what has been paid, and every payment behind it.
class GigDetailScreen extends StatelessWidget {
  const GigDetailScreen({super.key, required this.store, required this.gigId});

  final LedgerStore store;
  final String gigId;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final gig = store.data.gigById(gigId);
        if (gig == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('الشغلانة')),
            body: const EmptyState(
              icon: Icons.search_off,
              title: 'الشغلانة مش موجودة',
              body: 'يمكن اتمسحت.',
            ),
          );
        }
        final standing = standingOf(store.data, gig, store.today);
        final client = store.data.clientById(gig.clientId);
        final payments = store.data.paymentsOf(gig.id);
        final color = standing.done
            ? Palette.green
            : standing.overdue
                ? Palette.red
                : Palette.brand;

        return Scaffold(
          appBar: AppBar(
            title: Text('الشغلانة', style: Theme.of(context).textTheme.titleLarge),
            actions: [
              IconButton(
                tooltip: 'تعديل',
                onPressed: () async {
                  final draft = await showGigDialog(
                    context,
                    clients: store.data.clients,
                    today: store.today,
                    initial: gig,
                  );
                  if (draft == null) return;
                  await store.updateGig(gig.copyWith(
                    clientId: draft.clientId,
                    title: draft.title,
                    amount: draft.amount,
                    currency: draft.currency,
                    dueDay: draft.dueDay,
                    clearDue: draft.dueDay == null,
                    note: draft.note,
                  ));
                },
                icon: const Icon(Icons.edit_outlined, size: 20),
              ),
              IconButton(
                tooltip: 'مسح',
                onPressed: () async {
                  final ok = await showConfirm(
                    context,
                    title: 'مسح الشغلانة؟',
                    body: 'هتتشال هي وكل الدفعات اللي عليها.',
                    confirmLabel: 'امسح',
                    destructive: true,
                  );
                  if (!ok) return;
                  await store.removeGig(gig.id);
                  if (context.mounted) Navigator.of(context).pop();
                },
                icon: const Icon(Icons.delete_outline, size: 20),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(gig.title, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 2),
                    if (client != null)
                      InkWell(
                        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => ClientDetailScreen(store: store, clientId: client.id),
                        )),
                        child: Text(client.name,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: Palette.brand)),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(formatMoney(standing.remaining, gig.currency),
                                  style: TextStyle(
                                      fontFamily: 'PlexArabic',
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                      color: color)),
                              Text(standing.done ? 'اتسددت بالكامل' : 'الباقي',
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(formatMoney(standing.paid, gig.currency),
                                style: const TextStyle(
                                    fontFamily: 'PlexArabic',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Palette.green)),
                            Text('من ${formatMoney(gig.amount, gig.currency)}',
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    PaidBar(value: gig.amount == 0 ? 0 : standing.paid / gig.amount, color: color),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (standing.done)
                          const Pill(text: 'متسدد', color: Palette.green, icon: Icons.check)
                        else if (standing.overdue)
                          Pill(text: 'متأخر ${standing.daysOverdue} يوم', color: Palette.red, icon: Icons.schedule)
                        else if (gig.dueDay != null)
                          Pill(text: 'ميعاده ${shortDate(parseDayKey(gig.dueDay!))}', color: Palette.brand, icon: Icons.event_outlined),
                        Pill(text: 'اتعملت ${shortDate(parseDayKey(gig.createdDay))}', color: Palette.violet, icon: Icons.edit_calendar_outlined),
                      ],
                    ),
                    if (gig.note.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(gig.note, style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (!standing.done)
                FilledButton.icon(
                  onPressed: () async {
                    final draft = await showPaymentDialog(
                      context,
                      remaining: standing.remaining,
                      today: store.today,
                    );
                    if (draft == null) return;
                    await store.addPayment(gigId: gig.id, amount: draft.amount, day: draft.day, note: draft.note);
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: Text('سجّل دفعة (${formatMoney(standing.remaining, gig.currency)})'),
                ),
              const SizedBox(height: 16),
              SectionLabel('الدفعات (${payments.length})'),
              if (payments.isEmpty)
                Panel(
                  child: Text('مفيش دفعات لسه.',
                      style: Theme.of(context).textTheme.bodySmall),
                )
              else
                Panel(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: Column(
                    children: [
                      for (var index = 0; index < payments.length; index++) ...[
                        if (index > 0) const Divider(),
                        _PaymentRow(store: store, payment: payments[index], currency: gig.currency),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.store, required this.payment, required this.currency});

  final LedgerStore store;
  final Payment payment;
  final MoneyCurrency currency;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(color: Palette.greenSoft, shape: BoxShape.circle),
            child: const Icon(Icons.south_west, size: 15, color: Palette.green),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(formatMoney(payment.amount, currency),
                    style: const TextStyle(
                        fontFamily: 'PlexArabic', fontSize: 14, fontWeight: FontWeight.w600)),
                Text(
                  payment.note.isEmpty
                      ? arabicDate(parseDayKey(payment.day))
                      : '${arabicDate(parseDayKey(payment.day))} · ${payment.note}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'امسح الدفعة',
            onPressed: () async {
              final ok = await showConfirm(
                context,
                title: 'مسح الدفعة؟',
                body: 'هتتشال من حساب الشغلانة.',
                confirmLabel: 'امسح',
                destructive: true,
              );
              if (ok) await store.removePayment(payment.id);
            },
            icon: const Icon(Icons.close, size: 16),
          ),
        ],
      ),
    );
  }
}
