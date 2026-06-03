import 'package:csv/csv.dart';
import '../models/candidate.dart';

/// A pure utility class dedicated to parsing incoming CSV data
/// into strongly-typed [Candidate] domain models.
class CsvParser {
  // Private constructor to prevent instantiation, keeping it a pure utility
  CsvParser._();

  /// Parses a raw CSV string into a List of [Candidate] objects.
  ///
  /// Expected CSV Header Format:
  /// student_number, name, has_extra_time, allowed_breaks, use_word_processor
  static List<Candidate> parseCandidates(String rawCsvContent) {
    if (rawCsvContent.trim().isEmpty) {
      return [];
    }

    // 1. Convert the raw string into a 2D List (List<List<dynamic>>)
    // The CsvToListConverter handles standard comma-separated lines.
    final List<List<dynamic>> rows = Csv().decode(rawCsvContent);

    // 2. Safeguard against empty or header-only files
    if (rows.length <= 1) {
      return [];
    }

    final List<Candidate> parsedCandidates = [];

    // 3. Iterate through data rows, skipping the header (index 0)
    for (int i = 1; i < rows.length; i++) {
      final row = rows[i];

      // Skip empty or malformed tracking rows safely
      if (row.isEmpty || row.length < 5) {
        continue;
      }

      try {
        // Map the row data cleanly using our factory constructor
        final candidate = Candidate.fromCsvRow(row);
        parsedCandidates.add(candidate);
      } catch (e) {
        // In a production app, you might want to log parsing errors for specific rows
        // For the PoC, we fail gracefully and skip the corrupted row
        print('Error parsing CSV row $i: $e');
      }
    }

    return parsedCandidates;
  }
}
