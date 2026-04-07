import 'package:flutter/material.dart';
import 'models/player.dart';
import 'models/team.dart';
import 'models/match.dart';
import 'firebase_service.dart';

class AppState extends ChangeNotifier {
  static final AppState _instance = AppState._internal();
  factory AppState() => _instance;
  AppState._internal();

  final FirebaseService _firebase = FirebaseService();

  List<Player> players = [];
  List<Team> teams = [];
  List<CricketMatch> matchHistory = [];
  CricketMatch? currentMatch;

  final List<Player> _pendingPlayers = [];
  final List<Team> _pendingTeams = [];

  bool isLoadingPlayers = false;
  bool isLoadingTeams = false;
  bool isLoadingHistory = false;

  // ═══════════════════════════════════════════════════
  // INIT
  // ═══════════════════════════════════════════════════

  Future<void> init() async {
    await Future.wait([
      fetchPlayers(),
      fetchTeams(),
      fetchMatchHistory(),
    ]);
  }

  /// Clears all cached data — call on sign-out.
  void reset() {
    players = [];
    teams = [];
    matchHistory = [];
    currentMatch = null;
    _pendingPlayers.clear();
    _pendingTeams.clear();
    isLoadingPlayers = false;
    isLoadingTeams = false;
    isLoadingHistory = false;
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════
  // PLAYERS
  // ═══════════════════════════════════════════════════

  Future<void> fetchPlayers({bool force = false}) async {
    if (players.isNotEmpty && !force) return;
    
    isLoadingPlayers = true;
    notifyListeners();
    try {
      players = await _firebase.getPlayers();
    } catch (e) {
      debugPrint('Error fetching players: $e');
    }
    isLoadingPlayers = false;
    notifyListeners();
  }

  Future<void> addPlayer(Player player) async {
    try {
      await _firebase.addPlayer(player);
      players.add(player);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding player: $e');
    }
  }

  void addPendingPlayer(Player player) {
    _pendingPlayers.add(player);
    players.add(player);
    notifyListeners();
  }

  Future<void> flushPendingPlayers() async {
    for (final player in _pendingPlayers) {
      try {
        await _firebase.addPlayer(player);
      } catch (e) {
        debugPrint('Error flushing pending player ${player.name}: $e');
      }
    }
    _pendingPlayers.clear();
  }

  Future<void> updatePlayer(Player player) async {
    try {
      await _firebase.updatePlayer(player);
      final index = players.indexWhere((p) => p.id == player.id);
      if (index != -1) {
        players[index] = player;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating player: $e');
    }
  }

  Future<void> deletePlayer(String playerId) async {
    try {
      await _firebase.deletePlayer(playerId);
      players.removeWhere((p) => p.id == playerId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting player: $e');
    }
  }

  // ═══════════════════════════════════════════════════
  // TEAMS
  // ═══════════════════════════════════════════════════

  Future<void> fetchTeams({bool force = false}) async {
    if (teams.isNotEmpty && !force) return;

    isLoadingTeams = true;
    notifyListeners();
    try {
      teams = await _firebase.getTeams();
    } catch (e) {
      debugPrint('Error fetching teams: $e');
    }
    isLoadingTeams = false;
    notifyListeners();
  }

  Future<void> addTeam(Team team) async {
    try {
      await _firebase.addTeam(team);
      teams.add(team);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding team: $e');
    }
  }

  // Holds team locally, does NOT write to Firebase yet
  void addPendingTeam(Team team) {
    _pendingTeams.add(team);
    teams.add(team);
    notifyListeners();
  }

  Future<void> flushPendingTeams() async {
    for (final team in _pendingTeams) {
      try {
        await _firebase.addTeam(team);
      } catch (e) {
        debugPrint('Error flushing pending team ${team.name}: $e');
      }
    }
    _pendingTeams.clear();
  }

  Future<void> updateTeam(Team team) async {
    try {
      await _firebase.updateTeam(team);
      final index = teams.indexWhere((t) => t.id == team.id);
      if (index != -1) {
        teams[index] = team;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating team: $e');
    }
  }

  Future<void> deleteTeam(String teamId) async {
    try {
      await _firebase.deleteTeam(teamId);
      teams.removeWhere((t) => t.id == teamId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting team: $e');
    }
  }

  // ═══════════════════════════════════════════════════
  // MATCH
  // ═══════════════════════════════════════════════════

  void setCurrentMatch(CricketMatch match) {
    currentMatch = match;
    notifyListeners();
  }

  Future<void> saveCompletedMatch(CricketMatch match) async {
    try {
      await flushPendingPlayers();
      await flushPendingTeams();
      await _firebase.saveMatch(match);
      matchHistory.add(match);
      currentMatch = null;
      await fetchTeams(force: true);
      await fetchPlayers(force: true);
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving match: $e');
      rethrow;
    }
  }

  Future<void> fetchMatchHistory() async {
    isLoadingHistory = true;
    notifyListeners();
    try {
      final raw = await _firebase.getMatchHistory();
      matchHistory = raw.map((m) => CricketMatch.fromMap(m)).toList();
      debugPrint('Fetched ${matchHistory.length} matches from history');
    } catch (e) {
      debugPrint('Error fetching match history: $e');
    }
    isLoadingHistory = false;
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════
  // SEARCH HELPERS
  // ═══════════════════════════════════════════════════

  List<Player> searchPlayers(String query) {
    if (query.isEmpty) return players;
    return players
        .where((p) => p.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  List<Team> searchTeams(String query) {
    if (query.isEmpty) return teams;
    return teams
        .where((t) => t.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  // ═══════════════════════════════════════════════════
  // UTILS
  // ═══════════════════════════════════════════════════

  String generateId() => DateTime.now().millisecondsSinceEpoch.toString();
}