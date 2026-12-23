import 'levels.dart';

/// Returns a campaign level id the player may open, or null if the request
/// is missing, invalid, or still locked.
int? resolvedCampaignLevelId({
  required String? levelParam,
  required int lastPlayed,
  required int highestUnlocked,
}) {
  final requested = levelParam == null ? lastPlayed : int.tryParse(levelParam);
  if (requested == null) return null;
  if (requested < 1 || requested > kLevels.length) return null;
  if (requested > highestUnlocked) return null;
  return requested;
}
