import '../../models/special_event.dart';

export '../../models/special_event.dart';

enum PointType {
  standardJuly,
  julyFixed,
  earlyPeriodic,
  bonus2008Inclusion,
  bonus2011Inclusion,
  customEvent,
}

class TimelinePoint {
  final DateTime date;
  final bool isPeriodic;
  final PointType pointType;
  final List<SpecialEvent> events;

  TimelinePoint({
    required this.date,
    required this.isPeriodic,
    required this.pointType,
    List<SpecialEvent>? events,
  }) : events = events ?? [];
}
