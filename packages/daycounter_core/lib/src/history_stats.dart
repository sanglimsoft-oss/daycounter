import 'counter_item.dart';

/// Lengths of the finished runs of an item.
final class HistoryStats {
  const HistoryStats._(this.count, this.average, this.longest, this.shortest);

  /// Statistics of [history], or `null` when it is empty.
  static HistoryStats? of(Iterable<ResetRecord> history) {
    final lengths = [for (final record in history) record.days]..sort();
    if (lengths.isEmpty) return null;
    return HistoryStats._(
      lengths.length,
      lengths.reduce((a, b) => a + b) / lengths.length,
      lengths.last,
      lengths.first,
    );
  }

  /// Number of runs.
  final int count;

  /// Mean length in days.
  final double average;

  /// Longest run in days.
  final int longest;

  /// Shortest run in days.
  final int shortest;
}
