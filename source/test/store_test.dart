import 'package:flutter_test/flutter_test.dart';
import 'package:mostahakati/core/money.dart';
import 'package:mostahakati/data/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final today = DateTime(2026, 12, 20);

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a fresh ledger is empty', () async {
    final store = LedgerStore();
    await store.load(now: today);
    expect(store.loaded, isTrue);
    expect(store.data.clients, isEmpty);
    expect(store.data.gigs, isEmpty);
  });

  test('clients, gigs and payments survive a reload', () async {
    final first = LedgerStore();
    await first.load(now: today);
    final client = await first.addClient(name: 'منى', phone: '0100');
    final gig = await first.addGig(
      clientId: client.id,
      title: 'موقع',
      amount: 300000,
      currency: MoneyCurrency.egp,
      dueDay: '2026-12-31',
    );
    await first.addPayment(gigId: gig.id, amount: 100000);

    final second = LedgerStore();
    await second.load(now: today);
    expect(second.data.clients.single.name, 'منى');
    expect(second.data.gigs.single.title, 'موقع');
    expect(second.data.gigs.single.amount, 300000);
    expect(second.data.payments.single.amount, 100000);
    expect(second.data.payments.single.day, '2026-12-20');
  });

  test('ids do not collide when several things are added at once', () async {
    final store = LedgerStore();
    await store.load(now: today);
    final client = await store.addClient(name: 'أحمد');
    final ids = <String>{};
    for (var index = 0; index < 5; index++) {
      final gig = await store.addGig(
        clientId: client.id,
        title: 'شغل $index',
        amount: 1000,
        currency: MoneyCurrency.egp,
      );
      ids.add(gig.id);
    }
    expect(ids.length, 5);
  });

  test('a payment of zero is ignored', () async {
    final store = LedgerStore();
    await store.load(now: today);
    final client = await store.addClient(name: 'أحمد');
    final gig = await store.addGig(
      clientId: client.id,
      title: 'شغل',
      amount: 1000,
      currency: MoneyCurrency.egp,
    );
    await store.addPayment(gigId: gig.id, amount: 0);
    expect(store.data.payments, isEmpty);
  });

  test('removing a gig removes its payments', () async {
    final store = LedgerStore();
    await store.load(now: today);
    final client = await store.addClient(name: 'أحمد');
    final gig = await store.addGig(
      clientId: client.id,
      title: 'شغل',
      amount: 1000,
      currency: MoneyCurrency.egp,
    );
    await store.addPayment(gigId: gig.id, amount: 500);
    await store.removeGig(gig.id);
    expect(store.data.gigs, isEmpty);
    expect(store.data.payments, isEmpty);
  });

  test('a corrupted save falls back to an empty ledger', () async {
    SharedPreferences.setMockInitialValues({'mostahakati.v1': '{oops'});
    final store = LedgerStore();
    await store.load(now: today);
    expect(store.data.gigs, isEmpty);
  });

  test('the dark setting is remembered', () async {
    final first = LedgerStore();
    await first.load(now: today);
    await first.toggleDark();
    final second = LedgerStore();
    await second.load(now: today);
    expect(second.dark, isTrue);
  });

  test('resetting clears everything', () async {
    final store = LedgerStore();
    await store.load(now: today);
    final client = await store.addClient(name: 'أحمد');
    await store.addGig(
      clientId: client.id,
      title: 'شغل',
      amount: 1000,
      currency: MoneyCurrency.egp,
    );
    await store.resetEverything();
    expect(store.data.clients, isEmpty);
    expect(store.data.gigs, isEmpty);
  });
}
