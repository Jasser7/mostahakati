import 'package:flutter_test/flutter_test.dart';
import 'package:mostahakati/core/ledger.dart';
import 'package:mostahakati/core/money.dart';
import 'package:mostahakati/data/models.dart';

final today = DateTime(2026, 12, 20);

Client client(String id, String name) => Client(id: id, name: name);

Gig gig(
  String id, {
  String clientId = 'c1',
  String title = 'لوجو',
  int amount = 100000,
  MoneyCurrency currency = MoneyCurrency.egp,
  String? dueDay,
  String createdDay = '2026-12-01',
}) =>
    Gig(
      id: id,
      clientId: clientId,
      title: title,
      amount: amount,
      currency: currency,
      createdDay: createdDay,
      dueDay: dueDay,
    );

LedgerData base() => LedgerData(clients: [client('c1', 'أحمد'), client('c2', 'منى')]);

void main() {
  group('money', () {
    test('formats minor units with grouping and drops whole decimals', () {
      expect(formatMoney(125050, MoneyCurrency.egp), '1,250.50 جنيه');
      expect(formatMoney(100000, MoneyCurrency.egp), '1,000 جنيه');
      expect(formatMoney(0, MoneyCurrency.usd), r'0 $');
      expect(formatMoney(-2500, MoneyCurrency.egp), '-25 جنيه');
      expect(formatMoney(123456789, MoneyCurrency.egp, withCurrency: false), '1,234,567.89');
    });

    test('reads what a person types, Arabic digits included', () {
      expect(parseAmount('1500'), 150000);
      expect(parseAmount('1,500.5'), 150050);
      expect(parseAmount('١٢٥٠'), 125000);
      expect(parseAmount(' ٧٥٫٢٥ '), 7525);
      expect(parseAmount('ج.م 300'), 30000);
      expect(parseAmount(''), isNull);
      expect(parseAmount('abc'), isNull);
    });

    test('plain amounts are spreadsheet friendly', () {
      expect(plainAmount(150000), '1500');
      expect(plainAmount(150050), '1500.50');
      expect(plainAmount(5), '0.05');
    });
  });

  group('gig standing', () {
    test('a gig with no payments owes its full price', () {
      final data = base()..addGig(gig('g1'));
      final standing = standingOf(data, data.gigById('g1')!, today);
      expect(standing.paid, 0);
      expect(standing.remaining, 100000);
      expect(standing.done, isFalse);
      expect(standing.overdue, isFalse);
    });

    test('payments add up and settle the gig', () {
      final data = base()..addGig(gig('g1'));
      data.addPayment(const Payment(id: 'p1', gigId: 'g1', amount: 40000, day: '2026-12-05'));
      data.addPayment(const Payment(id: 'p2', gigId: 'g1', amount: 60000, day: '2026-12-10'));
      final standing = standingOf(data, data.gigById('g1')!, today);
      expect(standing.paid, 100000);
      expect(standing.remaining, 0);
      expect(standing.done, isTrue);
    });

    test('overpaying never shows a negative balance', () {
      final data = base()..addGig(gig('g1', amount: 5000));
      data.addPayment(const Payment(id: 'p1', gigId: 'g1', amount: 8000, day: '2026-12-05'));
      final standing = standingOf(data, data.gigById('g1')!, today);
      expect(standing.remaining, 0);
      expect(standing.done, isTrue);
    });

    test('a past due date with money left is overdue by whole days', () {
      final data = base()..addGig(gig('g1', dueDay: '2026-12-10'));
      final standing = standingOf(data, data.gigById('g1')!, today);
      expect(standing.overdue, isTrue);
      expect(standing.daysOverdue, 10);
    });

    test('a due date in the future is not overdue', () {
      final data = base()..addGig(gig('g1', dueDay: '2026-12-25'));
      expect(standingOf(data, data.gigById('g1')!, today).overdue, isFalse);
    });

    test('a settled gig is never overdue, whatever the date', () {
      final data = base()..addGig(gig('g1', dueDay: '2026-12-01'));
      data.addPayment(const Payment(id: 'p1', gigId: 'g1', amount: 100000, day: '2026-12-15'));
      expect(standingOf(data, data.gigById('g1')!, today).overdue, isFalse);
    });
  });

  group('totals', () {
    test('outstanding and overdue are grouped by currency', () {
      final data = base()
        ..addGig(gig('g1', dueDay: '2026-12-01'))
        ..addGig(gig('g2', amount: 30000, dueDay: '2026-12-30'))
        ..addGig(gig('g3', amount: 5000, currency: MoneyCurrency.usd));
      expect(outstandingByCurrency(data, today), {
        MoneyCurrency.egp: 130000,
        MoneyCurrency.usd: 5000,
      });
      expect(overdueByCurrency(data, today), {MoneyCurrency.egp: 100000});
    });

    test('collected money is counted in the month it arrived', () {
      final data = base()..addGig(gig('g1'));
      data.addPayment(const Payment(id: 'p1', gigId: 'g1', amount: 20000, day: '2026-12-03'));
      data.addPayment(const Payment(id: 'p2', gigId: 'g1', amount: 10000, day: '2026-11-30'));
      expect(collectedInMonth(data, '2026-12'), {MoneyCurrency.egp: 20000});
      expect(collectedInMonth(data, '2026-11'), {MoneyCurrency.egp: 10000});
    });

    test('the six month series ends with the current month', () {
      final data = base()..addGig(gig('g1'));
      data.addPayment(const Payment(id: 'p1', gigId: 'g1', amount: 20000, day: '2026-12-03'));
      final points = monthlyCollections(data, today, MoneyCurrency.egp);
      expect(points.length, 6);
      expect(points.first.month, '2026-07');
      expect(points.last.month, '2026-12');
      expect(points.last.amount, 20000);
    });

    test('aging splits the late money into three buckets', () {
      final data = base()
        ..addGig(gig('g1', dueDay: '2026-12-10'))
        ..addGig(gig('g2', amount: 50000, dueDay: '2026-11-01'))
        ..addGig(gig('g3', amount: 70000, dueDay: '2026-09-01'));
      final buckets = agingBuckets(data, today, MoneyCurrency.egp);
      expect(buckets.map((bucket) => bucket.amount).toList(), [100000, 50000, 70000]);
    });
  });

  group('clients', () {
    test('each client is billed for their own gigs only', () {
      final data = base()
        ..addGig(gig('g1'))
        ..addGig(gig('g2', clientId: 'c2', amount: 40000));
      final standings = clientStandings(data, today);
      expect(standings.length, 2);
      expect(standings.first.client.name, 'أحمد');
      expect(standings.first.outstanding[MoneyCurrency.egp], 100000);
      expect(standings.last.outstanding[MoneyCurrency.egp], 40000);
    });

    test('a client with everything paid does not owe anything', () {
      final data = base()..addGig(gig('g1'));
      data.addPayment(const Payment(id: 'p1', gigId: 'g1', amount: 100000, day: '2026-12-05'));
      expect(clientStandings(data, today).first.owesAnything, isFalse);
    });
  });

  group('filters', () {
    test('each filter keeps only the gigs that belong to it', () {
      final data = base()
        ..addGig(gig('open', dueDay: '2026-12-30'))
        ..addGig(gig('late', dueDay: '2026-12-01'))
        ..addGig(gig('done', amount: 1000));
      data.addPayment(const Payment(id: 'p1', gigId: 'done', amount: 1000, day: '2026-12-05'));
      expect(filterGigs(data, today, GigFilter.all).length, 3);
      expect(filterGigs(data, today, GigFilter.open).map((item) => item.id), containsAll(['open', 'late']));
      expect(filterGigs(data, today, GigFilter.overdue).single.id, 'late');
      expect(filterGigs(data, today, GigFilter.done).single.id, 'done');
    });

    test('overdue money comes first in the list', () {
      final data = base()
        ..addGig(gig('open', dueDay: '2026-12-30'))
        ..addGig(gig('late', dueDay: '2026-12-01'));
      expect(filterGigs(data, today, GigFilter.all).first.id, 'late');
    });
  });

  group('csv', () {
    test('a row per gig with the remaining amount and a status', () {
      final data = base()
        ..addGig(gig('g1', title: 'لوجو, كبير', dueDay: '2026-12-01'))
        ..addGig(gig('g2', amount: 20000));
      data.addPayment(const Payment(id: 'p1', gigId: 'g1', amount: 40000, day: '2026-12-05'));
      final lines = buildCsv(data, today).split('\n');
      expect(lines.first, 'client,title,currency,amount,paid,remaining,due,status');
      expect(lines.length, 3);
      expect(lines[1], contains('"لوجو, كبير"'));
      expect(lines[1], contains('overdue'));
      expect(lines[1], contains('600'));
      expect(lines[2], contains('open'));
    });
  });

  group('storage shape', () {
    test('json round-trip keeps the ledger', () {
      final data = base()
        ..addGig(gig('g1', dueDay: '2026-12-30'))
        ..addPayment(const Payment(id: 'p1', gigId: 'g1', amount: 25000, day: '2026-12-05'));
      data.dark = true;
      final restored = LedgerData.fromJson(data.toJson());
      expect(restored.clients.length, 2);
      expect(restored.gigs.single.title, 'لوجو');
      expect(restored.gigs.single.dueDay, '2026-12-30');
      expect(restored.payments.single.amount, 25000);
      expect(restored.dark, isTrue);
    });

    test('payments for a gig that no longer exists are dropped', () {
      final json = {
        'clients': [
          {'id': 'c1', 'name': 'أحمد'},
        ],
        'gigs': <Map<String, dynamic>>[],
        'payments': [
          {'id': 'p1', 'gigId': 'gone', 'amount': 1000, 'day': '2026-12-01'},
        ],
      };
      expect(LedgerData.fromJson(json).payments, isEmpty);
    });

    test('removing a client takes their gigs and payments with them', () {
      final data = base()..addGig(gig('g1'));
      data.addPayment(const Payment(id: 'p1', gigId: 'g1', amount: 1000, day: '2026-12-05'));
      data.removeClient('c1');
      expect(data.gigs, isEmpty);
      expect(data.payments, isEmpty);
      expect(data.clients.length, 1);
    });
  });
}
