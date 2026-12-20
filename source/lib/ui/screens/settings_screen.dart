import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/store.dart';
import '../dialogs.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.store});

  final LedgerStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final data = store.data;
        return Scaffold(
          appBar: AppBar(title: Text('الإعدادات', style: Theme.of(context).textTheme.titleLarge)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              const SectionLabel('الشكل'),
              Panel(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('الوضع الليلي', style: Theme.of(context).textTheme.bodyLarge),
                          Text('أريح للعين بالليل', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    Switch(value: data.dark, onChanged: (_) => store.toggleDark()),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const SectionLabel('دفترك'),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${data.clients.length} عميل · ${data.gigs.length} شغلانة · ${data.payments.length} دفعة',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text('كل حاجة محفوظة على جهازك بس، مفيش حساب ومفيش سيرفر.',
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Palette.red,
                        side: BorderSide(
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Palette.darkLine
                                : Palette.line),
                      ),
                      onPressed: () async {
                        final ok = await showConfirm(
                          context,
                          title: 'مسح كل البيانات؟',
                          body: 'هيتشال كل العملاء والشغلانات والدفعات. مش هينفع ترجع.',
                          confirmLabel: 'امسح',
                          destructive: true,
                        );
                        if (!ok) return;
                        await store.resetEverything();
                        if (context.mounted) Navigator.of(context).pop();
                      },
                      child: const Text('مسح كل البيانات'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('مستحقاتي · 1.0.0', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      'دفتر بسيط لفلوس شغلك الحر: العميل، الشغلانة، الدفعات، والباقي. بدون نت وبدون حساب.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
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
