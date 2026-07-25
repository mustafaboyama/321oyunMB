// One-off, non-CI transform script — see `tools/data_import/README.md`.
// Reads the reference "Üçikibir!" web project's Wikidata-sourced player/team
// JSON from a fixed local path (not portable, not meant to run anywhere but
// the machine that already has that project checked out) and emits Dart
// source files under `packages/football_data/lib/src/data/seed/` matching
// this repo's `FootballPlayer`/`FootballTeam`/`PlayerCareerEntry` schema.
//
// Usage:
//   dart run tools/data_import/bin/import_wikidata_seed.dart --list-nationalities
//     (discovery mode: print every distinct nationality/country string found,
//     so `_countryNameToIso` below can be built/verified against real data
//     before the real transform runs)
//   dart run tools/data_import/bin/import_wikidata_seed.dart
//     (real run: writes the three `real_*_seed_data.dart` files)
library;

import 'dart:convert';
import 'dart:io';

const String _referenceDir =
    r'C:\Users\erenf\OneDrive\Desktop\321\data\generated';

/// Turkish-locale nationality/country name (as they appear in the reference
/// dataset) → ISO 3166-1 alpha-2. Built from the *actual* 109 distinct
/// nationality strings and 8 distinct team-country strings present in that
/// data (verified via `--list-nationalities` before this table was written,
/// not guessed). Historical/defunct states are mapped to the closest modern
/// successor — an approximation, documented per entry, acceptable because
/// `nationalityCountryCode`/`countryCode` are free-text-adjacent display
/// fields in this app, not validated against a strict enum.
const Map<String, String> _countryNameToIso = {
  'Alman Reich': 'DE', // German Reich (historical) -> Germany
  'Almanya': 'DE',
  'Amerika Birleşik Devletleri': 'US',
  'Angola': 'AO',
  'Arjantin': 'AR',
  'Arnavutluk': 'AL',
  'Avustralya': 'AU',
  'Avusturya': 'AT',
  'Belarus': 'BY',
  'Belçika': 'BE',
  'Bilinmiyor': 'ZZ', // Unknown
  'Birleşik Krallık': 'GB',
  'Bolivya': 'BO',
  'Bosna Hersek': 'BA',
  'Brezilya': 'BR',
  'Bruney': 'BN',
  'Bulgaristan': 'BG',
  'Burkina Faso': 'BF',
  'Büyük Britanya ve İrlanda Birleşik Krallığı': 'GB', // pre-1922 UK
  'Cezayir': 'DZ',
  'Danimarka': 'DK',
  'Dominik Cumhuriyeti': 'DO',
  'Doğu Almanya': 'DE', // East Germany (historical) -> Germany
  'Ekvador': 'EC',
  'Ermenistan': 'AM',
  'Estonya': 'EE',
  'Fas': 'MA',
  'Fildişi Sahili': 'CI',
  'Filipinler': 'PH',
  'Finlandiya': 'FI',
  'Fransa': 'FR',
  'Gabon': 'GA',
  'Gambiya': 'GM',
  'Gana': 'GH',
  'Gine': 'GN',
  'Gine-Bissau': 'GW',
  'Güney Afrika': 'ZA',
  'Güney Kore': 'KR',
  'Gürcistan': 'GE',
  'Haiti': 'HT',
  'Hollanda': 'NL',
  'Hollanda Krallığı': 'NL',
  'Honduras': 'HN',
  'Hırvatistan': 'HR',
  'Japonya': 'JP',
  'Kamerun': 'CM',
  'Kanada': 'CA',
  'Karadağ': 'ME',
  'Katar': 'QA',
  'Kolombiya': 'CO',
  'Kongo Demokratik Cumhuriyeti': 'CD',
  'Kosova':
      'XK', // Kosovo — no official ISO code; XK is the common user-assigned convention
  'Kosta Rika': 'CR',
  'Kuzey Makedonya': 'MK',
  'Kıbrıs': 'CY',
  'Letonya': 'LV',
  'Liberya': 'LR',
  'Libya': 'LY',
  'Litvanya': 'LT',
  'Macaristan': 'HU',
  'Mali': 'ML',
  'Meksika': 'MX',
  'Mısır': 'EG',
  'Nijerya': 'NG',
  'Norveç': 'NO',
  'Osmanlı İmparatorluğu': 'TR', // Ottoman Empire (historical) -> Turkey
  'Panama': 'PA',
  'Paraguay': 'PY',
  'Peru': 'PE',
  'Polonya': 'PL',
  'Portekiz': 'PT',
  'Romanya': 'RO',
  'Rusya': 'RU',
  'Senegal': 'SN',
  'Seyşeller': 'SC',
  'Sierra Leone': 'SL',
  'Slovakya': 'SK',
  'Slovenya': 'SI',
  'Sovyet Sosyalist Cumhuriyetler Birliği': 'RU', // USSR (historical) -> Russia
  'Sırbistan': 'RS',
  'Sırbistan-Karadağ': 'RS', // Serbia and Montenegro (historical) -> Serbia
  'Tayland': 'TH',
  'Togo': 'TG',
  'Trinidad ve Tobago': 'TT',
  'Tunus': 'TN',
  'Türkiye': 'TR',
  'Ukrayna': 'UA',
  'Uruguay': 'UY',
  'Venezuela': 'VE',
  'Yeni Zelanda': 'NZ',
  'Yugoslavya': 'RS', // Yugoslavia (historical) -> Serbia, as primary successor
  'Yugoslavya Krallığı': 'RS',
  'Yugoslavya Sosyalist Federal Cumhuriyeti': 'RS',
  'Yunanistan': 'GR',
  'Zimbabve': 'ZW',
  'Zimbabve-Rodezya Cumhuriyeti': 'ZW',
  'Çekoslovakya': 'CZ', // Czechoslovakia (historical) -> Czechia
  'Çekya': 'CZ',
  'Çin Halk Cumhuriyeti': 'CN',
  'Özbekistan': 'UZ',
  'İran': 'IR',
  'İrlanda': 'IE',
  'İspanya': 'ES',
  'İsrail': 'IL',
  'İsveç': 'SE',
  'İsviçre': 'CH',
  'İtalya': 'IT',
  'İzlanda': 'IS',
  'Şili': 'CL',
  'İngiltere':
      'GB', // team-country only, distinct string from "Birleşik Krallık"
};

void main(List<String> args) {
  final playersJson =
      jsonDecode(File('$_referenceDir\\players.json').readAsStringSync())
          as List<dynamic>;
  final teamsJson =
      jsonDecode(File('$_referenceDir\\teams.json').readAsStringSync())
          as List<dynamic>;

  if (args.contains('--list-nationalities')) {
    final nationalities =
        (playersJson
                .map((p) => (p as Map<String, dynamic>)['nationality'])
                .whereType<String>()
                .toSet()
                .toList()
              ..sort())
            .join('\n');
    final countries =
        (teamsJson
                .map((t) => (t as Map<String, dynamic>)['country'])
                .whereType<String>()
                .toSet()
                .toList()
              ..sort())
            .join('\n');
    stdout.writeln('=== nationalities ===\n$nationalities');
    stdout.writeln('=== team countries ===\n$countries');
    return;
  }

  final outputTeams = <Map<String, dynamic>>[];
  for (final raw in teamsJson.cast<Map<String, dynamic>>()) {
    final country = raw['country'] as String;
    final iso = _countryNameToIso[country];
    if (iso == null) {
      throw StateError('No ISO mapping for team country "$country"');
    }
    outputTeams.add({
      'internalId': raw['id'],
      'name': raw['name'],
      'shortName': raw['shortName'] ?? raw['initials'] ?? raw['name'],
      'countryCode': iso,
      'wikidataId': raw['wikidataId'],
    });
  }

  final outputPlayers = <Map<String, dynamic>>[];
  final outputCareers = <Map<String, dynamic>>[];
  for (final raw in playersJson.cast<Map<String, dynamic>>()) {
    final nationality = raw['nationality'] as String;
    final iso = _countryNameToIso[nationality];
    if (iso == null) {
      throw StateError('No ISO mapping for nationality "$nationality"');
    }
    final birthYear = raw['birthYear'] as int?;
    outputPlayers.add({
      'internalId': raw['id'],
      'fullName': raw['name'],
      'nationalityCountryCode': iso,
      'position': raw['position'],
      'dateOfBirth': birthYear == null ? null : '$birthYear-01-01',
      'recognizability': raw['recognizability'],
      'wikidataId': raw['wikidataId'],
    });

    for (final entry in (raw['careerEntries'] as List<dynamic>)) {
      final career = entry as Map<String, dynamic>;
      // `startYear` is required (non-nullable) on `PlayerCareerEntry`; a
      // small number (108 of 3109) of the source's career stints have no
      // known start year — dropped rather than fabricated.
      if (career['startYear'] == null) continue;
      outputCareers.add({
        'playerId': raw['id'],
        'teamId': career['teamId'],
        'startYear': career['startYear'],
        'endYear': career['endYear'],
      });
    }
  }

  _writeSeedFile(
    path: 'packages/football_data/lib/src/data/seed/real_teams_seed_data.dart',
    constantName: 'realTeamsSeedJson',
    docComment:
        '/// ${outputTeams.length} real football clubs, Wikidata-sourced (CC0) — see\n'
        '/// `docs/football-data.md`. Generated by\n'
        '/// `tools/data_import/bin/import_wikidata_seed.dart`; do not hand-edit.',
    entries: outputTeams,
  );
  _writeSeedFile(
    path:
        'packages/football_data/lib/src/data/seed/real_players_seed_data.dart',
    constantName: 'realPlayersSeedJson',
    docComment:
        '/// ${outputPlayers.length} real football players, Wikidata-sourced (CC0) — see\n'
        '/// `docs/football-data.md`. `verificationStatus` is set to `unverified`\n'
        '/// by `MockFootballDataProvider` for every entry from this file — this is\n'
        '/// an unlicensed public-data import, not a verified production feed.\n'
        '/// Generated by `tools/data_import/bin/import_wikidata_seed.dart`; do not\n'
        '/// hand-edit.',
    entries: outputPlayers,
  );
  _writeSeedFile(
    path:
        'packages/football_data/lib/src/data/seed/real_careers_seed_data.dart',
    constantName: 'realCareersSeedJson',
    docComment:
        '/// ${outputCareers.length} career stints (one per player/club pairing) for\n'
        '/// the players in `real_players_seed_data.dart`, scoped to the clubs in\n'
        '/// `real_teams_seed_data.dart` only — this is a curated "which players\n'
        '/// played for which of these ~25 clubs" dataset, not each player\'s full\n'
        '/// real-world career history. `isLoan`/`isYouth`/`isNationalTeam` are not\n'
        '/// present in the source data and default to `false`. Generated by\n'
        '/// `tools/data_import/bin/import_wikidata_seed.dart`; do not hand-edit.',
    entries: outputCareers,
  );

  stdout.writeln(
    'Wrote ${outputTeams.length} teams, ${outputPlayers.length} players, '
    '${outputCareers.length} career entries.',
  );
}

void _writeSeedFile({
  required String path,
  required String constantName,
  required String docComment,
  required List<Map<String, dynamic>> entries,
}) {
  final buffer = StringBuffer()
    ..writeln(docComment)
    ..writeln('library;')
    ..writeln()
    ..writeln("const String $constantName = r'''")
    ..writeln('[');
  for (var i = 0; i < entries.length; i++) {
    final comma = i == entries.length - 1 ? '' : ',';
    buffer.writeln('${jsonEncode(entries[i])}$comma');
  }
  buffer
    ..writeln(']')
    ..writeln("''';");
  File(path).writeAsStringSync(buffer.toString());
}
