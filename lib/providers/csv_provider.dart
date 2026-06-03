import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/candidate.dart';
import '../core/csv_parser.dart';

/// A state notifier that manages the list of candidates parsed from the CSV file
/// before they are passed into the active live exam session.
class CsvCandidatesNotifier extends Notifier<List<Candidate>> {
  @override
  List<Candidate> build() {
    // Initial state is an empty list of candidates
    return [];
  }

  /// Processes raw CSV string content and updates the state with parsed candidates.
  void loadFromCsvString(String rawContent) {
    try {
      final parsedList = CsvParser.parseCandidates(rawContent);
      state = parsedList;
    } catch (e) {
      // Handle parsing failures or propagate error states if needed
      state = [];
      rethrow;
    }
  }

  /// Clears the staged candidates list, resetting the state.
  void clearCandidates() {
    state = [];
  }
}

/// A global, immutable provider instance that the UI and other providers
/// can listen to. It exposes the current state of the candidates list.
final csvCandidatesProvider =
    NotifierProvider<CsvCandidatesNotifier, List<Candidate>>(() {
      return CsvCandidatesNotifier();
    });
