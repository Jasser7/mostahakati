import 'package:material_ui/material_ui.dart';

import '../../core/ledger.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/store.dart';
import '../dialogs.dart';
import '../widgets/common.dart';
import 'client_detail_screen.dart';

class ClientsScreen extends StatelessWidget {
  const ClientsScreen({super.key, required this.store});

  final LedgerStore store;

  @override
  Widget build(BuildContext context) {
    final standings = clientStandings(store.data, store.today);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 90),
      children: [
        if (standings.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 30),
            child: EmptyState(
              icon: Icons.people_outline,
              title: 'مفيش عملاء',
              body: 'ضيف عميل، وبعدها الشغلانات بتاعته ومستحقاته.',
            ),
          )
        else
          for (final standing in standings)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => ClientDetailScreen(store: store, clientId: standing.client.id),
                )),
                child: Panel(
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Palette.brandSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          standing.client.name.characters.first,
                          style: const TextStyle(
                              fontFamily: 'PlexArabic',
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Palette.brand),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(standing.client.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium),
                            Text(
                              '${store.data.gigsOf(standing.client.id).length} شغلانة'
                              '${standing.client.phone.isEmpty ? '' : ' · ${standing.client.phone}'}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final currency in standing.outstanding.keys)
                            if ((standing.outstanding[currency] ?? 0) > 0)
                              Text(formatMoney(standing.outstanding[currency] ?? 0, currency),
                                  style: TextStyle(
                                      fontFamily: 'PlexArabic',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: (standing.overdue[currency] ?? 0) > 0
                                          ? Palette.red
                                          : Palette.brand)),
                          if (!standing.owesAnything)
                            const Text('مسدد',
                                style: TextStyle(
                                    fontFamily: 'PlexArabic',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Palette.green)),
                          Text('مستحق', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        if (standings.isNotEmpty) ...[
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: () async {
                final draft = await showClientDialog(context);
                if (draft == null) return;
                await store.addClient(name: draft.name, phone: draft.phone, note: draft.note);
              },
              icon: const Icon(Icons.person_add_alt, size: 18),
              label: const Text('عميل جديد'),
            ),
          ),
        ],
      ],
    );
  }
}
