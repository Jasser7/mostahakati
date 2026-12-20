# مستحقاتي — Mostahakati · Freelance Ledger

An Arabic, right-to-left Flutter app for keeping track of freelance money: who owes you, for what, how much of it has been paid, and how late the rest is.

Everything lives on the device. No account, no backend, no network calls.

## What it does

- **Clients and gigs** — each gig belongs to a client, carries a price, an optional collection date, and any number of partial payments.
- **Real remaining balance** — price, paid, remaining, and a settled-share bar; overpaying never produces a negative balance.
- **Late money called late** — overdue gigs show days late; settled or dateless gigs are never late.
- **Two currencies side by side** — pounds and dollars kept apart in totals, charts and CSV.
- **Reports** — collections per month (last six months), overdue aging buckets (1–30 / 31–60 / 60+ days), biggest debtors.
- **CSV export** — one tap copies the whole ledger, properly escaped, ready for a spreadsheet.

## Screens

الرئيسية (totals, late money, recent gigs) · الشغلانات (open / overdue / settled filters) · العملاء (balances and history) · التقارير (charts, aging, CSV) · الإعدادات (dark mode, erase everything)

## Stack

Flutter (Dart), Arabic RTL, dark mode, `shared_preferences` local storage. Money stored in minor units so sums never drift; day arithmetic in UTC.

## Run locally

The Flutter source lives in [`source/`](source/):

```bash
cd source
flutter pub get
flutter test
flutter run -d chrome
```

## Privacy

No analytics, no accounts. One JSON document in `shared_preferences` on the device, nothing else.

## License

MIT — see [source/LICENSE](source/LICENSE).
