/// What «مستحقاتي» stores: clients, the gigs done for them, and the payments
/// received against those gigs.
library;

import '../core/dates.dart';
import '../core/money.dart';

class Client {
  const Client({required this.id, required this.name, this.phone = '', this.note = ''});

  final String id;
  final String name;
  final String phone;
  final String note;

  Client copyWith({String? name, String? phone, String? note}) =>
      Client(id: id, name: name ?? this.name, phone: phone ?? this.phone, note: note ?? this.note);

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone, 'note': note};

  static Client fromJson(Map<String, dynamic> json) => Client(
        id: json['id'] as String,
        name: (json['name'] as String?)?.trim() ?? '',
        phone: json['phone'] as String? ?? '',
        note: json['note'] as String? ?? '',
      );
}

/// One piece of work with a price on it.
class Gig {
  const Gig({
    required this.id,
    required this.clientId,
    required this.title,
    required this.amount,
    required this.currency,
    required this.createdDay,
    this.dueDay,
    this.note = '',
  });

  final String id;
  final String clientId;
  final String title;

  /// The price in minor units.
  final int amount;
  final MoneyCurrency currency;
  final String createdDay;

  /// When the money is expected. Null means there is no agreed date.
  final String? dueDay;
  final String note;

  Gig copyWith({
    String? clientId,
    String? title,
    int? amount,
    MoneyCurrency? currency,
    String? dueDay,
    bool clearDue = false,
    String? note,
  }) =>
      Gig(
        id: id,
        clientId: clientId ?? this.clientId,
        title: title ?? this.title,
        amount: amount ?? this.amount,
        currency: currency ?? this.currency,
        createdDay: createdDay,
        dueDay: clearDue ? null : (dueDay ?? this.dueDay),
        note: note ?? this.note,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'clientId': clientId,
        'title': title,
        'amount': amount,
        'currency': currency.key,
        'createdDay': createdDay,
        'dueDay': dueDay,
        'note': note,
      };

  static Gig fromJson(Map<String, dynamic> json) => Gig(
        id: json['id'] as String,
        clientId: json['clientId'] as String,
        title: (json['title'] as String?) ?? '',
        amount: (json['amount'] as num?)?.toInt() ?? 0,
        currency: MoneyCurrency.fromKey(json['currency'] as String?),
        createdDay: (json['createdDay'] as String?) ?? '1970-01-01',
        dueDay: json['dueDay'] as String?,
        note: json['note'] as String? ?? '',
      );
}

class Payment {
  const Payment({required this.id, required this.gigId, required this.amount, required this.day, this.note = ''});

  final String id;
  final String gigId;
  final int amount;
  final String day;
  final String note;

  Map<String, dynamic> toJson() => {'id': id, 'gigId': gigId, 'amount': amount, 'day': day, 'note': note};

  static Payment fromJson(Map<String, dynamic> json) => Payment(
        id: json['id'] as String,
        gigId: json['gigId'] as String,
        amount: (json['amount'] as num?)?.toInt() ?? 0,
        day: (json['day'] as String?) ?? '1970-01-01',
        note: json['note'] as String? ?? '',
      );
}

class LedgerData {
  LedgerData({
    List<Client>? clients,
    List<Gig>? gigs,
    List<Payment>? payments,
    this.dark = false,
    this.firstDay,
  })  : clients = clients ?? <Client>[],
        gigs = gigs ?? <Gig>[],
        payments = payments ?? <Payment>[];

  final List<Client> clients;
  final List<Gig> gigs;
  final List<Payment> payments;
  bool dark;
  String? firstDay;

  Client? clientById(String id) {
    for (final client in clients) {
      if (client.id == id) return client;
    }
    return null;
  }

  Gig? gigById(String id) {
    for (final gig in gigs) {
      if (gig.id == id) return gig;
    }
    return null;
  }

  List<Gig> gigsOf(String clientId) => gigs.where((gig) => gig.clientId == clientId).toList();

  List<Payment> paymentsOf(String gigId) => payments.where((payment) => payment.gigId == gigId).toList()
    ..sort((a, b) => b.day.compareTo(a.day));

  void addClient(Client client) {
    clients.add(client);
    _touch(dayKey(DateTime.now()));
  }

  void updateClient(Client client) {
    final index = clients.indexWhere((item) => item.id == client.id);
    if (index >= 0) clients[index] = client;
  }

  /// Removes a client together with their gigs and the payments on those gigs.
  void removeClient(String clientId) {
    final gigIds = gigs.where((gig) => gig.clientId == clientId).map((gig) => gig.id).toSet();
    clients.removeWhere((client) => client.id == clientId);
    gigs.removeWhere((gig) => gig.clientId == clientId);
    payments.removeWhere((payment) => gigIds.contains(payment.gigId));
  }

  void addGig(Gig gig) {
    gigs.add(gig);
    _touch(gig.createdDay);
  }

  void updateGig(Gig gig) {
    final index = gigs.indexWhere((item) => item.id == gig.id);
    if (index >= 0) gigs[index] = gig;
  }

  void removeGig(String gigId) {
    gigs.removeWhere((gig) => gig.id == gigId);
    payments.removeWhere((payment) => payment.gigId == gigId);
  }

  void addPayment(Payment payment) {
    payments.add(payment);
    _touch(payment.day);
  }

  void removePayment(String paymentId) {
    payments.removeWhere((payment) => payment.id == paymentId);
  }

  void _touch(String day) {
    final first = firstDay;
    if (first == null || day.compareTo(first) < 0) firstDay = day;
  }

  void clearAll() {
    clients.clear();
    gigs.clear();
    payments.clear();
    firstDay = null;
  }

  Map<String, dynamic> toJson() => {
        'version': 1,
        'clients': [for (final client in clients) client.toJson()],
        'gigs': [for (final gig in gigs) gig.toJson()],
        'payments': [for (final payment in payments) payment.toJson()],
        'dark': dark,
        'firstDay': firstDay,
      };

  static LedgerData fromJson(Map<String, dynamic> json) {
    final data = LedgerData(dark: json['dark'] as bool? ?? false, firstDay: json['firstDay'] as String?);
    for (final raw in _list(json['clients'])) {
      final client = _tryClient(raw);
      if (client != null && client.name.isNotEmpty) data.clients.add(client);
    }
    final knownClients = data.clients.map((client) => client.id).toSet();
    for (final raw in _list(json['gigs'])) {
      final gig = _tryGig(raw);
      if (gig != null && knownClients.contains(gig.clientId)) data.gigs.add(gig);
    }
    final knownGigs = data.gigs.map((gig) => gig.id).toSet();
    for (final raw in _list(json['payments'])) {
      final payment = _tryPayment(raw);
      if (payment != null && knownGigs.contains(payment.gigId) && payment.amount > 0) {
        data.payments.add(payment);
      }
    }
    return data;
  }

  static List<Map<String, dynamic>> _list(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is Map) Map<String, dynamic>.from(item),
    ];
  }

  static Client? _tryClient(Map<String, dynamic> json) {
    try {
      return Client.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  static Gig? _tryGig(Map<String, dynamic> json) {
    try {
      return Gig.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  static Payment? _tryPayment(Map<String, dynamic> json) {
    try {
      return Payment.fromJson(json);
    } catch (_) {
      return null;
    }
  }
}
