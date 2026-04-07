import 'package:flutter/material.dart';
import '../../models/player.dart';
import '../../models/team.dart';
import '../../app_state.dart';
import '../../theme.dart';
import '../widgets/decorated_background.dart';

class PlayerDetailScreen extends StatelessWidget {
  final Player player;
  final Team? team;
  const PlayerDetailScreen({super.key, required this.player, this.team});

  @override
  Widget build(BuildContext context) {
    final Map<String, PlayerStats> statsToDisplay =
        team != null ? _calculateTeamSpecificStats() : player.formatStats;

    final int totalMatches =
        statsToDisplay.values.fold(0, (sum, s) => sum + s.matches);
    final int totalRuns =
        statsToDisplay.values.fold(0, (sum, s) => sum + s.runs);
    final int totalSixes =
        statsToDisplay.values.fold(0, (sum, s) => sum + s.sixes);
    final int totalFours =
        statsToDisplay.values.fold(0, (sum, s) => sum + s.fours);
    final int totalWickets =
        statsToDisplay.values.fold(0, (sum, s) => sum + s.wickets);

    final double overallEconomy = () {
      final runs =
          statsToDisplay.values.fold(0, (sum, s) => sum + s.runsConceded);
      final balls =
          statsToDisplay.values.fold(0, (sum, s) => sum + s.ballsBowled);
      return balls > 0 ? (runs / balls) * 6 : 0.0;
    }();

    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: DecoratedBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                if (team != null)
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline,
                              size: 16, color: Colors.blue.shade800),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Viewing stats for ${team!.name} only.',
                              style: TextStyle(
                                  color: Colors.blue.shade900,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _infoColumn('Age', '${player.age}'),
                            const Spacer(),
                            _infoColumn('Gender', player.gender),
                            const Spacer(),
                            _infoColumn('Matches', '$totalMatches'),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _statBadge('Runs: $totalRuns', AppTheme.primaryDark,
                                Colors.white),
                            _statBadge('6s: $totalSixes', AppTheme.accentGreen,
                                Colors.white),
                            _statBadge('4s: $totalFours', AppTheme.accentYellow,
                                Colors.black),
                          ],
                        ),
                        const SizedBox(height: 32),
                        const Text(
                          'Batting',
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        if (statsToDisplay.isEmpty)
                          const Text('No batting stats recorded yet.',
                              style: TextStyle(
                                  color: Colors.grey,
                                  fontStyle: FontStyle.italic))
                        else
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Table(
                              defaultColumnWidth: const IntrinsicColumnWidth(),
                              children: [
                                TableRow(
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  children: [
                                    _tableHeader('Format'),
                                    _tableHeader('Mat'),
                                    _tableHeader('Runs'),
                                    _tableHeader('Avg'),
                                    _tableHeader('S/R'),
                                    _tableHeader('4s'),
                                    _tableHeader('6s'),
                                  ],
                                ),
                                ...statsToDisplay.entries.map((entry) {
                                  final stats = entry.value;
                                  return TableRow(
                                    children: [
                                      _tableCell(entry.key),
                                      _tableCell('${stats.matches}'),
                                      _tableCell('${stats.runs}'),
                                      _tableCell(
                                          stats.average.toStringAsFixed(1)),
                                      _tableCell(
                                          stats.strikeRate.toStringAsFixed(1)),
                                      _tableCell('${stats.fours}'),
                                      _tableCell('${stats.sixes}'),
                                    ],
                                  );
                                }),
                              ],
                            ),
                          ),
                        const SizedBox(height: 32),
                        const Text(
                          'Bowling',
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _statBadge('Wkts: $totalWickets',
                                Colors.red.shade700, Colors.white),
                            _statBadge(
                                'Econ: ${overallEconomy.toStringAsFixed(1)}',
                                Colors.green.shade700,
                                Colors.white),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (statsToDisplay.values.every(
                            (s) => s.ballsBowled == 0 && s.wickets == 0))
                          const Text('No bowling stats recorded yet.',
                              style: TextStyle(
                                  color: Colors.grey,
                                  fontStyle: FontStyle.italic))
                        else
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Table(
                              defaultColumnWidth: const IntrinsicColumnWidth(),
                              children: [
                                TableRow(
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  children: [
                                    _tableHeader('Format'),
                                    _tableHeader('Mat'),
                                    _tableHeader('Wkts'),
                                    _tableHeader('Econ'),
                                    _tableHeader('Avg'),
                                    _tableHeader('S/R'),
                                  ],
                                ),
                                ...statsToDisplay.entries
                                    .where((e) =>
                                        e.value.ballsBowled > 0 ||
                                        e.value.wickets > 0)
                                    .map((entry) {
                                  final stats = entry.value;
                                  return TableRow(
                                    children: [
                                      _tableCell(entry.key),
                                      _tableCell('${stats.matches}'),
                                      _tableCell('${stats.wickets}'),
                                      _tableCell(
                                          stats.economy.toStringAsFixed(1)),
                                      _tableCell(
                                          stats.bowlingAvg.toStringAsFixed(1)),
                                      _tableCell(
                                          stats.bowlingSR.toStringAsFixed(1)),
                                    ],
                                  );
                                }),
                              ],
                            ),
                          ),
                        if (team != null) ...[
                          const SizedBox(height: 48),
                          Center(
                            child: Text(
                              'To view overall player stats, please go to the Players\npage from the home screen.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 13,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Map<String, PlayerStats> _calculateTeamSpecificStats() {
    final Map<String, PlayerStats> filteredStats = {};
    final history = AppState().matchHistory;

    for (final match in history) {
      final format = match.maxOvers.toString();
      bool matchAddedForThisPlayer = false;

      for (final innings in match.innings) {
        final isBattingTeam = innings.battingTeam.id == team!.id;
        final isBowlingTeam = innings.bowlingTeam.id == team!.id;

        if (isBattingTeam || isBowlingTeam) {
          filteredStats.putIfAbsent(format, () => PlayerStats());

          if (isBattingTeam) {
            try {
              final score =
                  innings.batters.firstWhere((b) => b.player.id == player.id);
              filteredStats[format]!.runs += score.runs;
              filteredStats[format]!.ballsFaced += score.balls;
              filteredStats[format]!.fours += score.fours;
              filteredStats[format]!.sixes += score.sixes;
              if (score.isOut) filteredStats[format]!.outCount += 1;

              if (!matchAddedForThisPlayer) {
                filteredStats[format]!.matches += 1;
                matchAddedForThisPlayer = true;
              }
            } catch (_) {}
          }

          if (isBowlingTeam) {
            try {
              final score =
                  innings.bowlers.firstWhere((b) => b.player.id == player.id);
              filteredStats[format]!.ballsBowled += score.ballsBowled;
              filteredStats[format]!.runsConceded += score.runs;
              filteredStats[format]!.wickets += score.wickets;

              if (!matchAddedForThisPlayer) {
                filteredStats[format]!.matches += 1;
                matchAddedForThisPlayer = true;
              }
            } catch (_) {}
          }
        }
      }
    }
    return filteredStats;
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.arrow_back,
                  color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 16),
          Text(player.name,
              style: const TextStyle(
                  fontSize: 28, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _infoColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text(value, style: const TextStyle(fontSize: 20)),
      ],
    );
  }

  Widget _statBadge(String text, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
            fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
      ),
    );
  }

  Widget _tableHeader(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Text(label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
    );
  }

  Widget _tableCell(String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Text(value, style: const TextStyle(fontSize: 14)),
    );
  }
}