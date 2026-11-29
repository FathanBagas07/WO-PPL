enum EventStatus {
  planned,
  confirmed,
  completed,
  cancelled,
}

class Event {
  final String eventId;
  final String clientId;
  final DateTime eventDate;
  final String startTime;
  final String endTime;
  final String location;
  final EventStatus status;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Event({
    required this.eventId,
    required this.clientId,
    required this.eventDate,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.status,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isPlanned => status == EventStatus.planned;
  bool get isConfirmed => status == EventStatus.confirmed;
  bool get isCompleted => status == EventStatus.completed;
  bool get isCancelled => status == EventStatus.cancelled;
}