import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/ledger.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/store.dart';
import '../actions.dart';
import '../widgets/common.dart';
import '../widgets/gig_tile.dart';
import 'gig_detail_screen.dart';
import 'gigs_screen.dart';

/// The first thing a person sees: how much is still owed to them, how much of
/// it is late, and what came in this month.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.store});

  final LedgerStore store;

  @override
  Widget build(BuildContext context) {
    final data = store.data;
    final today = store.today;
    final outstanding = outstandingByCurrency(data, today);
    final overdue = overdueByCurrency(data, today);
    final collected = collectedInMonth(data, monthKey(today));
    final currencies = usedCurrencies(data);
    final shown = currencies.isEmpty ? [MoneyCurrency.egp] : currencies;
    final openGigs = filterGigs(data, today, GigFilter.open);
    final lateGigs = filterGigs(data, today, GigFilter.overdue);

    if (data.gigs.isEmpty && data.clients.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        children: [
          const SizedBox(height: 30),
          const EmptyState(
            icon: Icons.account_balance_wallet_outlined,
            title: 'ابدأ بدفتر مستحقاتك',
            body: 'سجّل العميل، وبعدها الشغلانة ومبلغها، وأول دفعة توصلك. التطبيق يحسبلك الباقي ومين متأخر.',
          ),
          const SizedBox(height: 18),
          Center(
            child: FilledButton.icon(
              onPressed: () => startNewGig(context, store),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('أول شغلانة'),
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 90),
      children: [
        Panel(
          color: Palette.brand,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('إجمالي اللي ليك',
                  style: TextStyle(fontFamily: 'PlexArabic', fontSize: 12, color: Colors.white70)),
              const SizedBox(height: 6),
              for (final currency in shown)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    formatMoney(outstanding[currency] ?? 0, currency),
                    style: const TextStyle(
                        fontFamily: 'PlexArabic',
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: Colors.white),
                  ),
                ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final currency in shown)
                    if ((overdue[currency] ?? 0) > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'متأخر ${formatMoney(overdue[currency] ?? 0, currency)}',
                          style: const TextStyle(
                              fontFamily: 'PlexArabic',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white),
                        ),
                      ),
                  if (!overdue.values.any((value) => value > 0))
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'مفيش حاجة متأخرة',
                        style: TextStyle(
                            fontFamily: 'PlexArabic',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            StatTile(
              value: formatMoney(collected[MoneyCurrency.egp] ?? 0, MoneyCurrency.egp),
              label: 'محصّل ${monthNames[today.month - 1]}',
              color: Palette.green,
              icon: Icons.south_west,
            ),
            const SizedBox(width: 8),
            StatTile(
              value: '${openGigs.length}',
              label: 'شغل مفتوح',
              color: Palette.brand,
              icon: Icons.pending_outlined,
            ),
          ],
        ),
        if (shown.contains(MoneyCurrency.usd)) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              StatTile(
                value: formatMoney(collected[MoneyCurrency.usd] ?? 0, MoneyCurrency.usd),
                label: 'محصّل بالدولار',
                color: Palette.green,
                icon: Icons.south_west,
              ),
              const SizedBox(width: 8),
              StatTile(
                value: '${data.clients.length}',
                label: 'عميل',
                color: Palette.violet,
                icon: Icons.people_outline,
              ),
            ],
          ),
        ] else ...[
          const SizedBox(height: 8),
          Row(
            children: [
              StatTile(
                value: '${data.clients.length}',
                label: 'عميل',
                color: Palette.violet,
                icon: Icons.people_outline,
              ),
              const SizedBox(width: 8),
              StatTile(
                value: formatMoney(
                  outstanding.values.fold(0, (sum, value) => sum + value),
                  MoneyCurrency.egp,
                  withCurrency: false,
                ),
                label: 'إجمالي مستحق',
                color: Palette.amber,
                icon: Icons.account_balance_wallet_outlined,
              ),
            ],
          ),
        ],
        if (lateGigs.isNotEmpty) ...[
          const SizedBox(height: 18),
          SectionLabel('متأخر عن ميعاده (${lateGigs.length})'),
          for (final gig in lateGigs.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GigTile(
                store: store,
                gig: gig,
                onTap: () => openGig(context, store, gig.id),
              ),
            ),
          if (lateGigs.length > 3)
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => GigDetailListScreen(store: store, filter: GigFilter.overdue)),
              ),
              child: Text('شوف الباقي (${lateGigs.length - 3})'),
            ),
        ],
        const SizedBox(height: 18),
        const SectionLabel('آخر الشغلانات'),
        for (final gig in (filterGigs(data, today, GigFilter.all)).take(3))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GigTile(
              store: store,
              gig: gig,
              onTap: () => openGig(context, store, gig.id),
            ),
          ),
      ],
    );
  }
}
