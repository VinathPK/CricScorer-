import 'player.dart';

class TeamFormatStats {
  int matches;
  int wins;
  int losses;
  int draws;
  int noResults;

  TeamFormatStats({
    this.matches = 0,
    this.wins = 0,
    this.losses = 0,
    this.draws = 0,
    this.noResults = 0,
  });

  factory TeamFormatStats.fromMap(Map<String, dynamic> map) {
    return TeamFormatStats(
      matches: map['matches'] ?? 0,
      wins: map['wins'] ?? 0,
      losses: map['losses'] ?? 0,
      draws: map['draws'] ?? 0,
      noResults: map['noResults'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'matches': matches,
      'wins': wins,
      'losses': losses,
      'draws': draws,
      'noResults': noResults,
    };
  }
}

class Team {
  String id;
  String name;
  String primaryColor;
  String secondaryColor;
  List<Player> players;
  String? captainId;
  int wins;
  int losses;
  int draws;
  int noResults;
  Map<String, TeamFormatStats> formats;

  Team({
    required this.id,
    required this.name,
    this.primaryColor = '#008000',
    this.secondaryColor = '#FFFFFF',
    List<Player>? players,
    this.captainId,
    this.wins = 0,
    this.losses = 0,
    this.draws = 0,
    this.noResults = 0,
    Map<String, TeamFormatStats>? formats,
  })  : players = players ?? [],
        formats = formats ?? {};

  int get totalMatches => wins + losses + draws + noResults;

  double get winPercentage =>
      totalMatches == 0 ? 0 : (wins / totalMatches) * 100;

  double get lossPercentage =>
      totalMatches == 0 ? 0 : (losses / totalMatches) * 100;

  double get drawPercentage =>
      totalMatches == 0 ? 0 : (draws / totalMatches) * 100;

  Player? get captain {
    if (captainId == null) return null;
    try {
      return players.firstWhere((p) => p.id == captainId);
    } catch (_) {
      return null;
    }
  }

  factory Team.fromMap(Map<String, dynamic> map, {List<Player>? players}) {
    final formatData = map['formats'] as Map<String, dynamic>? ?? {};
    final Map<String, TeamFormatStats> parsedFormats = {};
    formatData.forEach((key, value) {
      parsedFormats[key] = TeamFormatStats.fromMap(value as Map<String, dynamic>);
    });

    return Team(
      id: map['id'],
      name: map['name'],
      primaryColor: map['primaryColor'] ?? '#008000',
      secondaryColor: map['secondaryColor'] ?? '#FFFFFF',
      captainId: map['captainId'],
      players: players ?? (map['players'] as List<dynamic>?)?.map((p) => Player.fromMap(p as Map<String, dynamic>)).toList(),
      wins: map['wins'] ?? 0,
      losses: map['losses'] ?? 0,
      draws: map['draws'] ?? 0,
      noResults: map['noResults'] ?? 0,
      formats: parsedFormats,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'primaryColor': primaryColor,
      'secondaryColor': secondaryColor,
      'captainId': captainId,
      'players': players.map((p) => p.toMap()).toList(),
      'wins': wins,
      'losses': losses,
      'draws': draws,
      'noResults': noResults,
      'formats': formats.map((k, v) => MapEntry(k, v.toMap())),
    };
  }
}