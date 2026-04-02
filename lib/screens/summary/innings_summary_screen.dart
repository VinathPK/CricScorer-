import 'package:flutter/material.dart';
import '../../models/match.dart';
import '../../theme.dart';
import '../widgets/decorated_background.dart';

class InningsSummaryScreen extends StatelessWidget {
  final CricketMatch match;
  final Innings innings;
  final VoidCallback onNextInnings;
  final VoidCallback onEndGame;

  const InningsSummaryScreen({
    super.key,
    required this.match,
    required this.innings,
    required this.onNextInnings,
    required this.onEndGame,
  });

  @override
  Widget build(BuildContext context) {
    final isLastInnings = match.innings.length >= 2;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: DecoratedBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isLastInnings
                      ? 'Current Innings - Summary'
                      : 'Current Day - Summary',
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.bold),
                ),
                if (!isLastInnings) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE082),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.amber),
                    ),
                    child: const Text("Day's Summary",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
                const SizedBox(height: 24),
                _buildBattingSection(),
                const SizedBox(height: 24),
                _buildBowlingSection(),
                const SizedBox(height: 32),
                Row(
                  children: [
                    if (!isLastInnings) ...[
                      Expanded(
                        child: ElevatedButton(
                          onPressed: onNextInnings,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30)),
                          ),
                          child: const Text('Next Innings',
                              style: TextStyle(
                                  color: Colors.white, fontSize: 16)),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: ElevatedButton(
                        onPressed: onEndGame,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8B0000),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30)),
                        ),
                        child: const Text('End Game',
                            style:
                            TextStyle(color: Colors.white, fontSize: 16)),
                      ),
                    ),
                    if (isLastInnings) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30)),
                          ),
                          child: const Text('Proceed →',
                              style: TextStyle(
                                  color: Colors.white, fontSize: 16)),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBattingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Batting',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Table(
          columnWidths: const {
            0: FixedColumnWidth(35),
            1: FlexColumnWidth(),
            2: FixedColumnWidth(55),
            3: FixedColumnWidth(45),
            4: FixedColumnWidth(30),
            5: FixedColumnWidth(30),
            6: FixedColumnWidth(50),
          },
          children: [
            _tableHeader(['Pos', 'Batters', 'Total Runs', 'Balls', '4s', '6s', 'Avg SR']),
            ...innings.batters.map((b) => _batterRow(b, innings.battingTeam.captainId)),
          ],
        ),
      ],
    );
  }

  Widget _buildBowlingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Bowling',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Table(
          columnWidths: const {
            0: FlexColumnWidth(),
            1: FixedColumnWidth(35),
            2: FixedColumnWidth(30),
            3: FixedColumnWidth(30),
            4: FixedColumnWidth(45),
            5: FixedColumnWidth(30),
          },
          children: [
            _tableHeader(['Bowler', 'O', 'R', 'W', 'E', 'Ex']),
            ...innings.bowlers.map((b) => _bowlerRow(b, innings.bowlingTeam.captainId)),
          ],
        ),
      ],
    );
  }

  TableRow _tableHeader(List<String> headers) {
    return TableRow(
      decoration: const BoxDecoration(color: Color(0xFFDDDDDD)),
      children: headers
          .map((h) => Padding(
        padding:
        const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Text(h,
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 12)),
      ))
          .toList(),
    );
  }

  TableRow _batterRow(BatterScore b, String? captainId) {
    return TableRow(
      children: [
        _cell('${b.position}'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Text("${b.player.name}${b.player.id == captainId ? ' (c)' : ''}", 
              style: const TextStyle(fontSize: 13)),
        ),
        _cell('${b.runs}'),
        _cell('${b.balls}'),
        _cell('${b.fours}'),
        _cell('${b.sixes}'),
        _cell(b.strikeRate.toStringAsFixed(0)),
      ],
    );
  }

  TableRow _bowlerRow(BowlerScore b, String? captainId) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Text("${b.player.name}${b.player.id == captainId ? ' (c)' : ''}",
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 13)),
        ),
        _cell(b.overs),
        _cell('${b.runs}'),
        _cell('${b.wickets}'),
        _cell(b.economy.toStringAsFixed(2)),
        _cell('${b.extras}'),
      ],
    );
  }

  Widget _cell(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Text(text, style: const TextStyle(fontSize: 13)),
    );
  }
}