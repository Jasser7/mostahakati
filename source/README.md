# مستحقاتي — Freelance Ledger

An Arabic, right-to-left Flutter app for keeping track of freelance money: who owes
you, for what, how much of it has been paid, and how late the rest is.

Everything lives on the device. No account, no backend, no network calls.

## What it does

- **Clients and gigs.** Each gig belongs to a client, carries a price, an optional
  collection date, and any number of partial payments.
- **The remaining balance is always real.** A gig shows its price, what has been
  paid, what is left, and a bar for the share that is settled. Overpaying never
  produces a negative balance.
- **Late money is called late.** A gig whose collection date has passed with money
  still owed shows how many days late it is; a settled gig is never late, whatever
  its date. A gig with no date is open but never late.
- **Two currencies side by side.** Gigs can be priced in pounds or dollars; totals,
  charts and the CSV keep the two apart instead of adding them together.
- **Reports.** Money collected per month for the last six months, overdue money split
  into 1–30, 31–60 and 60+ day buckets, and the clients who owe the most.
- **CSV export.** One tap copies the whole ledger as CSV (client, title, currency,
  amount, paid, remaining, due, status) ready for a spreadsheet. Fields containing
  commas or quotes are escaped properly.

## How the numbers are worked out

- Money is stored in minor units (piastres, cents), so no sum drifts. Typed amounts
  accept Arabic-Indic digits, commas and a trailing currency word.
- Paid is the sum of the payments on that gig. Remaining is `price - paid`, floored
  at zero.
- Days late is the whole-day difference between the collection date and today,
  computed in UTC so a daylight-saving switch cannot change the count.
- Collected money is grouped by the month the payment arrived, and by the currency
  of the gig it belongs to.
- CSV amounts are plain decimals (`1500.50`) with no thousands separators.

## Screens

| Tab | What is there |
| --- | --- |
| الرئيسية | Total owed per currency, how much is late, this month's collections, late gigs, recent gigs |
| الشغلانات | Every gig, filtered by open / overdue / settled, plus a currency filter |
| العملاء | Each client with what they still owe, and their full history inside |
| التقارير | Six-month collections, aging buckets, biggest debtors, CSV export |
| الإعدادات | Dark mode, ledger size, erase everything |

## Running it

```bash
flutter pub get
flutter test
flutter run -d chrome
```

A production web build:

```bash
flutter build web --release --base-href /mostahakati/
```

## Project layout

```
lib/
  core/
    dates.dart     day and month keys, Arabic dates, UTC-safe day arithmetic
    money.dart     minor units, formatting, tolerant amount parsing
    ledger.dart    balances, late money, monthly totals, aging, CSV (pure)
    theme.dart     palette and Material theme, light and dark
  data/
    models.dart    client, gig, payment, the stored document
    store.dart     load, mutate, save to shared_preferences
  ui/
    actions.dart   the "new gig" flow, including the first client
    dialogs.dart   client, gig and payment forms
    widgets/       panels, pills, bars, the gig tile
    screens/       dashboard, gigs, gig detail, clients, client detail, reports, settings
test/
  ledger_test.dart   money, balances, aging, filters, CSV, storage shape
  store_test.dart    saving, reloading, ids, corrupt data
  widget_test.dart   the real screens: empty state, totals, opening a gig, payments
```

## Privacy

No analytics, no accounts, no personal data beyond what you type in. The app writes
one JSON document to `shared_preferences` on the device and reads nothing else.

## License

MIT — see [LICENSE](LICENSE).
