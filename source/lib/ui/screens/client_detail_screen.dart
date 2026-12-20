import 'package:material_ui/material_ui.dart';

import '../../core/ledger.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/store.dart';
import '../dialogs.dart';
import '../widgets/common.dart';
import '../widgets/gig_tile.dart';
import 'gig_detail_screen.dart';

/// One client: what they have been billed, what they still owe, and every gig.
class ClientDetailScreen extends StatelessWidget {
  const ClientDetailScreen({super.key, required this.store, required this.clientId});

  final LedgerStore store;
  final String clientId;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final client = store.data.clientById(clientId);
        if (client == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('العميل')),
            body: const EmptyState(icon: Icons.search_off, title: 'العميل مش موجود', body: 'يمكن اتمسح.'),
          );
        }
        final gigs = store.data.gigsOf(client.id)
          ..sort((a, b) => b.createdDay.compareTo(a.createdDay));
        final outstanding = <MoneyCurrency, int>{};
        final billed = <MoneyCurrency, int>{};
        final overdue = <MoneyCurrency, int>{};
        for (final gig in gigs) {
          final standing = standingOf(store.data, gig, store.today);
          billed[gig.currency] = (billed[gig.currency] ?? 0) + gig.amount;
          if (standing.remaining > 0) {
            outstanding[gig.currency] = (outstanding[gig.currency] ?? 0) + standing.remaining;
          }
          if (standing.overdue) {
            overdue[gig.currency] = (overdue[gig.currency] ?? 0) + standing.remaining;
          }
        }
        final currencies = <MoneyCurrency>{
          ...outstanding.keys,
          ...billed.keys,
        }.toList()
          ..sort((a, b) => a.index.compareTo(b.index));

        return Scaffold(
          appBar: AppBar(
            title: Text(client.name, style: Theme.of(context).textTheme.titleLarge),
            actions: [
              IconButton(
                tooltip: 'تعديل',
                onPressed: () async {
                  final draft = await showClientDialog(context, initial: client);
                  if (draft == null) return;
                  await store.updateClient(client.copyWith(
                    name: draft.name,
                    phone: draft.phone,
                    note: draft.note,
                  ));
                },
                icon: const Icon(Icons.edit_outlined, size: 20),
              ),
              IconButton(
                tooltip: 'مسح',
                onPressed: () async {
                  final ok = await showConfirm(
                    context,
                    title: 'مسح العميل؟',
                    body: 'هتتشال شغلاناته ودفعاتها كلها. مش هينفع ترجع.',
                    confirmLabel: 'امسح',
                    destructive: true,
                  );
                  if (!ok) return;
                  await store.removeClient(client.id);
                  if (context.mounted) Navigator.of(context).pop();
                },
                icon: const Icon(Icons.delete_outline, size: 20),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final currency in currencies)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text('مستحق ${currency.nameInArabic}',
                                  style: Theme.of(context).textTheme.bodySmall),
                            ),
                            Text(formatMoney(outstanding[currency] ?? 0, currency),
                                style: TextStyle(
                                    fontFamily: 'PlexArabic',
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: (overdue[currency] ?? 0) > 0 ? Palette.red : Palette.brand)),
                          ],
                        ),
                      ),
                    if (currencies.isEmpty)
                      Text('مفيش شغلانات لسه.', style: Theme.of(context).textTheme.bodySmall),
                    const Divider(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'اتحسب ${billed.entries.map((entry) => formatMoney(entry.value, entry.key)).join(' + ')}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        if (client.phone.isNotEmpty)
                          Text(client.phone, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                    if (client.note.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(client.note, style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () async {
                  final draft = await showGigDialog(
                    context,
                    clients: store.data.clients,
                    today: store.today,
                    presetClientId: client.id,
                  );
                  if (draft == null) return;
                  await store.addGig(
                    clientId: draft.clientId,
                    title: draft.title,
                    amount: draft.amount,
                    currency: draft.currency,
                    dueDay: draft.dueDay,
                    note: draft.note,
                  );
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('شغلانة جديدة للعميل ده'),
              ),
              const SizedBox(height: 16),
              SectionLabel('الشغلانات (${gigs.length})'),
              if (gigs.isEmpty)
                Panel(child: Text('مفيش شغلانات لسه.', style: Theme.of(context).textTheme.bodySmall))
              else
                for (final gig in gigs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GigTile(
                      store: store,
                      gig: gig,
                      onTap: () => openGig(context, store, gig.id),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}
