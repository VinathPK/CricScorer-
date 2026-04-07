import 'team.dart';
import 'player.dart';

enum MatchFormat { teams, singles }
enum WicketMode { caught, bowled, stumped, runOut, hitWicket, retiredHurt, lbw }
enum ExtraType { wide, noBall, byes, legByes }

class BallEvent {
  int runs;
  bool isWicket;
  WicketMode? wicketMode;
  ExtraType? extraType;
  int extraRuns;
  String? batsmanId;
  String? bowlerId;
  String? fielderId;

  BallEvent({
    this.runs = 0,
    this.isWicket = false,
    this.wicketMode,
    this.extraType,
    this.extraRuns = 0,
    this.batsmanId,
    this.bowlerId,
    this.fielderId,
  });

  String get displayText {
    if (isWicket) {
      if (runs > 0) return 'W+$runs';
      return 'W';
    }
    if (extraType == ExtraType.wide) {
      if (runs > 0) return 'Wd+$runs';
      return 'Wd';
    }
    if (extraType == ExtraType.noBall) {
      if (runs > 0) return 'Nb+$runs';
      return 'Nb';
    }
    if (extraType == ExtraType.legByes) {
      return '${runs}lb';
    }
    if (extraType == ExtraType.byes) {
      return '${runs}b';
    }
    if (runs == 6) return '6';
    if (runs == 4) return '4';
    if (runs == 0) return '.';
    return '$runs';
  }

  Map<String, dynamic> toMap() {
    return {
      'runs': runs,
      'isWicket': isWicket,
      'wicketMode': wicketMode?.name,
      'extraType': extraType?.name,
      'extraRuns': extraRuns,
      'batsmanId': batsmanId,
      'bowlerId': bowlerId,
      'fielderId': fielderId,
    };
  }

  factory BallEvent.fromMap(Map<String, dynamic> map) {
    return BallEvent(
      runs: map['runs'] ?? 0,
      isWicket: map['isWicket'] ?? false,
      wicketMode: map['wicketMode'] != null ? WicketMode.values.byName(map['wicketMode']) : null,
      extraType: map['extraType'] != null ? ExtraType.values.byName(map['extraType']) : null,
      extraRuns: map['extraRuns'] ?? 0,
      batsmanId: map['batsmanId'],
      bowlerId: map['bowlerId'],
      fielderId: map['fielderId'],
    );
  }
}

class BatterScore {
  Player player;
  int runs;
  int balls;
  int fours;
  int sixes;
  bool isOut;
  bool isOnStrike;
  WicketMode? wicketMode;
  String? bowlerId;
  String? fielderId;
  int position;

  BatterScore({
    required this.player,
    this.runs = 0,
    this.balls = 0,
    this.fours = 0,
    this.sixes = 0,
    this.isOut = false,
    this.isOnStrike = false,
    this.wicketMode,
    this.bowlerId,
    this.fielderId,
    this.position = 1,
  });

  double get strikeRate => balls == 0 ? 0 : (runs / balls) * 100;

  Map<String, dynamic> toMap() {
    return {
      'player': player.toMap(),
      'runs': runs,
      'balls': balls,
      'fours': fours,
      'sixes': sixes,
      'isOut': isOut,
      'isOnStrike': isOnStrike,
      'wicketMode': wicketMode?.name,
      'bowlerId': bowlerId,
      'fielderId': fielderId,
      'position': position,
    };
  }

  factory BatterScore.fromMap(Map<String, dynamic> map) {
    return BatterScore(
      player: Player.fromMap(map['player'] as Map<String, dynamic>),
      runs: map['runs'] ?? 0,
      balls: map['balls'] ?? 0,
      fours: map['fours'] ?? 0,
      sixes: map['sixes'] ?? 0,
      isOut: map['isOut'] ?? false,
      isOnStrike: map['isOnStrike'] ?? false,
      wicketMode: map['wicketMode'] != null ? WicketMode.values.byName(map['wicketMode']) : null,
      bowlerId: map['bowlerId'],
      fielderId: map['fielderId'],
      position: map['position'] ?? 1,
    );
  }
}

class BowlerScore {
  Player player;
  int ballsBowled;
  int runs;
  int wickets;
  int extras;

  BowlerScore({
    required this.player,
    this.ballsBowled = 0,
    this.runs = 0,
    this.wickets = 0,
    this.extras = 0,
  });

  String get overs {
    int fullOvers = ballsBowled ~/ 6;
    int remainingBalls = ballsBowled % 6;
    return '$fullOvers.$remainingBalls';
  }

  double get economy => ballsBowled == 0 ? 0 : (runs / ballsBowled) * 6;

  Map<String, dynamic> toMap() {
    return {
      'player': player.toMap(),
      'ballsBowled': ballsBowled,
      'runs': runs,
      'wickets': wickets,
      'extras': extras,
    };
  }

  factory BowlerScore.fromMap(Map<String, dynamic> map) {
    return BowlerScore(
      player: Player.fromMap(map['player'] as Map<String, dynamic>),
      ballsBowled: map['ballsBowled'] ?? 0,
      runs: map['runs'] ?? 0,
      wickets: map['wickets'] ?? 0,
      extras: map['extras'] ?? 0,
    );
  }
}

class Innings {
  Team battingTeam;
  Team bowlingTeam;
  List<BatterScore> batters;
  List<BowlerScore> bowlers;
  List<BallEvent> ballEvents;
  int extras;
  bool isComplete;
  int? targetRuns;

  Innings({
    required this.battingTeam,
    required this.bowlingTeam,
    List<BatterScore>? batters,
    List<BowlerScore>? bowlers,
    List<BallEvent>? ballEvents,
    this.extras = 0,
    this.isComplete = false,
    this.targetRuns,
  })  : batters = batters ?? [],
        bowlers = bowlers ?? [],
        ballEvents = ballEvents ?? [];

  int get totalRuns =>
      batters.fold(0, (sum, b) => sum + b.runs) + extras;

  int get wickets => batters.where((b) => b.isOut).length;

  int get legalBalls => ballEvents
      .where((e) => e.extraType != ExtraType.wide && e.extraType != ExtraType.noBall)
      .length;

  String get oversDisplay {
    int fullOvers = legalBalls ~/ 6;
    int remainingBalls = legalBalls % 6;
    return '$fullOvers.$remainingBalls';
  }

  double get runRate => legalBalls == 0 ? 0 : (totalRuns / legalBalls) * 6;

  List<BallEvent> get last6Balls {
    int start = ballEvents.length > 6 ? ballEvents.length - 6 : 0;
    return ballEvents.sublist(start);
  }

  Map<String, dynamic> toMap() {
    return {
      'battingTeam': battingTeam.toMap(),
      'bowlingTeam': bowlingTeam.toMap(),
      'batters': batters.map((b) => b.toMap()).toList(),
      'bowlers': bowlers.map((b) => b.toMap()).toList(),
      'ballEvents': ballEvents.map((e) => e.toMap()).toList(),
      'extras': extras,
      'isComplete': isComplete,
      'targetRuns': targetRuns,
    };
  }

  factory Innings.fromMap(Map<String, dynamic> map) {
    return Innings(
      battingTeam: Team.fromMap(map['battingTeam'] as Map<String, dynamic>),
      bowlingTeam: Team.fromMap(map['bowlingTeam'] as Map<String, dynamic>),
      batters: (map['batters'] as List<dynamic>?)?.map((x) => BatterScore.fromMap(x as Map<String, dynamic>)).toList(),
      bowlers: (map['bowlers'] as List<dynamic>?)?.map((x) => BowlerScore.fromMap(x as Map<String, dynamic>)).toList(),
      ballEvents: (map['ballEvents'] as List<dynamic>?)?.map((x) => BallEvent.fromMap(x as Map<String, dynamic>)).toList(),
      extras: map['extras'] ?? 0,
      isComplete: map['isComplete'] ?? false,
      targetRuns: map['targetRuns'],
    );
  }
}

class CricketMatch {
  String id;
  MatchFormat format;
  Team? teamA;
  Team? teamB;
  String? tossWinnerId;
  String? tossChoice;
  int maxOvers;
  List<Innings> innings;
  String? winnerId;
  String? result;
  DateTime date;
  bool isComplete;
  final int maxBowlerOvers;

  CricketMatch({
    required this.id,
    required this.format,
    this.teamA,
    this.teamB,
    this.tossWinnerId,
    this.tossChoice,
    this.maxBowlerOvers = 0,
    this.maxOvers = 90,
    List<Innings>? innings,
    this.winnerId,
    this.result,
    DateTime? date,
    this.isComplete = false,
  })  : innings = innings ?? [],
        date = date ?? DateTime.now();

  Innings? get currentInnings =>
      innings.isEmpty ? null : innings.last;

  int get currentInningsNumber => innings.length;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'format': format.name,
      'teamA': teamA?.toMap(),
      'teamB': teamB?.toMap(),
      'tossWinnerId': tossWinnerId,
      'tossChoice': tossChoice,
      'maxBowlerOvers': maxBowlerOvers,
      'maxOvers': maxOvers,
      'innings': innings.map((i) => i.toMap()).toList(),
      'winnerId': winnerId,
      'result': result,
      'date': date.toIso8601String(),
      'isComplete': isComplete,
    };
  }

  factory CricketMatch.fromMap(Map<String, dynamic> map) {
    return CricketMatch(
      id: map['id'] ?? '',
      format: MatchFormat.values.byName(map['format'] ?? 'teams'),
      teamA: map['teamA'] != null ? Team.fromMap(map['teamA'] as Map<String, dynamic>) : null,
      teamB: map['teamB'] != null ? Team.fromMap(map['teamB'] as Map<String, dynamic>) : null,
      tossWinnerId: map['tossWinnerId'],
      tossChoice: map['tossChoice'],
      maxBowlerOvers: map['maxBowlerOvers'] ?? 0,
      maxOvers: map['maxOvers'] ?? 90,
      innings: (map['innings'] as List<dynamic>?)?.map((x) => Innings.fromMap(x as Map<String, dynamic>)).toList(),
      winnerId: map['winnerId'],
      result: map['result'],
      date: map['date'] != null ? DateTime.tryParse(map['date']) : null,
      isComplete: map['isComplete'] ?? false,
    );
  }
}