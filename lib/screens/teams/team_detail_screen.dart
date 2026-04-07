import 'package:flutter/material.dart';
import '../../app_state.dart';
import '../../models/player.dart';
import '../../models/team.dart';
import '../../windows/select_captain_dialog.dart';
import '../../theme.dart';
import '../widgets/decorated_background.dart';
import 'team_players_screen.dart';
import '../../widgets/app_click_effect.dart';

class TeamDetailScreen extends StatefulWidget {
  final Team team;
  const TeamDetailScreen({super.key, required this.team});

  @override
  State<TeamDetailScreen> createState() => _TeamDetailScreenState();
}

class _TeamDetailScreenState extends State<TeamDetailScreen> {
  final _appState = AppState();
  late Team _team;

  @override
  void initState() {
    super.initState();
    _team = widget.team;
  }

  Future<void> _changeCaptain() async {
    final newCaptain = await showDialog<Player>(
      context: context,
      builder: (_) => SelectCaptainDialog(
        players: _team.players,
        teamName: _team.name,
      ),
    );

    if (newCaptain != null && newCaptain.id != _team.captainId) {
      setState(() {
        _team.captainId = newCaptain.id;
      });
      await _appState.updateTeam(_team);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Captain changed to ${newCaptain.name}')),
        );
      }
    }
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return Colors.grey;
    }
  }

  String _colorToHex(Color color) {
    return '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
  }

  Future<void> _editTeamColor(bool isPrimary) async {
    final currentColor = _parseColor(isPrimary ? _team.primaryColor : _team.secondaryColor);
    
    final newColor = await showDialog<Color>(
      context: context,
      builder: (_) => _ColorPickerDialog(initialColor: currentColor),
    );

    if (newColor != null) {
      setState(() {
        if (isPrimary) {
          _team.primaryColor = _colorToHex(newColor);
        } else {
          _team.secondaryColor = _colorToHex(newColor);
        }
      });
      await _appState.updateTeam(_team);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${isPrimary ? 'Primary' : 'Secondary'} color updated!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                _buildCaptainRow(),
                _buildColorsRow(),
                const SizedBox(height: 20),
                _buildStatsCards(),
                const SizedBox(height: 24),
                _buildPerformanceTable(context),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCaptainRow() {
    final captain = _team.captain;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black12),
        ),
        child: Row(
          children: [
            const Icon(Icons.stars, color: Color(0xFF8B0000), size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('TEAM CAPTAIN',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey)),
                  Text(captain?.name ?? 'No Captain Assigned',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: _changeCaptain,
              icon: const Icon(Icons.edit, size: 18),
              label: const Text('Change'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF8B0000),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorsRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('TEAM COLORS',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildColorTile(
                    'Primary',
                    _parseColor(_team.primaryColor),
                    () => _editTeamColor(true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildColorTile(
                    'Secondary',
                    _parseColor(_team.secondaryColor),
                    () => _editTeamColor(false),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorTile(String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.black12),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const Text('Edit', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF8B0000))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          GestureDetector(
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
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              _team.name,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          AppClickEffect(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TeamPlayersScreen(team: _team),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFDDDDDD),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.black, width: 2.0),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.people, size: 20),
                  SizedBox(width: 6),
                  Text(
                    'Players',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                  child: _buildStatCard(
                      'Wins', _team.wins, AppTheme.winGreen, true)),
              const SizedBox(width: 12),
              Expanded(
                  child: _buildStatCard(
                      'Losses', _team.losses, AppTheme.lossRed, true)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: _buildStatCard(
                      'Draws', _team.draws, AppTheme.drawGrey, false)),
              const SizedBox(width: 12),
              Expanded(
                  child: _buildStatCard('No Result', _team.noResults,
                      AppTheme.noResultBrown, false)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, int value, Color color, bool showPercent) {
    final double percent = _team.totalMatches == 0
        ? 0
        : (value / _team.totalMatches) * 100;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
                color: Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$value',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold),
              ),
              if (showPercent) ...[
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '(${percent.toStringAsFixed(1)}%)',
                    style: const TextStyle(color: Colors.white60, fontSize: 14),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceTable(BuildContext context) {
    if (_team.formats.isEmpty && _team.totalMatches == 0) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(
          child: Text('No match data available for this team.',
              style: TextStyle(color: Colors.grey, fontSize: 16)),
        ),
      );
    }

    final List<DataRow> rows = [];

    if (_team.formats.isEmpty) {
      // Show overall fallback for historical data
      rows.add(DataRow(cells: [
        const DataCell(Text('Overall',
            style: TextStyle(fontWeight: FontWeight.w500))),
        DataCell(Text('${_team.totalMatches}')),
        DataCell(Text('${_team.wins}',
            style: const TextStyle(
                color: Colors.green, fontWeight: FontWeight.bold))),
        DataCell(Text('${_team.losses}',
            style: const TextStyle(
                color: Colors.red, fontWeight: FontWeight.bold))),
      ]));
    } else {
      // Sort and show format breakdown
      final sortedKeys = _team.formats.keys.toList()
        ..sort((a, b) => int.parse(a).compareTo(int.parse(b)));

      for (var key in sortedKeys) {
        final stats = _team.formats[key]!;
        rows.add(DataRow(cells: [
          DataCell(Text('$key Overs',
              style: const TextStyle(fontWeight: FontWeight.w500))),
          DataCell(Text('${stats.matches}')),
          DataCell(Text('${stats.wins}',
              style: const TextStyle(
                  color: Colors.green, fontWeight: FontWeight.bold))),
          DataCell(Text('${stats.losses}',
              style: const TextStyle(
                  color: Colors.red, fontWeight: FontWeight.bold))),
        ]));
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Performance',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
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
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 40,
                headingRowColor: WidgetStateProperty.all(Colors.grey.shade50),
                columns: const [
                  DataColumn(
                      label: Text('Format',
                          style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(
                      label: Text('Mat',
                          style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(
                      label: Text('Wins',
                          style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(
                      label: Text('Losses',
                          style: TextStyle(fontWeight: FontWeight.bold))),
                ],
                rows: rows,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorPickerDialog extends StatefulWidget {
  final Color initialColor;
  const _ColorPickerDialog({required this.initialColor});

  @override
  State<_ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<_ColorPickerDialog> {
  late Color _selected;

  final List<Color> _availableColors = [
    Colors.red, Colors.pink, Colors.purple, Colors.deepPurple,
    Colors.indigo, Colors.blue, Colors.lightBlue, Colors.cyan,
    Colors.teal, Colors.green, Colors.lightGreen, Colors.lime,
    Colors.yellow, Colors.amber, Colors.orange, Colors.deepOrange,
    Colors.brown, Colors.grey, Colors.blueGrey, Colors.black,
    Colors.white,
  ];

  @override
  void initState() {
    super.initState();
    _selected = widget.initialColor;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFFF0F0F0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Colors.black, width: 2),
      ),
      title: const Text('Pick Team Color',
          style: TextStyle(fontWeight: FontWeight.bold)),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 60,
              width: double.infinity,
              decoration: BoxDecoration(
                color: _selected,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black26),
              ),
              alignment: Alignment.center,
              child: Text(
                'PREVIEW',
                style: TextStyle(
                  color: _selected.computeLuminance() > 0.5 ? Colors.black : Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Flexible(
              child: GridView.builder(
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: _availableColors.length,
                itemBuilder: (context, index) {
                  final color = _availableColors[index];
                  final isSelected = color.value == _selected.value;
                  return GestureDetector(
                    onTap: () => setState(() => _selected = color),
                    child: Container(
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? Colors.black : Colors.black12,
                          width: isSelected ? 3 : 1,
                        ),
                        boxShadow: isSelected ? [
                          BoxShadow(
                            color: color.withOpacity(0.5),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          )
                        ] : [],
                      ),
                      child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _selected),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF8B0000),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Confirm', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}