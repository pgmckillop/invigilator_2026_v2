import 'package:flutter/foundation.dart';

@immutable
class Candidate {
  // --- Core CSV Fields ---
  final String studentNumber;
  final String name;
  final bool hasExtraTime;
  final bool allowedBreaks;
  final bool useWordProcessor;

  // --- Future-Proofing Metadata ---
  // Stores extra centralized data like {'cohort': 'Y1-DSD', 'desk': 'A12'}
  final Map<String, dynamic> metadata;

  // --- Dynamic Live Session States ---
  final Duration elapsedActiveTime;
  final bool isOnBreak;
  final DateTime? breakStartTime;
  final bool isFinished;

  const Candidate({
    required this.studentNumber,
    required this.name,
    required this.hasExtraTime,
    required this.allowedBreaks,
    required this.useWordProcessor,
    this.metadata = const {}, // Defaults to an empty map for V1 CSV
    this.elapsedActiveTime = Duration.zero,
    this.isOnBreak = false,
    this.breakStartTime,
    this.isFinished = false,
  });

  /// Factory constructor to map a raw CSV row list directly to a Candidate instance.
  /// Expects format: [studentNumber, name, hasExtraTime, allowedBreaks, useWordProcessor]
  factory Candidate.fromCsvRow(List<dynamic> row) {
    // Helper function to safely parse various boolean patterns from CSV text/types
    bool parseBool(dynamic value) {
      if (value is bool) return value;
      if (value is num) return value == 1;
      final str = value.toString().trim().toLowerCase();
      return str == 'true' || str == '1' || str == 'yes' || str == 'y';
    }

    return Candidate(
      studentNumber: row[0].toString().trim(),
      name: row[1].toString().trim(),
      hasExtraTime: parseBool(row[2]),
      allowedBreaks: parseBool(row[3]),
      useWordProcessor: parseBool(row[4]),
    );
  }

  /// Computes the total allocated duration for this specific candidate
  /// based on the baseline exam duration.
  Duration totalAllocatedDuration(Duration baseDuration) {
    if (hasExtraTime) {
      return baseDuration +
          (baseDuration ~/ 4); // Robust integer division for 25%
    }
    return baseDuration;
  }

  /// Computes how much working time the student has left.
  Duration timeRemaining(Duration baseDuration) {
    final totalAllowed = totalAllocatedDuration(baseDuration);
    final remaining = totalAllowed - elapsedActiveTime;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Implements the copyWith pattern to maintain immutability
  /// while letting the provider easily update fluid states.
  Candidate copyWith({
    String? studentNumber,
    String? name,
    bool? hasExtraTime,
    bool? allowedBreaks,
    bool? useWordProcessor,
    Duration? elapsedActiveTime,
    bool? isOnBreak,
    DateTime? breakStartTime,
    bool? isFinished,
  }) {
    return Candidate(
      studentNumber: studentNumber ?? this.studentNumber,
      name: name ?? this.name,
      hasExtraTime: hasExtraTime ?? this.hasExtraTime,
      allowedBreaks: allowedBreaks ?? this.allowedBreaks,
      useWordProcessor: useWordProcessor ?? this.useWordProcessor,
      elapsedActiveTime: elapsedActiveTime ?? this.elapsedActiveTime,
      isOnBreak: isOnBreak ?? this.isOnBreak,
      breakStartTime: breakStartTime ?? this.breakStartTime,
      isFinished: isFinished ?? this.isFinished,
    );
  }
}
