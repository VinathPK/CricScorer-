import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'models/player.dart';
import 'models/team.dart';
import 'models/match.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String? _uid;

  /// Must be called after login before any data operations.
  void setUserId(String uid) {
    _uid = uid;
  }

  void clearUserId() {
    _uid = null;
  }

  // ─── Collection references (scoped under users/{uid}/) ──────────────────
  CollectionReference get _players =>
      _db.collection('users').doc(_uid!).collection('players');
  CollectionReference get _teams =>
      _db.collection('users').doc(_uid!).collection('teams');
  CollectionReference get _playerStats =>
      _db.collection('users').doc(_uid!).collection('playerStats');
  CollectionReference get _matchHistory =>
      _db.collection('users').doc(_uid!).collection('matchHistory');

  // ─── Data Migration ─────────────────────────────────────────────────────
  /// Migrates top-level collections into the current user's sub-collections.
  /// Only migrates if the user has no existing data yet.
  Future<void> migrateTopLevelData() async {
    // Disabled data migration from old global collections. 
    // This ensures every new account starts with unique, empty data.
  }

  // ═════════════════════════════════════════════════════════════════════════
  // PLAYERS
  // ═════════════════════════════════════════════════════════════════════════

  Future<void> addPlayer(Player player) async {
    await _players.doc(player.id).set({
      'id': player.id,
      'name': player.name,
      'age': player.age,
      'gender': player.gender,
      'teamIds': [],
    });

    await _playerStats.doc(player.id).set({
      'formats': {},
    });
  }

  Future<List<Player>> getPlayers() async {
    final snapshot = await _players.get();
    final List<Player> playersList = [];

    for (final doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      
      // Fetch stats for this player
      final statsDoc = await _playerStats.doc(data['id']).get();
      final statsData = statsDoc.exists ? (statsDoc.data() as Map<String, dynamic>) : null;

      playersList.add(Player.fromMap(data, statsMap: statsData));
    }
    return playersList;
  }

  Future<void> updatePlayer(Player player) async {
    await _players.doc(player.id).update({
      'name': player.name,
      'age': player.age,
      'gender': player.gender,
    });
  }

  Future<void> deletePlayer(String playerId) async {
    await _players.doc(playerId).delete();
    await _playerStats.doc(playerId).delete();
  }

  // ═════════════════════════════════════════════════════════════════════════
  // TEAMS
  // ═════════════════════════════════════════════════════════════════════════

  Future<void> addTeam(Team team) async {
    await _teams.doc(team.id).set({
      'id': team.id,
      'name': team.name,
      'primaryColor': team.primaryColor,
      'secondaryColor': team.secondaryColor,
      'captainId': team.captainId,
      'playerIds': team.players.map((p) => p.id).toList(),
      'matchesPlayed': team.totalMatches,
      'wins': team.wins,
      'losses': team.losses,
      'draws': team.draws,
      'noResults': team.noResults,
      'matchIds': [],
      'dateCreated': FieldValue.serverTimestamp(),
    });

    for (final player in team.players) {
      await _players.doc(player.id).update({
        'teamIds': FieldValue.arrayUnion([team.id]),
      });
    }
  }

  Future<List<Team>> getTeams() async {
    final snapshot = await _teams.get();
    List<Team> teams = [];
    for (final doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final playerIds = List<String>.from(data['playerIds'] ?? []);

      final List<Player> players = [];
      for (final pid in playerIds) {
        final playerDoc = await _players.doc(pid).get();
        if (playerDoc.exists) {
          final pdata = playerDoc.data() as Map<String, dynamic>;
          players.add(Player(
            id: pdata['id'],
            name: pdata['name'],
            age: pdata['age'],
            gender: pdata['gender'],
          ));
        }
      }

      teams.add(Team.fromMap(data, players: players));
    }
    return teams;
  }

  Future<void> updateTeam(Team team) async {
    await _teams.doc(team.id).update({
      'name': team.name,
      'primaryColor': team.primaryColor,
      'secondaryColor': team.secondaryColor,
      'captainId': team.captainId,
      'playerIds': team.players.map((p) => p.id).toList(),
      'wins': team.wins,
      'losses': team.losses,
      'draws': team.draws,
      'noResults': team.noResults,
    });
  }

  Future<void> deleteTeam(String teamId) async {
    await _teams.doc(teamId).delete();
  }

  // ═════════════════════════════════════════════════════════════════════════
  // MATCH HISTORY
  // ═════════════════════════════════════════════════════════════════════════

  Future<void> saveMatch(CricketMatch match) async {
    if (match.innings.isEmpty) return;

    // To prevent duplicate stats updates if the button is tapped twice
    final existing = await _matchHistory.doc(match.id).get();
    if (existing.exists) {
      debugPrint('Match ${match.id} already exists. Skipping stat updates.');
      return;
    }

    await _matchHistory.doc(match.id).set(match.toMap());

    await _updateTeamStats(match);
    await _updatePlayerStats(match);
  }

  Future<void> _updateTeamStats(CricketMatch match) async {
    final teams = [match.teamA, match.teamB].whereType<Team>();
    final isTie = match.result == 'Match Tied' || match.winnerId == null;

    final overKey = match.maxOvers.toString();

    for (final team in teams) {
      final isWinner = team.id == match.winnerId;
      final isLoser = !isWinner && !isTie;

      await _teams.doc(team.id).set({
        'matchesPlayed': FieldValue.increment(1),
        'wins': isWinner ? FieldValue.increment(1) : FieldValue.increment(0),
        'losses': isLoser ? FieldValue.increment(1) : FieldValue.increment(0),
        'draws': isTie ? FieldValue.increment(1) : FieldValue.increment(0),
        'matchIds': FieldValue.arrayUnion([match.id]),
        'formats': {
          overKey: {
            'matches': FieldValue.increment(1),
            'wins': isWinner ? FieldValue.increment(1) : FieldValue.increment(0),
            'losses': isLoser ? FieldValue.increment(1) : FieldValue.increment(0),
            'draws': isTie ? FieldValue.increment(1) : FieldValue.increment(0),
          }
        }
      }, SetOptions(merge: true));
    }
  }

  Future<void> _updatePlayerStats(CricketMatch match) async {
    final overKey = match.maxOvers.toString();

    // 1. Identify all match participants (Everyone in both squads)
    final allPlayers = <Player>{};
    if (match.teamA != null) allPlayers.addAll(match.teamA!.players);
    if (match.teamB != null) allPlayers.addAll(match.teamB!.players);

    // 2. Increment matches played for every participant
    for (final player in allPlayers) {
      await _playerStats.doc(player.id).set({
        'formats': {
          overKey: {
            'matchesPlayed': FieldValue.increment(1),
          }
        }
      }, SetOptions(merge: true));
    }

    // 3. Update batting stats
    for (final innings in match.innings) {
      for (final batter in innings.batters) {
        final pid = batter.player.id;

        await _playerStats.doc(pid).set({
          'formats': {
            overKey: {
              'runsScored': FieldValue.increment(batter.runs),
              'ballsFaced': FieldValue.increment(batter.balls),
              'outCount': batter.isOut ? FieldValue.increment(1) : FieldValue.increment(0),
              'fours': FieldValue.increment(batter.fours),
              'sixes': FieldValue.increment(batter.sixes),
              'fifties': batter.runs >= 50 && batter.runs < 100
                  ? FieldValue.increment(1)
                  : FieldValue.increment(0),
              'hundreds': batter.runs >= 100
                  ? FieldValue.increment(1)
                  : FieldValue.increment(0),
            }
          }
        }, SetOptions(merge: true));
      }

      // 4. Update bowling stats
      for (final bowler in innings.bowlers) {
        final pid = bowler.player.id;

        await _playerStats.doc(pid).set({
          'formats': {
            overKey: {
              'oversBowled': FieldValue.increment(
                  int.parse(bowler.overs.split('.')[0])),
              'ballsBowled': FieldValue.increment(bowler.ballsBowled),
              'runsConceded': FieldValue.increment(bowler.runs),
              'wicketsTaken': FieldValue.increment(bowler.wickets),
            }
          }
        }, SetOptions(merge: true));
      }

      // Aggregate fielding stats for this innings
      final catchesTally = <String, int>{};
      final runOutsTally = <String, int>{};
      final stumpingsTally = <String, int>{};

      for (final batter in innings.batters) {
        if (batter.isOut && batter.fielderId != null) {
          final fid = batter.fielderId!;
          if (batter.wicketMode == WicketMode.caught) {
            catchesTally[fid] = (catchesTally[fid] ?? 0) + 1;
          } else if (batter.wicketMode == WicketMode.runOut) {
            runOutsTally[fid] = (runOutsTally[fid] ?? 0) + 1;
          } else if (batter.wicketMode == WicketMode.stumped) {
            stumpingsTally[fid] = (stumpingsTally[fid] ?? 0) + 1;
          }
        }
      }

      final fielders = <String>{
        ...catchesTally.keys,
        ...runOutsTally.keys,
        ...stumpingsTally.keys
      };

      for (final fid in fielders) {
        await _playerStats.doc(fid).set({
          'formats': {
            overKey: {
              'catches': FieldValue.increment(catchesTally[fid] ?? 0),
              'runOuts': FieldValue.increment(runOutsTally[fid] ?? 0),
              'stumpings': FieldValue.increment(stumpingsTally[fid] ?? 0),
            }
          }
        }, SetOptions(merge: true));
      }
    }
  }

  Future<List<Map<String, dynamic>>> getMatchHistory() async {
    final snapshot = await _matchHistory.get();
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      data['matchId'] = doc.id;
      return data;
    }).toList();
  }

  // ═════════════════════════════════════════════════════════════════════════
  // PLAYER STATS
  // ═════════════════════════════════════════════════════════════════════════

  Future<Map<String, dynamic>> getPlayerStats(String playerId) async {
    final doc = await _playerStats.doc(playerId).get();
    if (!doc.exists) return {};
    final data = doc.data() as Map<String, dynamic>;
    return data['formats'] ?? {};
  }

  double calcBattingAverage(int runs, int matches) =>
      matches == 0 ? 0 : runs / matches;

  double calcStrikeRate(int runs, int balls) =>
      balls == 0 ? 0 : (runs / balls) * 100;

  double calcBowlingAverage(int runs, int wickets) =>
      wickets == 0 ? 0 : runs / wickets;

  double calcEconomyRate(int runs, int balls) =>
      balls == 0 ? 0 : (runs / balls) * 6;

  double calcBowlingStrikeRate(int balls, int wickets) =>
      wickets == 0 ? 0 : balls / wickets;
}