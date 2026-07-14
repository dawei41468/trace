int calculateStars({
  required int backtrackCount,
  required int undoCount,
}) {
  if (backtrackCount == 0 && undoCount == 0) return 3;
  if (backtrackCount + undoCount <= 4) return 2;
  return 1;
}