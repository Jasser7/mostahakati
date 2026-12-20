import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/dates.dart';
import '../core/money.dart';
import 'models.dart';

/// Holds the ledger, writes every change to disk, and notifies the screens.
class LedgerStore extends ChangeNotifier {
  LedgerStore({this.storageKey = 'mostahakati.v1'});

  final String storageKey;

  LedgerData _data = LedgerData();
  bool _loaded = false;
  DateTime _today = DateTime.now();
  int _counter = 0;

  LedgerData get data => _data;
  bool get loaded => _loaded;
  bool get dark => _data.dark;
  DateTime get today => _today;

  Future<void> load({DateTime? now}) async {
    _today = now ?? DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    _data = decode(prefs.getString(storageKey));
    _loaded = true;
    notifyListeners();
  }

  static LedgerData decode(String? raw) {
    if (raw == null || raw.isEmpty) return LedgerData();
    try {
      final json = jsonDecode(raw);
      if (json is Map<String, dynamic>) return LedgerData.fromJson(json);
      if (json is Map) return LedgerData.fromJson(Map<String, dynamic>.from(json));
    } on FormatException {
      return LedgerData();
    }
    return LedgerData();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonEncode(_data.toJson()));
    notifyListeners();
  }

  String _id(String prefix) {
    _counter++;
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}-$_counter';
  }

  /// Keeps the day current if the app stayed open past midnight.
  void refreshToday({DateTime? now}) {
    final next = now ?? DateTime.now();
    if (dayKey(next) != dayKey(_today)) {
      _today = next;
      notifyListeners();
    }
  }

  Future<Client> addClient({required String name, String phone = '', String note = ''}) async {
    final client = Client(id: _id('c'), name: name.trim(), phone: phone.trim(), note: note.trim());
    _data.addClient(client);
    await _save();
    return client;
  }

  Future<void> updateClient(Client client) async {
    _data.updateClient(client);
    await _save();
  }

  Future<void> removeClient(String clientId) async {
    _data.removeClient(clientId);
    await _save();
  }

  Future<Gig> addGig({
    required String clientId,
    required String title,
    required int amount,
    required MoneyCurrency currency,
    String? dueDay,
    String note = '',
  }) async {
    final gig = Gig(
      id: _id('g'),
      clientId: clientId,
      title: title.trim(),
      amount: amount,
      currency: currency,
      createdDay: dayKey(_today),
      dueDay: dueDay,
      note: note.trim(),
    );
    _data.addGig(gig);
    await _save();
    return gig;
  }

  Future<void> updateGig(Gig gig) async {
    _data.updateGig(gig);
    await _save();
  }

  Future<void> removeGig(String gigId) async {
    _data.removeGig(gigId);
    await _save();
  }

  Future<void> addPayment({
    required String gigId,
    required int amount,
    String? day,
    String note = '',
  }) async {
    if (amount <= 0) return;
    _data.addPayment(Payment(
      id: _id('p'),
      gigId: gigId,
      amount: amount,
      day: day ?? dayKey(_today),
      note: note.trim(),
    ));
    await _save();
  }

  Future<void> removePayment(String paymentId) async {
    _data.removePayment(paymentId);
    await _save();
  }

  Future<void> toggleDark() async {
    _data.dark = !_data.dark;
    await _save();
  }

  Future<void> resetEverything() async {
    _data.clearAll();
    await _save();
  }
}
