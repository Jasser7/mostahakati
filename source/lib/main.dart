import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'data/store.dart';
import 'ui/screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = LedgerStore();
  await store.load();
  runApp(MostahakatiApp(store: store));
}

class MostahakatiApp extends StatelessWidget {
  const MostahakatiApp({super.key, required this.store});

  final LedgerStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => MaterialApp(
        title: 'مستحقاتي',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(dark: store.dark),
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        home: HomeScreen(store: store),
      ),
    );
  }
}
