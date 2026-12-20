import 'package:material_ui/material_ui.dart';

import '../../core/ledger.dart';
import '../../core/money.dart';
import '../../data/store.dart';
import '../actions.dart';
import '../widgets/common.dart';
import '../widgets/gig_tile.dart';
import 'gig_detail_screen.dart';

/// Every gig, filtered by where its money stands.
class GigsScreen extends StatefulWidget {
  const GigsScreen({super.key, required this.store});

  final LedgerStore store;

  @override
  State<GigsScreen> createState() => _GigsScreenState();
}

class _GigsScreenState extends State<GigsScreen> {
  GigFilter _filter = GigFilter.all;
  MoneyCurrency? _currency;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final currencies = usedCurrencies(store.data);
    final gigs = filterGigs(store.data, store.today, _filter, currency: _currency);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 90),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final filter in GigFilter.values)
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: ChoiceChip(
                    label: Text(gigFilterLabel(filter)),
                    selected: _filter == filter,
                    onSelected: (_) => setState(() => _filter = filter),
                  ),
                ),
              if (currencies.length > 1) ...[
                const SizedBox(width: 10),
                for (final currency in currencies)
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ChoiceChip(
                      label: Text(currency.label),
                      selected: _currency == currency,
                      onSelected: (value) => setState(() => _currency = value ? currency : null),
                    ),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (gigs.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 30),
            child: EmptyState(
              icon: Icons.work_outline,
              title: _filter == GigFilter.all ? 'مفيش شغلانات' : 'مفيش حاجة في الفلتر ده',
              body: _filter == GigFilter.all
                  ? 'ابدأ بأول شغلانة وحدد مبلغها وميعادها.'
                  : 'غيّر الفلتر أو ضيف شغلانة جديدة.',
            ),
          )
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
        if (gigs.isEmpty)
          const SizedBox(height: 10),
        if (gigs.isEmpty)
          Center(
            child: TextButton.icon(
              onPressed: () => startNewGig(context, store),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('شغلانة جديدة'),
            ),
          ),
      ],
    );
  }
}

/// The same list, opened straight from a summary card.
class GigDetailListScreen extends StatelessWidget {
  const GigDetailListScreen({super.key, required this.store, required this.filter});

  final LedgerStore store;
  final GigFilter filter;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final gigs = filterGigs(store.data, store.today, filter);
        return Scaffold(
          appBar: AppBar(title: Text(gigFilterLabel(filter), style: Theme.of(context).textTheme.titleLarge)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              if (gigs.isEmpty)
                const EmptyState(icon: Icons.check_circle_outline, title: 'مفيش حاجة هنا', body: 'كل حاجة متسدة.')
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
