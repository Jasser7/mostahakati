import 'package:material_ui/material_ui.dart';

import '../../data/store.dart';
import '../actions.dart';
import 'clients_screen.dart';
import 'dashboard_screen.dart';
import 'gigs_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final LedgerStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const _titles = ['مستحقاتي', 'الشغلانات', 'العملاء', 'التقارير'];

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(_titles[_index], style: Theme.of(context).textTheme.titleLarge),
            actions: [
              IconButton(
                tooltip: store.dark ? 'نهاري' : 'ليلي',
                onPressed: store.toggleDark,
                icon: Icon(store.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined, size: 21),
              ),
              IconButton(
                tooltip: 'الإعدادات',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => SettingsScreen(store: store)),
                ),
                icon: const Icon(Icons.settings_outlined, size: 21),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: SafeArea(
            top: false,
            child: IndexedStack(
              index: _index,
              children: [
                DashboardScreen(store: store),
                GigsScreen(store: store),
                ClientsScreen(store: store),
                ReportsScreen(store: store),
              ],
            ),
          ),
          floatingActionButton: _index <= 1
              ? FloatingActionButton.extended(
                  onPressed: () => startNewGig(context, store),
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text('شغلانة'),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (value) => setState(() => _index = value),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'الرئيسية'),
              NavigationDestination(icon: Icon(Icons.work_outline), selectedIcon: Icon(Icons.work), label: 'الشغلانات'),
              NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'العملاء'),
              NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'التقارير'),
            ],
          ),
        );
      },
    );
  }
}
