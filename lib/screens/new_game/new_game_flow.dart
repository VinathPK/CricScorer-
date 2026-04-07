import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app_state.dart';
import '../../models/match.dart';
import '../../models/team.dart';
import '../../models/player.dart';
import '../widgets/trapezoid_painter.dart';
import '../../windows/create_team_dialog.dart';
import '../../windows/select_captain_dialog.dart';
import '../scoring/live_scoring_screen.dart';
import '../../widgets/app_click_effect.dart';
import 'dart:ui';

class NewGameFlow extends StatelessWidget {
  const NewGameFlow({super.key});

  @override
  Widget build(BuildContext context) {
    return _OversDialog(format: MatchFormat.teams);
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SELECT FORMAT DIALOG
// ═════════════════════════════════════════════════════════════════════════════

class _SelectFormatDialog extends StatelessWidget {
  const _SelectFormatDialog();

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
      child: Dialog(
        backgroundColor: const Color(0xFFF0F0F0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.black, width: 3.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Select Format',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.brown.shade800,
                ),
              ),
              const SizedBox(height: 24),
              _formatButton(context, 'Teams', MatchFormat.teams),
              const SizedBox(height: 16),
              _formatButton(context, 'Singles', MatchFormat.singles),
            ],
          ),
        ),
      ),
    );
  }

  Widget _formatButton(BuildContext context, String label, MatchFormat format) {
    return AppClickEffect(
      onTap: () {
        Navigator.pop(context);
        showDialog(
          context: context,
          builder: (_) => _OversDialog(format: format),
        );
      },
      child: CustomPaint(
        painter: TrapezoidPainter(
          fillColor: const Color(0xFFDDDDDD),
          borderColor: Colors.black,
          slantAmount: 16.0,
          borderWidth: 2.5,
        ),
        child: SizedBox(
          width: 200,
          height: 50,
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF8B0000),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// OVERS DIALOG
// ═════════════════════════════════════════════════════════════════════════════

class _OversDialog extends StatefulWidget {
  final MatchFormat format;
  const _OversDialog({required this.format});

  @override
  State<_OversDialog> createState() => _OversDialogState();
}

class _OversDialogState extends State<_OversDialog> {
  final _oversController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _oversController.dispose();
    super.dispose();
  }

  void _confirm() {
    final text = _oversController.text.trim();
    final overs = int.tryParse(text);
    if (text.isEmpty || overs == null || overs <= 0) {
      setState(() => _error = 'Please enter a valid number of overs.');
      return;
    }
    Navigator.pop(context);
    showDialog(
      context: context,
      builder: (_) => _MaxBowlerOversDialog(
        format: widget.format,
        maxOvers: overs,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFF0F0F0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.black, width: 3.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Number of Overs',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.brown.shade700,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _oversController,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 3,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: '20',
                errorText: _error,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (_) => _confirm(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _confirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B0000),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text(
                  'Confirm',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// MAX BOWLER OVERS DIALOG
// ═════════════════════════════════════════════════════════════════════════════

class _MaxBowlerOversDialog extends StatefulWidget {
  final MatchFormat format;
  final int maxOvers;
  const _MaxBowlerOversDialog({
    required this.format,
    required this.maxOvers,
  });

  @override
  State<_MaxBowlerOversDialog> createState() => _MaxBowlerOversDialogState();
}

class _MaxBowlerOversDialogState extends State<_MaxBowlerOversDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() {
    final text = _controller.text.trim();
    final value = int.tryParse(text);
    final limit = (widget.maxOvers / 2).floor();

    if (text.isEmpty || value == null || value <= 0) {
      setState(() => _error = 'Please enter a valid number.');
      return;
    }
    if (value > limit) {
      setState(
            () => _error =
        'Cannot exceed $limit (half of ${widget.maxOvers} overs).',
      );
      return;
    }

    Navigator.pop(context);
    showDialog(
      context: context,
      builder: (_) => _PlayerLimitDialog(
        format: widget.format,
        maxOvers: widget.maxOvers,
        maxBowlerOvers: value,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final limit = (widget.maxOvers / 2).floor();

    return Dialog(
      backgroundColor: const Color(0xFFF0F0F0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.black, width: 3.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Max Overs Per Bowler',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.brown.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Maximum allowed: $limit  (½ of ${widget.maxOvers} overs)',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 3,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 32, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: '$limit',
                errorText: _error,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (_) => _confirm(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _confirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B0000),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text(
                  'Confirm',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// PLAYER LIMIT DIALOG
// ═════════════════════════════════════════════════════════════════════════════

class _PlayerLimitDialog extends StatefulWidget {
  final MatchFormat format;
  final int maxOvers;
  final int maxBowlerOvers;
  const _PlayerLimitDialog({
    required this.format,
    required this.maxOvers,
    required this.maxBowlerOvers,
  });

  @override
  State<_PlayerLimitDialog> createState() => _PlayerLimitDialogState();
}

class _PlayerLimitDialogState extends State<_PlayerLimitDialog> {
  final _limitController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  void _confirm() {
    final text = _limitController.text.trim();
    final limit = int.tryParse(text);
    if (text.isEmpty || limit == null || limit <= 0) {
      setState(() => _error = 'Please enter a valid player limit.');
      return;
    }
    Navigator.pop(context);
    showDialog(
      context: context,
      builder: (_) => _ChooseTeamDialog(
        format: widget.format,
        maxOvers: widget.maxOvers,
        maxBowlerOvers: widget.maxBowlerOvers,
        playerLimit: limit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFF0F0F0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.black, width: 3.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Players Per Team',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.brown.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Maximum number of players allowed per team',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _limitController,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 2,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: '11',
                errorText: _error,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (_) => _confirm(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _confirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B0000),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text(
                  'Confirm',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// CHOOSE TEAM DIALOG  (Team A → Team B)
// ═════════════════════════════════════════════════════════════════════════════

class _ChooseTeamDialog extends StatefulWidget {
  final MatchFormat format;
  final int maxOvers;
  final int maxBowlerOvers;
  final int playerLimit;
  const _ChooseTeamDialog({
    required this.format,
    required this.maxOvers,
    required this.maxBowlerOvers,
    required this.playerLimit,
  });

  @override
  State<_ChooseTeamDialog> createState() => _ChooseTeamDialogState();
}

class _ChooseTeamDialogState extends State<_ChooseTeamDialog> {
  final _appState = AppState();

  List<Team> _allTeams = [];
  List<Team> _filtered = [];

  Team? _teamA;
  bool _selectingTeamB = false;

  @override
  void initState() {
    super.initState();
    _loadTeams();
  }

  void _loadTeams() {
    final freshTeams = List<Team>.from(_appState.teams);
    setState(() {
      _allTeams = freshTeams;
      _filtered = _selectingTeamB ? _getEligibleTeamsForB() : freshTeams;
    });
  }

  void _onSearchChanged(String value) {
    final base = _selectingTeamB ? _getEligibleTeamsForB() : _allTeams;
    setState(() {
      _filtered = value.isEmpty
          ? base
          : base
          .where((t) =>
          t.name.toLowerCase().contains(value.toLowerCase()))
          .toList();
    });
  }

  List<Team> _getEligibleTeamsForB() {
    if (_teamA == null) return List<Team>.from(_allTeams);
    final teamAPlayerIds = _teamA!.players.map((p) => p.id).toSet();
    return _allTeams.where((t) {
      if (t.id == _teamA!.id) return false;
      return !t.players.any((p) => teamAPlayerIds.contains(p.id));
    }).toList();
  }

  List<String> get _teamAPlayerIds =>
      _teamA?.players.map((p) => p.id).toList() ?? [];

  // Check if team needs player trimming, show selection dialog if so,
  // otherwise return full player list directly
  Future<List<Player>?> _resolvePlayersForTeam(Team team) async {
    if (team.players.length <= widget.playerLimit) {
      // Team is within limit — use all players as-is
      return team.players;
    }
    // Team exceeds limit — show selection dialog
    final selected = await showDialog<List<Player>>(
      context: context,
      builder: (_) => _SelectMatchPlayersDialog(
        team: team,
        playerLimit: widget.playerLimit,
      ),
    );
    return selected; // null means user dismissed
  }

  @override
  Widget build(BuildContext context) {
    final title = _selectingTeamB ? 'Choose Team B' : 'Choose Team A';

    return Dialog(
      backgroundColor: const Color(0xFFF0F0F0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.black, width: 3.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SizedBox(
          width: 500,
          height: 600,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.brown.shade800,
                ),
              ),
              const SizedBox(height: 10),

              // ── Create Team button ──
              Align(
                alignment: Alignment.centerLeft,
                child: AppClickEffect(
                  onTap: () async {
                    await showDialog(
                      context: context,
                      builder: (_) => CreateTeamDialog(
                        onCreated: _loadTeams,
                        excludedPlayerIds:
                        _selectingTeamB ? _teamAPlayerIds : [],
                      ),
                    );
                  },
                  child: CustomPaint(
                    painter: TrapezoidPainter(
                      fillColor: const Color(0xFFDDDDDD),
                      borderColor: Colors.black,
                      slantAmount: 10.0,
                      borderWidth: 2.0,
                    ),
                    child: const SizedBox(
                      width: 130,
                      height: 38,
                      child: Center(
                        child: Text(
                          '+ Create Team',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF8B0000),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ── Search box ──
              TextField(
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: 'Search teams...',
                  suffixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Expanded(child: _buildTeamList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTeamList() {
    if (_filtered.isEmpty) {
      return const Center(
        child: Text('No teams found.', style: TextStyle(color: Colors.grey)),
      );
    }
    return ListView.builder(
      itemCount: _filtered.length,
      itemBuilder: (_, i) => _TeamCard(
        team: _filtered[i],
        onTap: () => _selectTeam(context, _filtered[i]),
      ),
    );
  }

  void _selectTeam(BuildContext context, Team team) async {
    // 1. Ensure team has a captain
    if (team.captainId == null || team.captainId!.isEmpty) {
      final newCaptain = await showDialog<Player>(
        context: context,
        barrierDismissible: false, // Force selection
        builder: (_) => SelectCaptainDialog(
          players: team.players,
          teamName: team.name,
        ),
      );
      
      if (newCaptain == null) return; // User cancelled select captain dialog

      // Update the team in AppState permanently
      team.captainId = newCaptain.id;
      await _appState.updateTeam(team);
    }

    // 2. Resolve players (may show trimming dialog if over limit)
    final players = await _resolvePlayersForTeam(team);
    if (players == null) return; // user dismissed the player selection dialog

    // Build a copy of the team with only the resolved players
    final resolvedTeam = Team(
      id: team.id,
      name: team.name,
      players: players,
      primaryColor: team.primaryColor,
      secondaryColor: team.secondaryColor,
      captainId: team.captainId,
    );

    if (!_selectingTeamB) {
      setState(() {
        _teamA = resolvedTeam;
        _selectingTeamB = true;
        _filtered = _getEligibleTeamsForB();
      });
    } else {
      Navigator.pop(context);
      showDialog(
        context: context,
        builder: (_) => _TossDialog(
          format: widget.format,
          maxOvers: widget.maxOvers,
          maxBowlerOvers: widget.maxBowlerOvers,
          teamA: _teamA!,
          teamB: resolvedTeam,
        ),
      );
    }
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SELECT MATCH PLAYERS DIALOG
// Shown when a team has more players than the match limit
// ═════════════════════════════════════════════════════════════════════════════

class _SelectMatchPlayersDialog extends StatefulWidget {
  final Team team;
  final int playerLimit;
  const _SelectMatchPlayersDialog({
    required this.team,
    required this.playerLimit,
  });

  @override
  State<_SelectMatchPlayersDialog> createState() =>
      _SelectMatchPlayersDialogState();
}

class _SelectMatchPlayersDialogState extends State<_SelectMatchPlayersDialog> {
  final Set<String> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    // Auto-select captain if exists
    if (widget.team.captainId != null) {
      _selectedIds.add(widget.team.captainId!);
    }
  }

  void _togglePlayer(String id) {
    // Cannot deselect captain
    if (id == widget.team.captainId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Captain must be part of the match squad.')),
      );
      return;
    }

    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        if (_selectedIds.length < widget.playerLimit) {
          _selectedIds.add(id);
        }
      }
    });
  }

  Future<void> _confirm() async {
    if (_selectedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least 1 player.')),
      );
      return;
    }

    // Warn if under the limit
    if (_selectedIds.length < widget.playerLimit) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: const Color(0xFFF0F0F0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.black, width: 2),
          ),
          title: const Text('Are you sure?'),
          content: Text(
            'You have selected ${_selectedIds.length} of ${widget.playerLimit} players. '
                'Do you want to proceed anyway?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Go Back'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B0000),
              ),
              child: const Text('Proceed',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
      if (proceed != true) return;
    }

    final selectedPlayers = widget.team.players
        .where((p) => _selectedIds.contains(p.id))
        .toList();
    if (mounted) Navigator.pop(context, selectedPlayers);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFF0F0F0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.black, width: 3.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SizedBox(
          width: 400,
          height: 560,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  widget.team.name,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown.shade700,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Center(
                child: Text(
                  'Select up to ${widget.playerLimit} players '
                      '(${_selectedIds.length}/${widget.playerLimit})',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: widget.team.players.length,
                  itemBuilder: (_, i) {
                    final player = widget.team.players[i];
                    final isSelected = _selectedIds.contains(player.id);
                    final isDisabled = !isSelected &&
                        _selectedIds.length >= widget.playerLimit;
                    return GestureDetector(
                      onTap: isDisabled
                          ? null
                          : () => _togglePlayer(player.id),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF8B0000)
                              : isDisabled
                              ? Colors.grey.shade200
                              : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                player.name,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: isSelected
                                      ? Colors.white
                                      : isDisabled
                                      ? Colors.grey
                                      : Colors.black,
                                ),
                              ),
                            ),
                            if (isSelected)
                              const Icon(Icons.check,
                                  color: Colors.white, size: 18),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _confirm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B0000),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text(
                    'Confirm',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// TOSS DIALOG
// ═════════════════════════════════════════════════════════════════════════════

class _TossDialog extends StatefulWidget {
  final MatchFormat format;
  final int maxOvers;
  final int maxBowlerOvers;
  final Team teamA;
  final Team teamB;
  const _TossDialog({
    required this.format,
    required this.maxOvers,
    required this.maxBowlerOvers,
    required this.teamA,
    required this.teamB,
  });

  @override
  State<_TossDialog> createState() => _TossDialogState();
}

class _TossDialogState extends State<_TossDialog> {
  final _appState = AppState();

  Team? _tossWinner;
  String? _choice;

  void _confirm() {
    if (_tossWinner == null || _choice == null) return;
    Navigator.pop(context);
    _startMatch();
  }

  void _startMatch() {
    final match = CricketMatch(
      id: _appState.generateId(),
      format: widget.format,
      teamA: widget.teamA,
      teamB: widget.teamB,
      maxOvers: widget.maxOvers,
      maxBowlerOvers: widget.maxBowlerOvers,
      tossWinnerId: _tossWinner!.id,
      tossChoice: _choice!,
    );
    _appState.setCurrentMatch(match);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LiveScoringScreen(match: match)),
    );
  }

  Widget _teamButton(Team team) {
    final selected = _tossWinner?.id == team.id;
    return GestureDetector(
      onTap: () => setState(() => _tossWinner = team),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF8B0000) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? const Color(0xFF8B0000) : Colors.black26,
            width: 1.5,
          ),
        ),
        child: Text(
          team.name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: selected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _choiceButton(String label) {
    final selected = _choice == label;
    return GestureDetector(
      onTap: () => setState(() => _choice = label),
      child: Container(
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF8B0000) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? const Color(0xFF8B0000) : Colors.black26,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: selected ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canConfirm = _tossWinner != null && _choice != null;

    return Dialog(
      backgroundColor: const Color(0xFFF0F0F0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.black, width: 3.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                'Toss',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.brown.shade700,
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Who won the toss?',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _teamButton(widget.teamA),
                const SizedBox(width: 12),
                _teamButton(widget.teamB),
              ],
            ),

            const SizedBox(height: 24),

            const Text(
              'Elected to?',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _choiceButton('Bat'),
                const SizedBox(width: 12),
                _choiceButton('Bowl'),
              ],
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: canConfirm ? _confirm : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B0000),
                  disabledBackgroundColor: Colors.grey.shade300,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text(
                  'Start Match',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TEAM CARD
// ─────────────────────────────────────────────────────────────────────────────

class _TeamCard extends StatelessWidget {
  final Team team;
  final VoidCallback onTap;

  const _TeamCard({required this.team, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppClickEffect(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    team.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('Players: ${team.players.length}'),
                      const SizedBox(width: 16),
                      Text('Captain: ${team.captain?.name ?? "N/A"}'),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.shield, color: Color(0xFF8B0000)),
          ],
        ),
      ),
    );
  }
}