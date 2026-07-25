import 'package:football_data/football_data.dart';

import '../../engine/match_seed.dart';
import 'one_club_players_question.dart';

final class OneClubPlayersGenerator {
  const OneClubPlayersGenerator(this._footballData);

  final FootballDataRepository _footballData;

  Future<OneClubPlayersQuestion> generate(MatchSeed seed) async {
    final players = await _footballData.getPlayers(const PlayerQuery());
    if (players.isEmpty) {
      throw StateError(
        'No players available to generate a One-Club Players question',
      );
    }

    final player = pickWithSeed(players, seed);
    final career = await _footballData.getPlayerCareer(player.internalId);
    final promptType = pickWithSeed(OneClubPromptType.values, seed, salt: 1);

    final correctAnswer = switch (promptType) {
      OneClubPromptType.entireCareerAtOneClub => _playedForOneClubOnly(career),
      OneClubPromptType.moreThanTenYearsProfessional =>
        _careerSpanYears(career) > 10,
    };

    return OneClubPlayersQuestion(
      player: player,
      promptType: promptType,
      correctAnswer: correctAnswer,
    );
  }

  bool _playedForOneClubOnly(List<PlayerCareerEntry> career) {
    final seniorClubTeamIds = career
        .where((entry) => !entry.isYouth && !entry.isNationalTeam)
        .map((entry) => entry.teamId)
        .toSet();
    return seniorClubTeamIds.length <= 1;
  }

  int _careerSpanYears(List<PlayerCareerEntry> career) {
    final seniorEntries = career.where(
      (entry) => !entry.isYouth && !entry.isNationalTeam,
    );
    if (seniorEntries.isEmpty) return 0;
    final startYear = seniorEntries
        .map((e) => e.startYear)
        .reduce((a, b) => a < b ? a : b);
    final endYear = seniorEntries
        .map((e) => e.endYear ?? DateTime.now().year)
        .reduce((a, b) => a > b ? a : b);
    return endYear - startYear;
  }
}
