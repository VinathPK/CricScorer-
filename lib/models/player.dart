class Player {
  String id;
  String name;
  int age;
  String gender;
  Map<String, PlayerStats> formatStats;

  Player({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    Map<String, PlayerStats>? formatStats,
  }) : formatStats = formatStats ?? {};

  int get totalRuns => formatStats.values.fold(0, (sum, stats) => sum + stats.runs);
  int get totalFours => formatStats.values.fold(0, (sum, stats) => sum + stats.fours);
  int get totalSixes => formatStats.values.fold(0, (sum, stats) => sum + stats.sixes);
  int get totalMatches => formatStats.values.fold(0, (sum, stats) => sum + stats.matches);
  int get totalWickets => formatStats.values.fold(0, (sum, stats) => sum + stats.wickets);
  
  double get overallEconomy {
    final runs = formatStats.values.fold(0, (sum, stats) => sum + stats.runsConceded);
    final balls = formatStats.values.fold(0, (sum, stats) => sum + stats.ballsBowled);
    return balls > 0 ? (runs / balls) * 6 : 0.0;
  }

  factory Player.fromMap(Map<String, dynamic> map, {Map<String, dynamic>? statsMap}) {
    final formats = <String, PlayerStats>{};
    if (statsMap != null && statsMap['formats'] != null) {
      final formatsData = statsMap['formats'] as Map<String, dynamic>;
      formatsData.forEach((format, data) {
        formats[format] = PlayerStats.fromMap(data as Map<String, dynamic>);
      });
    }

    return Player(
      id: map['id'] ?? '',
      name: map['name'] ?? 'Unknown',
      age: map['age'] ?? 0,
      gender: map['gender'] ?? 'Male',
      formatStats: formats,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'gender': gender,
      'formatStats': formatStats.map((k, v) => MapEntry(k, v.toMap())),
    };
  }
}

class PlayerStats {
  int runs;
  int ballsFaced;
  int outCount;
  int fours;
  int sixes;
  int matches;

  // Bowling
  int wickets;
  int runsConceded;
  int ballsBowled;

  PlayerStats({
    this.runs = 0,
    this.ballsFaced = 0,
    this.outCount = 0,
    this.fours = 0,
    this.sixes = 0,
    this.matches = 0,
    this.wickets = 0,
    this.runsConceded = 0,
    this.ballsBowled = 0,
  });

  double get average => outCount > 0 ? (runs / outCount) : (matches > 0 ? runs.toDouble() : 0.0);
  double get strikeRate => ballsFaced > 0 ? (runs / ballsFaced) * 100 : 0.0;

  double get economy => ballsBowled > 0 ? (runsConceded / ballsBowled) * 6 : 0.0;
  double get bowlingAvg => wickets > 0 ? (runsConceded / wickets) : 0.0;
  double get bowlingSR => wickets > 0 ? (ballsBowled / wickets) : 0.0;

  factory PlayerStats.fromMap(Map<String, dynamic> map) {
    return PlayerStats(
      runs: map['runsScored'] ?? 0,
      ballsFaced: map['ballsFaced'] ?? 0,
      outCount: map['outCount'] ?? 0,
      fours: map['fours'] ?? 0,
      sixes: map['sixes'] ?? 0,
      matches: map['matchesPlayed'] ?? 0,
      wickets: map['wicketsTaken'] ?? 0,
      runsConceded: map['runsConceded'] ?? 0,
      ballsBowled: map['ballsBowled'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'runsScored': runs,
      'ballsFaced': ballsFaced,
      'outCount': outCount,
      'fours': fours,
      'sixes': sixes,
      'matchesPlayed': matches,
      'wicketsTaken': wickets,
      'runsConceded': runsConceded,
      'ballsBowled': ballsBowled,
    };
  }
}