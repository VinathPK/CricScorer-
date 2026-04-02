import 'package:flutter/material.dart';
import '../../models/player.dart';
import '../../theme.dart';
import '../widgets/decorated_background.dart';

class PlayerDetailScreen extends StatelessWidget {
  final Player player;
  const PlayerDetailScreen({super.key, required this.player});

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
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _infoColumn('Age', '${player.age}'),
                          const SizedBox(width: 80),
                          _infoColumn('Gender', player.gender),
                          const SizedBox(width: 80),
                          _infoColumn('Matches', '${player.totalMatches}'),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _statBadge('Runs: ${player.totalRuns}', AppTheme.primaryDark,
                              Colors.white),
                          _statBadge('6s: ${player.totalSixes}', AppTheme.accentGreen,
                              Colors.white),
                          _statBadge('4s: ${player.totalFours}', AppTheme.accentYellow,
                              Colors.black),
                        ],
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        'Batting',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      if (player.formatStats.isEmpty)
                        const Text('No batting stats recorded yet.',
                            style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic))
                      else
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Table(
                            defaultColumnWidth: const IntrinsicColumnWidth(),
                            children: [
                              // Header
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
                              // Rows
                              ...player.formatStats.entries.map((entry) {
                                final stats = entry.value;
                                return TableRow(
                                  children: [
                                    _tableCell(entry.key),
                                    _tableCell('${stats.matches}'),
                                    _tableCell('${stats.runs}'),
                                    _tableCell(stats.average.toStringAsFixed(1)),
                                    _tableCell(stats.strikeRate.toStringAsFixed(1)),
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
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _statBadge('Wkts: ${player.totalWickets}', Colors.red.shade700,
                              Colors.white),
                          _statBadge('Econ: ${player.overallEconomy.toStringAsFixed(1)}', Colors.green.shade700,
                              Colors.white),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (player.formatStats.values.every((s) => s.ballsBowled == 0 && s.wickets == 0))
                        const Text('No bowling stats recorded yet.',
                            style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic))
                      else
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Table(
                            defaultColumnWidth: const IntrinsicColumnWidth(),
                            children: [
                              // Header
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
                              // Rows
                              ...player.formatStats.entries.where((e) => e.value.ballsBowled > 0 || e.value.wickets > 0).map((entry) {
                                final stats = entry.value;
                                return TableRow(
                                  children: [
                                    _tableCell(entry.key),
                                    _tableCell('${stats.matches}'),
                                    _tableCell('${stats.wickets}'),
                                    _tableCell(stats.economy.toStringAsFixed(1)),
                                    _tableCell(stats.bowlingAvg.toStringAsFixed(1)),
                                    _tableCell(stats.bowlingSR.toStringAsFixed(1)),
                                  ],
                                );
                              }),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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