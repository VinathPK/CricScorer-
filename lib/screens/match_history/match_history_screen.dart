import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../firebase_service.dart';
import '../../models/match.dart';
import '../../theme.dart';
import '../scoring/scorecard_summary_screen.dart';
import '../../widgets/app_click_effect.dart';
import '../widgets/decorated_background.dart';

class MatchHistoryScreen extends StatefulWidget {
  const MatchHistoryScreen({super.key});

  @override
  State<MatchHistoryScreen> createState() => _MatchHistoryScreenState();
}

class _MatchHistoryScreenState extends State<MatchHistoryScreen> {
  final _firebase = FirebaseService();
  List<CricketMatch> _matches = [];
  List<CricketMatch> _filtered = [];
  bool _isLoading = true;

  final _teamAController = TextEditingController();
  final _teamBController = TextEditingController();
  DateTime? _dateFilter;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadMatches();
  }

  @override
  void dispose() {
    _teamAController.dispose();
    _teamBController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadMatches() async {
    setState(() => _isLoading = true);
    try {
      final raw = await _firebase.getMatchHistory();
      final List<CricketMatch> parsedMatches = [];

      for (var map in raw) {
        try {
          // Identify if it's the new schema by checking for 'format' or 'teamA'
          if (map.containsKey('format') || map.containsKey('teamA')) {
            parsedMatches.add(CricketMatch.fromMap(map));
          }
        } catch (e) {
          debugPrint('Skipping invalid or legacy match: $e');
        }
      }

      parsedMatches.sort((a, b) => b.date.compareTo(a.date));

      if (!mounted) return;
      setState(() {
        _matches = parsedMatches;
        _applyFilters();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading match history: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _onFilterChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      setState(() => _applyFilters());
    });
  }

  void _applyFilters() {
    final teamAInput = _teamAController.text.trim().toLowerCase();
    final teamBInput = _teamBController.text.trim().toLowerCase();

    _filtered = _matches.where((m) {
      final team1Name = (m.teamA?.name ?? '').toLowerCase();
      final team2Name = (m.teamB?.name ?? '').toLowerCase();

      if (teamAInput.isNotEmpty) {
        if (!team1Name.contains(teamAInput) && !team2Name.contains(teamAInput)) {
          return false;
        }
      }

      if (teamBInput.isNotEmpty) {
        if (!team1Name.contains(teamBInput) && !team2Name.contains(teamBInput)) {
          return false;
        }
      }

      if (_dateFilter != null) {
        if (m.date.year != _dateFilter!.year ||
            m.date.month != _dateFilter!.month ||
            m.date.day != _dateFilter!.day) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: DecoratedBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            _buildFilters(),
            _buildTableHeader(),
            Expanded(child: _buildMatchList()),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Match\nHistory',
            style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, height: 1.1),
          ),
          AppClickEffect(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade400),
                  ),
                  child: TextField(
                    controller: _teamAController,
                    onChanged: (_) => _onFilterChanged(),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s]')),
                    ],
                    decoration: const InputDecoration(
                      hintText: 'Team A',
                      hintStyle: TextStyle(color: Colors.grey),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('v/s',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              AppClickEffect(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _dateFilter ?? DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  setState(() {
                    _dateFilter = picked;
                    _applyFilters();
                  });
                },
                onLongPress: () {
                  setState(() {
                    _dateFilter = null;
                    _applyFilters();
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _dateFilter != null ? Colors.black : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade400),
                  ),
                  child: Icon(Icons.calendar_today,
                      color: _dateFilter != null ? Colors.white : Colors.black,
                      size: 20),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade400),
                  ),
                  child: TextField(
                    controller: _teamBController,
                    onChanged: (_) => _onFilterChanged(),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s]')),
                    ],
                    decoration: const InputDecoration(
                      hintText: 'Team B',
                      hintStyle: TextStyle(color: Colors.grey),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
          if (_dateFilter != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Text(
                    'Date: ${DateFormat('dd MMM yyyy').format(_dateFilter!)}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(width: 8),
                  AppClickEffect(
                    onTap: () {
                      setState(() {
                        _dateFilter = null;
                        _applyFilters();
                      });
                    },
                    child: const Icon(Icons.close, size: 16, color: Colors.red),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: const [
          Expanded(
              flex: 3,
              child: Text('Match',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
          Expanded(
              flex: 2,
              child: Text('Winner',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
          Expanded(
              flex: 2,
              child: Text('Date',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  textAlign: TextAlign.end)),
        ],
      ),
    );
  }

  Widget _buildMatchList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_filtered.isEmpty) {
      return const Center(
        child: Text('No matches found',
            style: TextStyle(color: Colors.grey, fontSize: 16)),
      );
    }

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: _filtered.length,
          separatorBuilder: (_, __) =>
              Divider(height: 1, color: Colors.grey.shade200),
          itemBuilder: (context, index) {
            final match = _filtered[index];
            return _buildMatchRow(match);
          },
        ),
      ),
    );
  }

  Widget _buildMatchRow(CricketMatch match) {
    final team1Name = match.teamA?.name ?? '?';
    final team2Name = match.teamB?.name ?? '?';
    
    int team1Score = 0;
    int team1Wickets = 0;
    int team2Score = 0;
    int team2Wickets = 0;

    if (match.innings.isNotEmpty) {
      team1Score = match.innings[0].totalRuns;
      team1Wickets = match.innings[0].wickets;
    }
    if (match.innings.length > 1) {
      team2Score = match.innings[1].totalRuns;
      team2Wickets = match.innings[1].wickets;
    }

    String winnerName = '-';
    if (match.result != null && match.result!.isNotEmpty) {
      if (match.winnerId == match.teamA?.id) {
        winnerName = match.teamA?.name ?? '-';
      } else if (match.winnerId == match.teamB?.id) {
        winnerName = match.teamB?.name ?? '-';
      } else {
        winnerName = 'Tie/Draw';
      }
    }

    final dateStr = DateFormat('dd/MM/yy').format(match.date);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ScorecardSummaryScreen(match: match),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$team1Name vs $team2Name',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13),
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text('$team1Score/$team1Wickets  v  $team2Score/$team2Wickets',
                      style: TextStyle(
                          color: Colors.grey.shade600, fontSize: 12)),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(winnerName,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                      fontSize: 13),
                  overflow: TextOverflow.ellipsis),
            ),
            Expanded(
              flex: 2,
              child: Text(dateStr,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                  textAlign: TextAlign.end),
            ),
          ],
        ),
      ),
    );
  }
}