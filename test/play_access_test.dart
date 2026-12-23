import 'package:flutter_test/flutter_test.dart';
import 'package:trace/data/play_access.dart';

void main() {
  test('campaign play uses last played when no level is requested', () {
    expect(
      resolvedCampaignLevelId(
        levelParam: null,
        lastPlayed: 3,
        highestUnlocked: 4,
      ),
      3,
    );
  });

  test('campaign play rejects locked and invalid levels', () {
    expect(
      resolvedCampaignLevelId(
        levelParam: '5',
        lastPlayed: 1,
        highestUnlocked: 2,
      ),
      isNull,
    );
    expect(
      resolvedCampaignLevelId(
        levelParam: '0',
        lastPlayed: 1,
        highestUnlocked: 2,
      ),
      isNull,
    );
    expect(
      resolvedCampaignLevelId(
        levelParam: 'abc',
        lastPlayed: 1,
        highestUnlocked: 2,
      ),
      isNull,
    );
    expect(
      resolvedCampaignLevelId(
        levelParam: '99',
        lastPlayed: 1,
        highestUnlocked: 40,
      ),
      isNull,
    );
  });

  test('campaign play allows an unlocked requested level', () {
    expect(
      resolvedCampaignLevelId(
        levelParam: '2',
        lastPlayed: 1,
        highestUnlocked: 2,
      ),
      2,
    );
  });
}
