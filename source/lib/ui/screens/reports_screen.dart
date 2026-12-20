import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/ledger.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/store.dart';
import '../widgets/common.dart';

/// The money over time: what came in each month, how late the rest is, and who
/// owes the most. The whole ledger can be copied out as CSV from here.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key, required this.store});

  final LedgerStore store;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  MoneyCurrency _currency = MoneyCurrency.egp;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final data = store.data;
    final today = store.today;
    final currencies = usedCurrencies(data);
    final currency = currencies.contains(_currency) || currencies.isEmpty ? _currency : currencies.first;
    final months = monthlyCollections(data, today, currency);
    final buckets = agingBuckets(data, today, currency);
    final standings = clientStandings(data, today).where((item) => item.owesAnything).take(5).toList();
    final outstanding = outstandingByCurrency(data, today);
    final collectedThisMonth = collectedInMonth(data, monthKey(today));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 28),
      children: [
        if (currencies.length > 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SegmentedButton<MoneyCurrency>(
              showSelectedIcon: false,
              segments: [
                for (final item in currencies)
                  ButtonSegment(value: item, label: Text(item.label)),
              ],
              selected: {currency},
              onSelectionChanged: (value) => setState(() => _currency = value.first),
            ),
          ),
        Row(
          children: [
            StatTile(
              value: formatMoney(outstanding[currency] ?? 0, currency),
              label: 'مستحق',
              color: Palette.brand,
              icon: Icons.account_balance_wallet_outlined,
            ),
            const SizedBox(width: 8),
            StatTile(
              value: formatMoney(collectedThisMonth[currency] ?? 0, currency),
              label: 'محصّل الشهر',
              color: Palette.green,
              icon: Icons.south_west,
            ),
          ],
        ),
        const SizedBox(height: 16),
        SectionLabel('المحصّل في آخر ٦ شهور (${currency.nameInArabic})'),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BarStrip(
                values: [for (final point in months) point.amount],
                labels: [for (final point in months) monthLabelShort(point.month)],
                color: Palette.brand,
              ),
              const SizedBox(height: 8),
              Text(
                'إجمالي الست شهور ${formatMoney(months.fold(0, (sum, point) => sum + point.amount), currency)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionLabel('المتأخر على مراحل (${currency.nameInArabic})'),
        Panel(
          child: Column(
            children: [
              for (var index = 0; index < buckets.length; index++) ...[
                if (index > 0) const SizedBox(height: 10),
                Row(
                  children: [
                    SizedBox(
                      width: 76,
                      child: Text(buckets[index].label,
                          style: Theme.of(context).textTheme.bodyMedium),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: PaidBar(
                        value: buckets[index].amount == 0
                            ? 0
                            : buckets[index].amount /
                                (buckets.fold(0, (sum, bucket) => sum + bucket.amount) == 0
                                    ? 1
                                    : buckets.fold(0, (sum, bucket) => sum + bucket.amount)),
                        color: index == 0
                            ? Palette.amber
                            : index == 1
                                ? Palette.violet
                                : Palette.red,
                        height: 8,
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 90,
                      child: Text(
                        formatMoney(buckets[index].amount, currency),
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                            fontFamily: 'PlexArabic', fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionLabel('أكبر العملاء اللي عليهم فلوس'),
        if (standings.isEmpty)
          Panel(child: Text('مفيش حد عليه فلوس.', style: Theme.of(context).textTheme.bodySmall))
        else
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(
              children: [
                for (var index = 0; index < standings.length; index++) ...[
                  if (index > 0) const Divider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(standings[index].client.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium),
                        ),
                        Text(
                          formatMoney(standings[index].outstanding[currency] ?? 0, currency),
                          style: const TextStyle(
                              fontFamily: 'PlexArabic', fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 16),
        SectionLabel('تصدير'),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('انسخ كل الشغلانات والدفعات كـ CSV تفتحه في إكسل أو شيتس.',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  final csv = buildCsv(data, today);
                  await Clipboard.setData(ClipboardData(text: csv));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('اتنسخ ${data.gigs.length} شغلانة كـ CSV')),
                  );
                },
                icon: const Icon(Icons.copy_all_outlined, size: 18),
                label: const Text('انسخ CSV'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
