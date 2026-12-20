import 'package:material_ui/material_ui.dart';

import '../data/store.dart';
import 'dialogs.dart';

/// Opens the gig form, creating a client first when the ledger has none.
Future<void> startNewGig(BuildContext context, LedgerStore store) async {
  if (store.data.clients.isEmpty) {
    final draft = await showClientDialog(context);
    if (draft == null) return;
    await store.addClient(name: draft.name, phone: draft.phone, note: draft.note);
    if (!context.mounted) return;
  }
  final draft = await showGigDialog(
    context,
    clients: store.data.clients,
    today: store.today,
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
}
