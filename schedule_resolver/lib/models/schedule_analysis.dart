class ScheduleAnalysis {
  final String conflicts;
  final String rankedTasks;
  final String recommendedSchedule;
  final String explanation;

  ScheduleAnalysis({
    required this.conflicts,
    required this.rankedTasks,
    required this.recommendedSchedule,
    required this.explanation,
  });

  // Add this to easily convert JSON/Map data into this object
  factory ScheduleAnalysis.fromMap(Map<String, dynamic> map) {
    return ScheduleAnalysis(
      conflicts: map['conflicts'] ?? 'No conflicts detected',
      rankedTasks: map['rankedTasks'] ?? '',
      recommendedSchedule: map['recommendedSchedule'] ?? '',
      explanation: map['explanation'] ?? '',
    );
  }
}