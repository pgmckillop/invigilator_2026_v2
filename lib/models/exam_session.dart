import 'package:flutter/foundation.dart';

/// Defines the global parameters and execution state of an overall exam session.
@immutable
class ExamSession {
  final String examName;
  final DateTime? date;
  final Duration defaultDuration; // Baseline duration for standard candidates

  // Active session tracking variables
  final DateTime? startTime;
  final bool isActive;
  final bool isPaused;

  const ExamSession({
    this.examName = '',
    this.date,
    this.defaultDuration = const Duration(
      hours: 1,
      minutes: 30,
    ), // Defaulting to 90 mins
    this.startTime,
    this.isActive = false,
    this.isPaused = false,
  });

  /// Implements copyWith pattern to alter state while preserving immutability.
  ExamSession copyWith({
    String? examName,
    DateTime? date,
    Duration? defaultDuration,
    DateTime? startTime,
    bool? isActive,
    bool? isPaused,
  }) {
    return ExamSession(
      examName: examName ?? this.examName,
      date: date ?? this.date,
      defaultDuration: defaultDuration ?? this.defaultDuration,
      startTime: startTime ?? this.startTime,
      isActive: isActive ?? this.isActive,
      isPaused: isPaused ?? this.isPaused,
    );
  }
}
