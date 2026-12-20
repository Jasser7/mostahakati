import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mostahakati/core/money.dart';
import 'package:mostahakati/data/store.dart';
import 'package:mostahakati/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final today = DateTime(2026, 12, 20);

  Future<LedgerStore> pumpApp(WidgetTester tester, {bool withData = true}) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final store = LedgerStore();
    await store.load(now: today);
    if (withData) {
      final client = await store.addClient(name: 'أحمد');
      await store.addGig(
        clientId: client.id,
        title: 'لوجو',
        amount: 150000,
        currency: MoneyCurrency.egp,
        dueDay: '2026-12-10',
      );
    }
    await tester.pumpWidget(MostahakatiApp(store: store));
    await tester.pumpAndSettle();
    return store;
  }

  testWidgets('an empty ledger invites the first gig', (tester) async {
    await pumpApp(tester, withData: false);
    expect(find.text('ابدأ بدفتر مستحقاتك'), findsOneWidget);
    expect(find.text('أول شغلانة'), findsOneWidget);
  });

  testWidgets('the dashboard shows what is owed and that it is late', (tester) async {
    await pumpApp(tester);
    expect(find.text('1,500 جنيه'), findsWidgets);
    expect(find.textContaining('متأخر'), findsWidgets);
  });

  testWidgets('the gigs tab lists the gig with its client', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('الشغلانات'));
    await tester.pumpAndSettle();
    expect(find.text('لوجو'), findsOneWidget);
    expect(find.text('أحمد'), findsOneWidget);
    expect(find.text('باقي'), findsOneWidget);
  });

  testWidgets('opening a gig shows the payment button and empty payments', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('الشغلانات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('لوجو'));
    await tester.pumpAndSettle();
    expect(find.text('سجّل دفعة (1,500 جنيه)'), findsOneWidget);
    expect(find.text('مفيش دفعات لسه.'), findsOneWidget);
  });

  testWidgets('a payment lowers the remaining amount on screen', (tester) async {
    final store = await pumpApp(tester);
    final gig = store.data.gigs.single;
    await store.addPayment(gigId: gig.id, amount: 50000);
    await tester.pumpAndSettle();
    expect(find.text('1,000 جنيه'), findsWidgets);
  });

  testWidgets('the clients tab shows the outstanding balance', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('العملاء'));
    await tester.pumpAndSettle();
    expect(find.text('أحمد'), findsOneWidget);
    expect(find.text('1 شغلانة'), findsOneWidget);
    expect(find.text('مستحق'), findsOneWidget);
  });

  testWidgets('the reports tab shows the six month chart and the export', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('التقارير'));
    await tester.pumpAndSettle();
    expect(find.text('المحصّل في آخر ٦ شهور (جنيه)'), findsOneWidget);
    expect(find.text('المتأخر على مراحل (جنيه)'), findsOneWidget);
    expect(find.text('انسخ CSV'), findsOneWidget);
  });
}
