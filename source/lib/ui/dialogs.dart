import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../core/money.dart';
import '../core/theme.dart';
import '../data/models.dart';

/// What the client form returns.
typedef ClientDraft = ({String name, String phone, String note});

/// What the gig form returns.
typedef GigDraft = ({
  String clientId,
  String title,
  int amount,
  MoneyCurrency currency,
  String? dueDay,
  String note,
});

typedef PaymentDraft = ({int amount, String day, String note});

Future<ClientDraft?> showClientDialog(BuildContext context, {Client? initial}) {
  final name = TextEditingController(text: initial?.name ?? '');
  final phone = TextEditingController(text: initial?.phone ?? '');
  final note = TextEditingController(text: initial?.note ?? '');
  return showDialog<ClientDraft>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(initial == null ? 'عميل جديد' : 'تعديل العميل'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              autofocus: initial == null,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'الاسم'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(labelText: 'التليفون (اختياري)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: note,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'ملاحظة (اختياري)'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('إلغاء')),
        FilledButton(
          onPressed: () {
            final value = name.text.trim();
            if (value.isEmpty) return;
            Navigator.of(context).pop((
              name: value,
              phone: phone.text.trim(),
              note: note.text.trim(),
            ));
          },
          child: const Text('حفظ'),
        ),
      ],
    ),
  );
}

Future<GigDraft?> showGigDialog(
  BuildContext context, {
  required List<Client> clients,
  required DateTime today,
  Gig? initial,
  String? presetClientId,
  MoneyCurrency defaultCurrency = MoneyCurrency.egp,
}) {
  final title = TextEditingController(text: initial?.title ?? '');
  final amount = TextEditingController(
    text: initial == null ? '' : plainAmount(initial.amount),
  );
  final note = TextEditingController(text: initial?.note ?? '');
  var currency = initial?.currency ?? defaultCurrency;
  String? clientId = initial?.clientId ?? presetClientId ?? (clients.length == 1 ? clients.first.id : null);
  String? dueDay = initial?.dueDay;
  var error = '';

  return showDialog<GigDraft>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        return AlertDialog(
          title: Text(initial == null ? 'شغلانة جديدة' : 'تعديل الشغلانة'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: clientId,
                  decoration: const InputDecoration(labelText: 'العميل'),
                  items: [
                    for (final client in clients)
                      DropdownMenuItem(value: client.id, child: Text(client.name)),
                  ],
                  onChanged: (value) => setState(() => clientId = value),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: title,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'الشغلانة', hintText: 'مثال: تصميم لوجو'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: amount,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'المبلغ'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SegmentedButton<MoneyCurrency>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: MoneyCurrency.egp, label: Text('ج.م')),
                        ButtonSegment(value: MoneyCurrency.usd, label: Text(r'$')),
                      ],
                      selected: {currency},
                      onSelectionChanged: (value) => setState(() => currency = value.first),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: dueDay == null ? today : parseDayKey(dueDay!),
                      firstDate: DateTime(today.year - 2),
                      lastDate: DateTime(today.year + 3),
                    );
                    if (picked != null) setState(() => dueDay = dayKey(picked));
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'ميعاد التحصيل (اختياري)',
                      suffixIcon: dueDay == null
                          ? const Icon(Icons.event_outlined, size: 18)
                          : IconButton(
                              icon: const Icon(Icons.close, size: 16),
                              onPressed: () => setState(() => dueDay = null),
                            ),
                    ),
                    child: Text(
                      dueDay == null ? 'مفيش ميعاد محدد' : arabicDate(parseDayKey(dueDay!)),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: note,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'ملاحظة (اختياري)'),
                ),
                if (error.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(error,
                      style: const TextStyle(
                          fontFamily: 'PlexArabic', fontSize: 12, color: Palette.red)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () {
                final value = parseAmount(amount.text);
                if (clientId == null) {
                  setState(() => error = 'اختار العميل الأول.');
                  return;
                }
                if (title.text.trim().isEmpty) {
                  setState(() => error = 'اكتب اسم الشغلانة.');
                  return;
                }
                if (value == null || value <= 0) {
                  setState(() => error = 'اكتب مبلغ صحيح.');
                  return;
                }
                Navigator.of(context).pop((
                  clientId: clientId!,
                  title: title.text.trim(),
                  amount: value,
                  currency: currency,
                  dueDay: dueDay,
                  note: note.text.trim(),
                ));
              },
              child: const Text('حفظ'),
            ),
          ],
        );
      },
    ),
  );
}

Future<PaymentDraft?> showPaymentDialog(
  BuildContext context, {
  required int remaining,
  required DateTime today,
  int? initialAmount,
}) {
  final amount = TextEditingController(text: plainAmount(initialAmount ?? remaining));
  final note = TextEditingController();
  var day = dayKey(today);

  return showDialog<PaymentDraft>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        return AlertDialog(
          title: const Text('تسجيل دفعة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: amount,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'المبلغ',
                  helperText: 'الباقي على الشغلانة ${plainAmount(remaining)}',
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: parseDayKey(day),
                    firstDate: DateTime(today.year - 2),
                    lastDate: DateTime(today.year + 1),
                  );
                  if (picked != null) setState(() => day = dayKey(picked));
                },
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'تاريخ الدفعة', suffixIcon: Icon(Icons.event_outlined, size: 18)),
                  child: Text(arabicDate(parseDayKey(day)), style: Theme.of(context).textTheme.bodyMedium),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: note,
                decoration: const InputDecoration(labelText: 'ملاحظة (اختياري)'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () {
                final value = parseAmount(amount.text);
                if (value == null || value <= 0) return;
                Navigator.of(context).pop((amount: value, day: day, note: note.text.trim()));
              },
              child: const Text('سجّل'),
            ),
          ],
        );
      },
    ),
  );
}

Future<bool> showConfirm(
  BuildContext context, {
  required String title,
  required String body,
  String confirmLabel = 'تمام',
  bool destructive = false,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('إلغاء')),
        FilledButton(
          style: destructive ? FilledButton.styleFrom(backgroundColor: Palette.red) : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return answer ?? false;
}
