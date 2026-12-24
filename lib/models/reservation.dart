
class Reservation {
  final String id;
  final String clientId;
  final String professionalId;
  final String serviceId;
  final DateTime date;
  final String time;
  final String status;

  Reservation({
    required this.id,
    required this.clientId,
    required this.professionalId,
    required this.serviceId,
    required this.date,
    required this.time,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clientId': clientId,
      'professionalId': professionalId,
      'serviceId': serviceId,
      'date': date.toIso8601String(),
      'time': time,
      'status': status,
    };
  }

  factory Reservation.fromMap(Map<String, dynamic> map) {
    return Reservation(
      id: map['id'] ?? '',
      clientId: map['clientId'] ?? '',
      professionalId: map['professionalId'] ?? '',
      serviceId: map['serviceId'] ?? '',
      date: DateTime.parse(map['date']),
      time: map['time'] ?? '',
      status: map['status'] ?? 'pending',
    );
  }
}
