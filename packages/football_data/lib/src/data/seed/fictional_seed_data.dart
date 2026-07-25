/// The original hand-authored fictional seed data (see
/// `docs/football-data.md`) — kept alongside the real Wikidata-sourced
/// data in `real_players_seed_data.dart`/`real_teams_seed_data.dart`/
/// `real_careers_seed_data.dart` specifically because it is the only
/// pool with [playerStatisticsSeedJson] entries; `career_breakpoint`
/// depends on player statistics, which have no equivalent in the real
/// data (Wikidata doesn't carry appearances/goals/assists), so this
/// small fictional pool remains the sole source for that one game.
library;

const String competitionsSeedJson = r'''
[
  { "internalId": "comp-1", "name": "Riverside Premier League", "countryCode": "ZZ" },
  { "internalId": "comp-2", "name": "Continental Champions Cup", "countryCode": null }
]
''';

const String teamsSeedJson = r'''
[
  { "internalId": "team-1", "name": "Riverside United", "shortName": "RIV", "countryCode": "ZZ" },
  { "internalId": "team-2", "name": "Harbor City FC", "shortName": "HCFC", "countryCode": "ZZ" },
  { "internalId": "team-3", "name": "Northgate Athletic", "shortName": "NGA", "countryCode": "ZZ" },
  { "internalId": "team-4", "name": "Ironbridge Rovers", "shortName": "IBR", "countryCode": "ZZ" },
  { "internalId": "team-5", "name": "Lakeside Wanderers", "shortName": "LKW", "countryCode": "ZZ" },
  { "internalId": "team-6", "name": "Stonebridge Town", "shortName": "SBT", "countryCode": "ZZ" }
]
''';

const String playersSeedJson = r'''
[
  { "internalId": "player-1", "fullName": "Kaan Yıldız", "nationalityCountryCode": "TR", "position": "Forward", "dateOfBirth": "1998-03-14", "recognizability": 3 },
  { "internalId": "player-2", "fullName": "Erik Johansson", "nationalityCountryCode": "SE", "position": "Midfielder", "dateOfBirth": "1996-07-22", "recognizability": 3 },
  { "internalId": "player-3", "fullName": "Diego Fernandez", "nationalityCountryCode": "AR", "position": "Defender", "dateOfBirth": "1994-11-02", "recognizability": 3 },
  { "internalId": "player-4", "fullName": "Marco Rossi", "nationalityCountryCode": "IT", "position": "Goalkeeper", "dateOfBirth": "1992-05-30", "recognizability": 2 },
  { "internalId": "player-5", "fullName": "James Whitfield", "nationalityCountryCode": "GB", "position": "Midfielder", "dateOfBirth": "1997-01-18", "recognizability": 3 },
  { "internalId": "player-6", "fullName": "Paulo Souza", "nationalityCountryCode": "BR", "position": "Forward", "dateOfBirth": "1995-09-09", "recognizability": 4 },
  { "internalId": "player-7", "fullName": "Amadou Diallo", "nationalityCountryCode": "NG", "position": "Defender", "dateOfBirth": "1993-04-25", "recognizability": 2 },
  { "internalId": "player-8", "fullName": "Louis Moreau", "nationalityCountryCode": "FR", "position": "Forward", "dateOfBirth": "1999-12-05", "recognizability": 3 }
]
''';

const String playerCareersSeedJson = r'''
[
  { "playerId": "player-1", "teamId": "team-3", "startYear": 2014, "endYear": 2016, "isYouth": true },
  { "playerId": "player-1", "teamId": "team-3", "startYear": 2016, "endYear": 2019 },
  { "playerId": "player-1", "teamId": "team-1", "startYear": 2019, "endYear": 2022 },
  { "playerId": "player-1", "teamId": "team-2", "startYear": 2022, "endYear": null },

  { "playerId": "player-2", "teamId": "team-4", "startYear": 2015, "endYear": 2018 },
  { "playerId": "player-2", "teamId": "team-5", "startYear": 2018, "endYear": 2021 },
  { "playerId": "player-2", "teamId": "team-1", "startYear": 2021, "endYear": null },

  { "playerId": "player-3", "teamId": "team-6", "startYear": 2013, "endYear": 2017 },
  { "playerId": "player-3", "teamId": "team-2", "startYear": 2017, "endYear": 2020 },
  { "playerId": "player-3", "teamId": "team-4", "startYear": 2020, "endYear": null },

  { "playerId": "player-4", "teamId": "team-5", "startYear": 2012, "endYear": 2020 },
  { "playerId": "player-4", "teamId": "team-3", "startYear": 2020, "endYear": null },

  { "playerId": "player-5", "teamId": "team-1", "startYear": 2016, "endYear": 2019, "isLoan": true },
  { "playerId": "player-5", "teamId": "team-6", "startYear": 2019, "endYear": 2023 },
  { "playerId": "player-5", "teamId": "team-2", "startYear": 2023, "endYear": null },

  { "playerId": "player-6", "teamId": "team-2", "startYear": 2014, "endYear": 2019 },
  { "playerId": "player-6", "teamId": "team-5", "startYear": 2019, "endYear": null },

  { "playerId": "player-7", "teamId": "team-3", "startYear": 2015, "endYear": 2021 },
  { "playerId": "player-7", "teamId": "team-6", "startYear": 2021, "endYear": null },

  { "playerId": "player-8", "teamId": "team-4", "startYear": 2018, "endYear": 2022 },
  { "playerId": "player-8", "teamId": "team-1", "startYear": 2022, "endYear": null }
]
''';

const String playerStatisticsSeedJson = r'''
[
  { "playerId": "player-1", "appearances": 210, "goals": 88, "assists": 40 },
  { "playerId": "player-2", "appearances": 260, "goals": 22, "assists": 65 },
  { "playerId": "player-3", "appearances": 300, "goals": 8, "assists": 12 },
  { "playerId": "player-4", "appearances": 340, "goals": 0, "assists": 1 },
  { "playerId": "player-5", "appearances": 190, "goals": 15, "assists": 48 },
  { "playerId": "player-6", "appearances": 240, "goals": 101, "assists": 55 },
  { "playerId": "player-7", "appearances": 275, "goals": 5, "assists": 9 },
  { "playerId": "player-8", "appearances": 150, "goals": 62, "assists": 30 }
]
''';
