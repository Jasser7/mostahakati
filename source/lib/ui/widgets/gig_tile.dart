import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/ledger.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/store.dart';
import 'common.dart';

/// One gig as it appears in a list: what it is, who it is for, and where the
/// money stands.
class GigTile extends StatelessWidget {
  const GigTile({super.key, required this.store, required this.gig, this.onTap});

  final LedgerStore store;
  final Gig gig;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final standing = standingOf(store.data, gig, store.today);
    final client = store.data.clientById(gig.clientId);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = standing.done
        ? Palette.green
        : standing.overdue
            ? Palette.red
            : Palette.brand;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(gig.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 1),
                      Text(client?.name ?? 'عميل محذوف',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(formatMoney(standing.remaining > 0 ? standing.remaining : gig.amount, gig.currency),
                        style: TextStyle(
                            fontFamily: 'PlexArabic',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: statusColor)),
                    Text(standing.done ? 'خلص' : 'باقي',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 9),
            PaidBar(
              value: gig.amount == 0 ? 0 : standing.paid / gig.amount,
              color: statusColor,
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                Text(
                  'مدفوع ${formatMoney(standing.paid, gig.currency)} من ${formatMoney(gig.amount, gig.currency)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Spacer(),
                if (standing.done)
                  const Pill(text: 'متسدد', color: Palette.green, icon: Icons.check)
                else if (standing.overdue)
                  Pill(
                    text: standing.daysOverdue == 1 ? 'متأخر يوم' : 'متأخر ${standing.daysOverdue} يوم',
                    color: Palette.red,
                    icon: Icons.schedule,
                  )
                else if (standing.dueDay != null)
                  Pill(
                    text: _dueText(standing.dueDay!, store.today),
                    color: dark ? Palette.darkMuted : Palette.muted,
                    icon: Icons.event_outlined,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _dueText(String dueDay, DateTime today) {
    final days = daysBetween(today, parseDayKey(dueDay));
    if (days == 0) return 'ميعاده النهاردة';
    if (days == 1) return 'بكرة';
    if (days < 0) return 'فات';
    return 'باقي $days يوم';
  }
}
