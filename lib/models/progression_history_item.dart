import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'special_event.dart';

class ProgressionHistoryItem extends Equatable {
  final int? id;
  final int sapId;
  final String employeeName;
  final String? jobTitle;
  final int workNatureCategory;
  final double initialBasic;
  final double? initialGrossBasic;
  final List<SpecialEvent> specialEvents;
  final DateTime timestamp;

  const ProgressionHistoryItem({
    this.id,
    required this.sapId,
    required this.employeeName,
    this.jobTitle,
    this.workNatureCategory = 1,
    this.initialBasic = 40.0,
    this.initialGrossBasic,
    this.specialEvents = const [],
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    final eventsJsonList = specialEvents.map((e) => e.toMap()).toList();
    return {
      if (id != null) 'id': id,
      'sap_id': sapId,
      'employee_name': employeeName,
      'job_title': jobTitle,
      'work_nature_category': workNatureCategory,
      'initial_basic': initialBasic,
      'initial_gross_basic': initialGrossBasic,
      'special_events_json': jsonEncode(eventsJsonList),
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ProgressionHistoryItem.fromMap(Map<String, dynamic> map) {
    List<SpecialEvent> events = [];
    if (map['special_events_json'] != null &&
        map['special_events_json'].toString().isNotEmpty) {
      try {
        final decoded = jsonDecode(map['special_events_json'] as String);
        if (decoded is List) {
          events = decoded
              .map((item) => SpecialEvent.fromMap(item as Map<String, dynamic>))
              .toList();
        }
      } catch (_) {}
    }

    return ProgressionHistoryItem(
      id: map['id'] as int?,
      sapId: (map['sap_id'] as num).toInt(),
      employeeName: map['employee_name'] as String? ?? '',
      jobTitle: map['job_title'] as String?,
      workNatureCategory: (map['work_nature_category'] as num?)?.toInt() ?? 1,
      initialBasic: (map['initial_basic'] as num?)?.toDouble() ?? 40.0,
      initialGrossBasic: (map['initial_gross_basic'] as num?)?.toDouble(),
      specialEvents: events,
      timestamp: map['timestamp'] != null
          ? DateTime.tryParse(map['timestamp'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  ProgressionHistoryItem copyWith({
    int? id,
    int? sapId,
    String? employeeName,
    String? jobTitle,
    int? workNatureCategory,
    double? initialBasic,
    double? initialGrossBasic,
    List<SpecialEvent>? specialEvents,
    DateTime? timestamp,
  }) {
    return ProgressionHistoryItem(
      id: id ?? this.id,
      sapId: sapId ?? this.sapId,
      employeeName: employeeName ?? this.employeeName,
      jobTitle: jobTitle ?? this.jobTitle,
      workNatureCategory: workNatureCategory ?? this.workNatureCategory,
      initialBasic: initialBasic ?? this.initialBasic,
      initialGrossBasic: initialGrossBasic ?? this.initialGrossBasic,
      specialEvents: specialEvents ?? this.specialEvents,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  List<Object?> get props => [
        id,
        sapId,
        employeeName,
        jobTitle,
        workNatureCategory,
        initialBasic,
        initialGrossBasic,
        specialEvents,
        timestamp,
      ];
}
