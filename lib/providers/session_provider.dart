import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/candidate.dart';
import '../models/exam_session.dart';
import '../core/window_manager.dart';

/// A unified wrapper class that holds the combined state of the active exam.
class SessionState {
  final ExamSession session;
  final List<Candidate> candidates;

  const SessionState({required this.session, required this.candidates});

  SessionState copyWith({ExamSession? session, List<Candidate>? candidates}) {
    return SessionState(
      session: session ?? this.session,
      candidates: candidates ?? this.candidates,
    );
  }
}

/// The core engine of the application. Manages the 1-second dynamic clock ticker
/// and provides administrative controls over candidates.
class SessionNotifier extends Notifier<SessionState> {
  Timer? _ticker;

  @override
  SessionState build() {
    // Clean up timers if this provider is ever disposed or reset
    ref.onDispose(() => _ticker?.cancel());

    return const SessionState(session: ExamSession(), candidates: []);
  }

  /// Initializes a live exam session using the staged list of candidates
  void initializeSession(
    String examName,
    Duration duration,
    List<Candidate> stagedCandidates,
  ) {
    _ticker?.cancel();

    state = SessionState(
      session: ExamSession(
        examName: examName,
        date: DateTime.now(),
        defaultDuration: duration,
        startTime: DateTime.now(),
        isActive: true,
      ),
      // Ensure all dynamic student states are completely fresh upon initialization
      candidates: stagedCandidates
          .map(
            (c) => c.copyWith(
              elapsedActiveTime: Duration.zero,
              isOnBreak: false,
              isFinished: false,
            ),
          )
          .toList(),
    );

    // Kicks off the master 1-second interval heartbeat
    _startTicker();
  }

  void _startTicker() {
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      _processTick();
    });
  }

  /// Evaluates the passage of time across all candidates simultaneously
  void _processTick() {
    if (!state.session.isActive || state.session.isPaused) return;

    final baseDuration = state.session.defaultDuration;

    final updatedCandidates = state.candidates.map((candidate) {
      // If a student is already marked finished, do not calculate changes
      if (candidate.isFinished) return candidate;

      // Check if candidate's time has run down to zero
      final remaining = candidate.timeRemaining(baseDuration);
      if (remaining.inSeconds <= 0) {
        return candidate.copyWith(isFinished: true);
      }

      // If the candidate is currently on a rest break, their active countdown pauses
      if (candidate.isOnBreak) {
        return candidate;
      }

      // Otherwise, the student is actively writing: increment their accumulated elapsed time
      return candidate.copyWith(
        elapsedActiveTime:
            candidate.elapsedActiveTime + const Duration(seconds: 1),
      );
    }).toList();

    state = state.copyWith(candidates: updatedCandidates);
  }

  /// Toggles an individual student's rest break status
  void toggleCandidateBreak(String studentNumber) {
    state = state.copyWith(
      candidates: state.candidates.map((candidate) {
        if (candidate.studentNumber != studentNumber ||
            !candidate.allowedBreaks) {
          return candidate;
        }

        final turningOnBreak = !candidate.isOnBreak;
        return candidate.copyWith(
          isOnBreak: turningOnBreak,
          breakStartTime: turningOnBreak ? DateTime.now() : null,
        );
      }).toList(),
    );
  }

  /// Global master pause for emergency or room announcements
  void toggleGlobalPause() {
    final nowPaused = !state.session.isPaused;
    state = state.copyWith(
      session: state.session.copyWith(isPaused: nowPaused),
    );
  }
}

/// The global master hook for the UI layer to bind into the live session metrics
final sessionProvider = NotifierProvider<SessionNotifier, SessionState>(() {
  return SessionNotifier();
});
