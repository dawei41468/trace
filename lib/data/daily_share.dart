import 'daily_puzzle.dart';

String dailyShareText(DateTime date, int stars) {
  final filled = '★' * stars.clamp(0, 3);
  final empty = '☆' * (3 - stars).clamp(0, 3);
  return 'Trace Daily · ${formatDailyDate(date)}\n$filled$empty';
}