/// The arithmetic of «مستحقاتي»: what each gig still owes, what is overdue,
/// what came in each month, and the CSV export. No widgets here, so it can be
/// tested directly.
library;

import '../data/models.dart';
import 'dates.dart';
import 'money.dart';

/// Where one gig stands today.
class GigStanding {
  const GigStanding({
    required this.total,
    required this.paid,
    required this.dueDay,
    required this.daysOverdue,
  });

  final int total;
  final int paid;
  final String? dueDay;

  /// Days past the agreed date while money is still owed; zero otherwise.
  final int daysOverdue;

  int get remaining => total - paid < 0 ? 0 : total - paid;
  bool get done => remaining == 0;
  bool get overdue => !done && daysOverdue > 0;

  /// A gig with no due date is open but never late.
  bool get open => !done;
}

GigStanding standingOf(LedgerData data, Gig gig, DateTime today) {
  var paid = 0;
  for (final payment in data.payments) {
    if (payment.gigId == gig.id) paid += payment.amount;
  }
  final due = gig.dueDay;
  final overdueDays = (due == null || paid >= gig.amount)
      ? 0
      : daysBetween(parseDayKey(due), today);
  return GigStanding(
    total: gig.amount,
    paid: paid,
    dueDay: due,
    daysOverdue: overdueDays < 0 ? 0 : overdueDays,
  );
}

/// Money still owed, per currency, over every gig that is not settled.
Map<MoneyCurrency, int> outstandingByCurrency(LedgerData data, DateTime today) {
  final totals = <MoneyCurrency, int>{};
  for (final gig in data.gigs) {
    final standing = standingOf(data, gig, today);
    if (standing.remaining > 0) {
      totals[gig.currency] = (totals[gig.currency] ?? 0) + standing.remaining;
    }
  }
  return totals;
}

Map<MoneyCurrency, int> overdueByCurrency(LedgerData data, DateTime today) {
  final totals = <MoneyCurrency, int>{};
  for (final gig in data.gigs) {
    final standing = standingOf(data, gig, today);
    if (standing.overdue) {
      totals[gig.currency] = (totals[gig.currency] ?? 0) + standing.remaining;
    }
  }
  return totals;
}

/// Everything received in one month, per currency.
Map<MoneyCurrency, int> collectedInMonth(LedgerData data, String month) {
  final totals = <MoneyCurrency, int>{};
  for (final payment in data.payments) {
    if (monthKey(parseDayKey(payment.day)) != month) continue;
    final gig = data.gigById(payment.gigId);
    if (gig == null) continue;
    totals[gig.currency] = (totals[gig.currency] ?? 0) + payment.amount;
  }
  return totals;
}

/// The currencies that actually appear in the ledger, in a stable order.
List<MoneyCurrency> usedCurrencies(LedgerData data) => [
      for (final currency in MoneyCurrency.values)
        if (data.gigs.any((gig) => gig.currency == currency)) currency,
    ];

class MonthPoint {
  const MonthPoint({required this.month, required this.amount});

  final String month;
  final int amount;
}

/// Collected money per month for the last [months] months, oldest first.
List<MonthPoint> monthlyCollections(
  LedgerData data,
  DateTime today,
  MoneyCurrency currency, {
  int months = 6,
}) {
  final points = <MonthPoint>[];
  for (var back = months - 1; back >= 0; back--) {
    final month = monthKeyBack(today, back);
    var total = 0;
    for (final payment in data.payments) {
      if (monthKey(parseDayKey(payment.day)) != month) continue;
      if (data.gigById(payment.gigId)?.currency != currency) continue;
      total += payment.amount;
    }
    points.add(MonthPoint(month: month, amount: total));
  }
  return points;
}

class AgingBucket {
  const AgingBucket({required this.label, required this.amount});

  final String label;
  final int amount;
}

/// Overdue money split by how long it has been late.
List<AgingBucket> agingBuckets(LedgerData data, DateTime today, MoneyCurrency currency) {
  var fresh = 0;
  var middle = 0;
  var old = 0;
  for (final gig in data.gigs) {
    if (gig.currency != currency) continue;
    final standing = standingOf(data, gig, today);
    if (!standing.overdue) continue;
    if (standing.daysOverdue <= 30) {
      fresh += standing.remaining;
    } else if (standing.daysOverdue <= 60) {
      middle += standing.remaining;
    } else {
      old += standing.remaining;
    }
  }
  return [
    AgingBucket(label: '١–٣٠ يوم', amount: fresh),
    AgingBucket(label: '٣١–٦٠ يوم', amount: middle),
    AgingBucket(label: 'أكتر من ٦٠', amount: old),
  ];
}

class ClientStanding {
  const ClientStanding({required this.client, required this.outstanding, required this.total, required this.overdue});

  final Client client;
  final Map<MoneyCurrency, int> outstanding;
  final Map<MoneyCurrency, int> total;
  final Map<MoneyCurrency, int> overdue;

  bool get owesAnything => outstanding.values.any((value) => value > 0);
}

/// Every client with what they still owe and what they have been billed.
List<ClientStanding> clientStandings(LedgerData data, DateTime today) {
  final standings = <ClientStanding>[];
  for (final client in data.clients) {
    final outstanding = <MoneyCurrency, int>{};
    final total = <MoneyCurrency, int>{};
    final overdue = <MoneyCurrency, int>{};
    for (final gig in data.gigsOf(client.id)) {
      final standing = standingOf(data, gig, today);
      total[gig.currency] = (total[gig.currency] ?? 0) + gig.amount;
      if (standing.remaining > 0) {
        outstanding[gig.currency] = (outstanding[gig.currency] ?? 0) + standing.remaining;
      }
      if (standing.overdue) {
        overdue[gig.currency] = (overdue[gig.currency] ?? 0) + standing.remaining;
      }
    }
    standings.add(ClientStanding(client: client, outstanding: outstanding, total: total, overdue: overdue));
  }
  standings.sort((a, b) {
    final left = a.outstanding.values.fold(0, (sum, value) => sum + value);
    final right = b.outstanding.values.fold(0, (sum, value) => sum + value);
    return right.compareTo(left);
  });
  return standings;
}

enum GigFilter { all, open, overdue, done }

String gigFilterLabel(GigFilter filter) => switch (filter) {
      GigFilter.all => 'الكل',
      GigFilter.open => 'مفتوح',
      GigFilter.overdue => 'متأخر',
      GigFilter.done => 'خلص',
    };

List<Gig> filterGigs(LedgerData data, DateTime today, GigFilter filter, {MoneyCurrency? currency}) {
  final result = <Gig>[];
  for (final gig in data.gigs) {
    if (currency != null && gig.currency != currency) continue;
    final standing = standingOf(data, gig, today);
    final keep = switch (filter) {
      GigFilter.all => true,
      GigFilter.open => standing.open,
      GigFilter.overdue => standing.overdue,
      GigFilter.done => standing.done,
    };
    if (keep) result.add(gig);
  }
  result.sort((a, b) {
    // Late money first, then the rest by how recent the work is.
    final left = standingOf(data, a, today);
    final right = standingOf(data, b, today);
    if (left.overdue != right.overdue) return left.overdue ? -1 : 1;
    return b.createdDay.compareTo(a.createdDay);
  });
  return result;
}

String _csvCell(String value) {
  if (value.contains(',') || value.contains('"') || value.contains('\n')) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}

/// A spreadsheet-friendly dump of every gig, newest first.
String buildCsv(LedgerData data, DateTime today) {
  final rows = <String>[
    'client,title,currency,amount,paid,remaining,due,status',
  ];
  final gigs = [...data.gigs]..sort((a, b) => b.createdDay.compareTo(a.createdDay));
  for (final gig in gigs) {
    final standing = standingOf(data, gig, today);
    final status = standing.done ? 'paid' : (standing.overdue ? 'overdue' : 'open');
    rows.add([
      _csvCell(data.clientById(gig.clientId)?.name ?? ''),
      _csvCell(gig.title),
      gig.currency.key,
      plainAmount(gig.amount),
      plainAmount(standing.paid),
      plainAmount(standing.remaining),
      gig.dueDay ?? '',
      status,
    ].join(','));
  }
  return rows.join('\n');
}
