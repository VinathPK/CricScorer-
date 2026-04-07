import 'package:flutter/material.dart';
import '../../models/match.dart';
import '../../models/player.dart';
import '../../models/team.dart';
import '../../windows/select_batsman_dialog.dart';
import '../../windows/select_bowler_dialog.dart';
import '../../windows/mode_of_wicket_dialog.dart';
import '../../windows/select_fielder_dialog.dart';
import '../../windows/select_out_batter_dialog.dart';
import '../../theme.dart';
import '../widgets/decorated_background.dart';
import 'scorecard_summary_screen.dart';

class LiveScoringScreen extends StatefulWidget {
  final CricketMatch match;
  const LiveScoringScreen({super.key, required this.match});

  @override
  State<LiveScoringScreen> createState() => _LiveScoringScreenState();
}

class _LiveScoringScreenState extends State<LiveScoringScreen> {
  late CricketMatch _match;
  late Innings _innings;

  BatterScore? _striker;
  BatterScore? _nonStriker;
  BowlerScore? _currentBowler;
  String? _lastBowlerId;
  ExtraType? _pendingExtraType;
  bool _isFreeHitActive = false;

  final List<String> _fallOfWickets = [];

  @override
  void initState() {
    super.initState();
    _match = widget.match;
    _initInnings();
  }

  // ─── Innings init ─────────────────────────────────────────────────────────

  void _initInnings() {
    if (_match.innings.isEmpty) {
      final batting = _getBattingTeam();
      final bowling = _getBowlingTeam();
      final innings = Innings(battingTeam: batting, bowlingTeam: bowling);
      _match.innings.add(innings);
    }
    _innings = _match.innings.last;

    if (_innings.batters.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _startInnings());
    } else {
      // In case of resume, setup state from existing batters/bowlers here
      // But for current flow, this is reached fresh for 1st and 2nd innings
    }
  }

  Team _getBattingTeam() {
    final isTeamA = _match.tossWinnerId == _match.teamA?.id;
    final tossWinner = isTeamA ? _match.teamA! : _match.teamB!;
    final tossLoser  = isTeamA ? _match.teamB! : _match.teamA!;
    return _match.tossChoice == 'Bat' ? tossWinner : tossLoser;
  }

  Team _getBowlingTeam() {
    final isTeamA = _match.tossWinnerId == _match.teamA?.id;
    final tossWinner = isTeamA ? _match.teamA! : _match.teamB!;
    final tossLoser  = isTeamA ? _match.teamB! : _match.teamA!;
    return _match.tossChoice == 'Bat' ? tossLoser : tossWinner;
  }

  // ─── Start innings: openers → first bowler ────────────────────────────────

  Future<void> _startInnings() async {
    // 1. Striker
    final striker = await SelectBatsmanDialog.show(
      context,
      title: 'Select Striker',
      availablePlayers: _innings.battingTeam.players,
    );
    if (striker == null || !mounted) return;

    // 2. Non-striker
    final nonStriker = await SelectBatsmanDialog.show(
      context,
      title: 'Select Non-Striker',
      availablePlayers: _innings.battingTeam.players,
      excludedPlayerIds: {striker.id},
    );
    if (nonStriker == null || !mounted) return;

    setState(() {
      _striker    = BatterScore(player: striker,    isOnStrike: true,  position: 1);
      _nonStriker = BatterScore(player: nonStriker, isOnStrike: false, position: 2);
      _innings.batters.addAll([_striker!, _nonStriker!]);
    });

    // 3. First bowler
    await _selectBowler();
  }

  // ─── Bowler selection ─────────────────────────────────────────────────────

  Future<void> _selectBowler() async {
    final currentOverNum = (_innings.legalBalls ~/ 6) + 1;
    final player = await SelectBowlerDialog.show(
      context,
      bowlingTeamPlayers: _innings.bowlingTeam.players,
      existingBowlers: _innings.bowlers,
      maxOvers: _match.maxOvers,
      maxBowlerOvers: _match.maxBowlerOvers,
      currentOver: currentOverNum,
      lastBowlerId: _lastBowlerId,
    );
    if (player == null || !mounted) return;

    setState(() {
      BowlerScore? existing;
      try {
        existing = _innings.bowlers.firstWhere((b) => b.player.id == player.id);
      } catch (_) {
        existing = null;
      }

      if (existing != null) {
        _currentBowler = existing;
      } else {
        final newBowler = BowlerScore(player: player);
        _innings.bowlers.add(newBowler);
        _currentBowler = newBowler;
      }
    });
  }

  // ─── Ball recording ───────────────────────────────────────────────────────

  bool _isLegal(BallEvent event) =>
      event.extraType != ExtraType.wide &&
          event.extraType != ExtraType.noBall;

  void _recordBall(BallEvent event, {BatterScore? originalStriker}) async {
    setState(() {
      _innings.ballEvents.add(event);

      final legal = _isLegal(event);

      // ── Batter stats ──
      final batterToCredit = originalStriker ?? _striker;
      if (batterToCredit != null) {
        if (event.extraType == null || event.extraType == ExtraType.noBall) {
          batterToCredit.runs += event.runs;
          if (event.runs == 4) batterToCredit.fours++;
          if (event.runs == 6) batterToCredit.sixes++;
        }
      }
      if (batterToCredit != null && (legal || event.extraType == ExtraType.noBall)) batterToCredit.balls++;

      // ── Extras ──
      if (event.extraType != null) {
        if (event.extraType == ExtraType.wide) {
          _innings.extras += 1 + event.runs;
        } else if (event.extraType == ExtraType.noBall) {
          _innings.extras += 1;
        } else if (event.extraType == ExtraType.byes || event.extraType == ExtraType.legByes) {
          _innings.extras += event.runs;
        }
      }

      // ── Bowler stats ──
      if (_currentBowler != null) {
        if (legal) _currentBowler!.ballsBowled++;
        
        if (event.extraType == ExtraType.wide) {
          _currentBowler!.runs += (1 + event.runs);
          _currentBowler!.extras += (1 + event.runs);
        } else if (event.extraType == ExtraType.noBall) {
          _currentBowler!.runs += (1 + event.runs);
          _currentBowler!.extras += 1;
        } else if (event.extraType == null) {
          _currentBowler!.runs += event.runs;
        }

        // Byes/leg byes: ball counted for bowler, runs NOT charged
        if (event.extraType == ExtraType.byes ||
            event.extraType == ExtraType.legByes) {
          _currentBowler!.ballsBowled++;
        }

        if (event.isWicket && 
            event.wicketMode != WicketMode.runOut && 
            event.wicketMode != WicketMode.retiredHurt) {
          _currentBowler!.wickets++;
        }
      }

      // ── Rotate strike on odd batter runs ──
      if (event.runs % 2 != 0) {
        _rotateStrike();
      }

      if (_isFreeHitActive) {
        if (event.extraType != ExtraType.wide && event.extraType != ExtraType.noBall) {
          _isFreeHitActive = false;
        }
      }
      if (event.extraType == ExtraType.noBall) {
        _isFreeHitActive = true;
      }
    });

    // ── Check Innings End ──
    _checkInningsEnd();

    // ── End of over ──
    if (_isLegal(event) &&
        _innings.legalBalls % 6 == 0 &&
        _innings.legalBalls > 0) {
      _lastBowlerId = _currentBowler?.player.id;
      setState(_rotateStrike); // batters swap ends
      
      // If the innings hasn't ended from max overs or target, prompt for new bowler
      if (!_isInningsFinished()) {
         await _selectBowler();
      }
    }
  }

  bool _isInningsFinished() {
    if (_innings.wickets >= _innings.battingTeam.players.length - 1) return true;
    if (_innings.legalBalls >= widget.match.maxOvers * 6) return true;
    if (_innings.targetRuns != null && _innings.totalRuns >= _innings.targetRuns!) return true;
    return false;
  }

  void _checkInningsEnd() {
    if (_isInningsFinished()) {
      _endInnings();
    }
  }

  void _endInnings() {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ScorecardSummaryScreen(match: widget.match),
      ),
    );
  }

  void _rotateStrike() {
    final temp  = _striker;
    _striker    = _nonStriker;
    _nonStriker = temp;
    _striker?.isOnStrike    = true;
    _nonStriker?.isOnStrike = false;
  }

  void _onRun(int runs) {
    if (_pendingExtraType != null) {
      _recordBall(BallEvent(
        extraType: _pendingExtraType,
        runs: runs,
        extraRuns: runs,
        batsmanId: _striker?.player.id,
        bowlerId: _currentBowler?.player.id,
      ));
      setState(() {
        _pendingExtraType = null;
      });
    } else {
      _recordBall(BallEvent(
        runs: runs,
        batsmanId: _striker?.player.id,
        bowlerId:  _currentBowler?.player.id,
      ));
    }
  }

  void _onExtra(ExtraType type) {
    if (type == ExtraType.noBall) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: const Color(0xFFF0F0F0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.black, width: 2),
          ),
          title: const Text('Free Hit!', style: TextStyle(color: Color(0xFF8B0000), fontWeight: FontWeight.bold)),
          content: const Text('Next ball is a Free Hit!', style: TextStyle(fontSize: 16)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
            ),
          ],
        ),
      );
    }
    
    // Toggle the selected extra type and wait for run selection
    setState(() {
      if (_pendingExtraType == type) {
        _pendingExtraType = null;
      } else {
        _pendingExtraType = type;
      }
    });
  }

  // ─── Display helpers ──────────────────────────────────────────────────────

  String get _oversDisplay {
    final full = _innings.legalBalls ~/ 6;
    final rem  = _innings.legalBalls % 6;
    return '$full.$rem/${_match.maxOvers}';
  }

  String get _rpoDisplay =>
      '(${_innings.runRate.toStringAsFixed(1)} RPO)';

  String get _inningsLabel =>
      _match.currentInningsNumber == 1 ? '1st Innings' : '2nd Innings';

  String get _tossDisplay {
    final name = _match.tossWinnerId == _match.teamA?.id
        ? _match.teamA?.name
        : _match.teamB?.name;
    return 'Toss - $name';
  }

  Color _primaryColor(Team t) {
    try {
      return Color(int.parse(t.primaryColor.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF1B5E20);
    }
  }

  Color _secondaryColor(Team t) {
    try {
      return Color(int.parse(t.secondaryColor.replaceFirst('#', '0xFF')));
    } catch (_) {
      return Colors.white;
    }
  }

  // ─── Timeline chip ────────────────────────────────────────────────────────

  Widget _ballChip(BallEvent e) {
    late Color bg;
    late Color fg;

    if (e.isWicket) {
      bg = Colors.red; fg = Colors.white;
    } else if (e.extraType != null) {
      bg = const Color(0xFFDDDDDD); fg = Colors.black;
    } else if (e.runs == 6) {
      bg = Colors.green; fg = Colors.white;
    } else if (e.runs == 4 || e.runs == 5) {
      bg = Colors.yellow; fg = Colors.black;
    } else {
      bg = Colors.black; fg = Colors.white;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.white24, width: 0.5),
      ),
      child: Center(
        child: Text(
          e.displayText,
          style: TextStyle(
            color: fg,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Live Scoring', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: () {
              // Manual End Innings confirmation
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('End Innings?'),
                  content: const Text('Are you sure you want to end this innings?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context); // close dialog
                        _endInnings();
                      }, 
                      child: const Text('End', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
            child: const Text('End Innings', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
          ),
        ],
      ),
      body: DecoratedBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                _buildTimeline(),
                _buildBattingSection(_innings.battingTeam),
                _buildFoW(),
                _buildBowlingSection(_innings.bowlingTeam),
                const SizedBox(height: 16),
                _buildWicketButton(),
                const SizedBox(height: 16),
                _buildRunsSection(),
                const SizedBox(height: 16),
                _buildExtrasSection(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Header ───────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_innings.totalRuns} / ${_innings.wickets}',
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: Colors.black,
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$_oversDisplay  $_rpoDisplay',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Extras - ${_innings.extras}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF8B0000),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _inningsLabel,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF8B0000),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _tossDisplay,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1B5E20),
                ),
              ),
              if (_innings.targetRuns != null) ...[
                 const SizedBox(height: 8),
                 Text(
                   'Target: ${_innings.targetRuns}',
                   style: const TextStyle(
                     fontSize: 14,
                     fontWeight: FontWeight.bold,
                     color: Colors.deepPurple,
                   ),
                 ),
                 Text(
                   'Need ${_innings.targetRuns! - _innings.totalRuns} in ${(widget.match.maxOvers * 6) - _innings.legalBalls} balls',
                   style: const TextStyle(
                     fontSize: 12,
                     fontWeight: FontWeight.bold,
                     color: Colors.black54,
                   ),
                 ),
              ]
            ],
          ),
        ],
      ),
    );
  }

  // ─── Timeline ─────────────────────────────────────────────────────────────

  Widget _buildTimeline() {
    List<Widget> timelineWidgets = [];
    int legalCount = 0;
    
    for (var event in _innings.ballEvents) {
      timelineWidgets.add(_ballChip(event));
      if (_isLegal(event)) {
        legalCount++;
        if (legalCount % 6 == 0) {
          timelineWidgets.add(
            Container(
              height: 28,
              width: 16,
              alignment: Alignment.center,
              child: const Text(
                '-',
                style: TextStyle(
                  color: Colors.white54,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          );
        }
      }
    }

    return Container(
      width: double.infinity,
      color: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          const Text(
            'Timeline',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Row(
                children: timelineWidgets,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Batting section ──────────────────────────────────────────────────────

  Widget _buildBattingSection(Team team) {
    final primary   = _primaryColor(team);
    final secondary = _secondaryColor(team);

    return Column(
      children: [
        Container(
          width: double.infinity,
          color: primary,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Center(
            child: Text(
              team.name,
              style: TextStyle(
                color: secondary,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        ),
        Container(
          color: const Color(0xFFEEEEEE),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              _headerCell('Pos',   width: 36),
              _headerCell('Batters', flex: 1),
              _headerCell('Runs',  width: 50),
              _headerCell('Balls', width: 46),
              _headerCell('4s',    width: 32),
              _headerCell('6s',    width: 32),
              _headerCell('SR',    width: 50),
            ],
          ),
        ),
        if (_striker    != null) _batterRow(_striker!, team.captainId),
        if (_nonStriker != null) _batterRow(_nonStriker!, team.captainId),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _batterRow(BatterScore b, String? captainId) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Text('${b.position}',
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Row(
              children: [
                Text("${b.player.name}${b.player.id == captainId ? ' (c)' : ''}",
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                if (b.isOnStrike) ...[
                  const SizedBox(width: 6),
                  Transform.rotate(
                    angle: -0.5,
                    child: const Icon(Icons.sports_cricket,
                        size: 16, color: Color(0xFF8B0000)),
                  ),
                ],
              ],
            ),
          ),
          _dataCell('${b.runs}',                          width: 50, bold: true),
          _dataCell('${b.balls}',                         width: 46),
          _dataCell('${b.fours}',                         width: 32),
          _dataCell('${b.sixes}',                         width: 32),
          _dataCell(b.strikeRate.toStringAsFixed(0),      width: 50),
        ],
      ),
    );
  }

  // ─── Fall of Wickets ──────────────────────────────────────────────────────

  Widget _buildFoW() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'FoW -',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: Colors.black87,
            ),
          ),
          if (_fallOfWickets.isNotEmpty) ...[
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: _fallOfWickets
                  .asMap()
                  .entries
                  .map((e) => Text(
                '${e.key + 1}-${e.value}',
                style: const TextStyle(
                    fontSize: 12, color: Colors.black54),
              ))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  // ─── Bowling section ──────────────────────────────────────────────────────

  Widget _buildBowlingSection(Team team) {
    final primary   = _primaryColor(team);
    final secondary = _secondaryColor(team);

    return Column(
      children: [
        Container(
          width: double.infinity,
          color: primary,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Center(
            child: Text(
              team.name,
              style: TextStyle(
                color: secondary,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        ),
        Container(
          color: const Color(0xFFEEEEEE),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              _headerCell('Bowler', flex: 1),
              _headerCell('O',  width: 44),
              _headerCell('R',  width: 36),
              _headerCell('W',  width: 30),
              _headerCell('E',  width: 46),
              _headerCell('Ex', width: 36),
            ],
          ),
        ),
        if (_innings.bowlers.isEmpty)
          Container(
            color: Colors.white,
            padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: const Text('No bowlers yet',
                style: TextStyle(color: Colors.grey, fontSize: 13)),
          )
        else
          ..._innings.bowlers.map((bw) => _bowlerRow(bw, team.captainId)),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _bowlerRow(BowlerScore b, String? captainId) {
    final isCurrent = _currentBowler?.player.id == b.player.id;
    return Container(
      color: isCurrent ? const Color(0xFFF1F8E9) : Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              "${b.player.name}${b.player.id == captainId ? ' (c)' : ''}",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isCurrent ? Colors.green.shade800 : Colors.black87,
              ),
            ),
          ),
          _dataCell(b.overs,                         width: 44),
          _dataCell('${b.runs}',                     width: 36),
          _dataCell('${b.wickets}',                  width: 30),
          _dataCell(b.economy.toStringAsFixed(2),    width: 46),
          _dataCell('${b.extras}',                   width: 36),
        ],
      ),
    );
  }

  // ─── Wicket button ────────────────────────────────────────────────────────

  Widget _buildWicketButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: () async {
          final bool isFreeHitOrNoBall = _pendingExtraType == ExtraType.noBall || _isFreeHitActive;
          final mode = await ModeOfWicketDialog.show(context, isFreeHitOrNoBall: isFreeHitOrNoBall);
          if (mode == null) return;

          WicketMode wMode;
          switch (mode) {
             case 'Caught': wMode = WicketMode.caught; break;
             case 'Bowled': wMode = WicketMode.bowled; break;
             case 'Stumped': wMode = WicketMode.stumped; break;
             case 'Run Out': wMode = WicketMode.runOut; break;
             case 'Hit Wicket': wMode = WicketMode.hitWicket; break;
             case 'Retd. Hurt': wMode = WicketMode.retiredHurt; break;
             case 'LBW': wMode = WicketMode.lbw; break;
             default: return;
          }

          if (!mounted || _striker == null || _nonStriker == null) return;

          BatterScore outBatter = _striker!;
          Player? fielder;

          int runOutRuns = 0;
          if (wMode == WicketMode.runOut) {
             final runsController = TextEditingController();
             final runsInput = await showDialog<int?>(
               context: context,
               builder: (_) => AlertDialog(
                 backgroundColor: const Color(0xFFF0F0F0),
                 shape: RoundedRectangleBorder(
                   borderRadius: BorderRadius.circular(16),
                   side: const BorderSide(color: Colors.black, width: 2),
                 ),
                 title: const Text('Runs Scored?'),
                 content: TextField(
                   controller: runsController,
                   keyboardType: TextInputType.number,
                   decoration: const InputDecoration(
                     hintText: 'Enter completed runs',
                     filled: true,
                     fillColor: Colors.white,
                     border: OutlineInputBorder(),
                   ),
                 ),
                 actions: [
                   TextButton(onPressed: () => Navigator.pop(context, null), child: const Text('Cancel')),
                   TextButton(
                     onPressed: () => Navigator.pop(context, int.tryParse(runsController.text) ?? 0), 
                     child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                   ),
                 ],
               ),
             );
             if (runsInput == null) return;
             runOutRuns = runsInput;

             final selected = await SelectOutBatterDialog.show(
                context, striker: _striker!, nonStriker: _nonStriker!
             );
             if (selected == null) return;
             outBatter = selected;
             
             fielder = await SelectFielderDialog.show(
                context, fieldingTeamPlayers: _innings.bowlingTeam.players, title: 'Run out by'
             );
             if (fielder == null) return;
          } else if (wMode == WicketMode.caught || wMode == WicketMode.stumped) {
             final title = wMode == WicketMode.caught ? 'Caught by' : 'Stumped by';
             fielder = await SelectFielderDialog.show(
                context, fieldingTeamPlayers: _innings.bowlingTeam.players, title: title
             );
             if (fielder == null) return;
          }

          final existingIds = _innings.batters.map((b) => b.player.id).toSet();
          
          int finalBalls = outBatter.balls;
          if (wMode != WicketMode.runOut && outBatter == _striker) {
             finalBalls++;
          }
          final double sr = finalBalls == 0 ? 0 : (outBatter.runs / finalBalls) * 100;

          await showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => AlertDialog(
              backgroundColor: const Color(0xFFF9F9F9),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Colors.black, width: 2),
              ),
              title: const Text('Batter Dismissed', style: TextStyle(color: Color(0xFF8B0000), fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(outBatter.player.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                  const SizedBox(height: 12),
                  Text('Runs: ${outBatter.runs}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  Text('Balls: $finalBalls', style: const TextStyle(fontSize: 16)),
                  Text('4s / 6s: ${outBatter.fours} / ${outBatter.sixes}', style: const TextStyle(fontSize: 16)),
                  Text('Strike Rate: ${sr.toStringAsFixed(1)}', style: const TextStyle(fontSize: 16)),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Select Next Batter', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                ),
              ],
            ),
          );

          Player? newPlayer;
          if (existingIds.length < _innings.battingTeam.players.length) {
             newPlayer = await SelectBatsmanDialog.show(
                context,
                title: 'Select New Batsman',
                availablePlayers: _innings.battingTeam.players,
                excludedPlayerIds: existingIds,
             );
             if (newPlayer == null) return;
          }

          final BatterScore? originalStrikerToCredit = _striker;

          setState(() {
             outBatter.isOut = true;
             outBatter.wicketMode = wMode;
             if (wMode != WicketMode.retiredHurt) {
               outBatter.bowlerId = _currentBowler?.player.id;
             }
             outBatter.fielderId = fielder?.id;

             BatterScore? newBatter;
             if (newPlayer != null) {
                newBatter = BatterScore(
                   player: newPlayer,
                   isOnStrike: outBatter.isOnStrike, 
                   position: _innings.batters.length + 1,
                );
                _innings.batters.add(newBatter);
             }
             
             if (outBatter.isOnStrike) {
                _striker = newBatter;
             } else {
                _nonStriker = newBatter;
             }
             
             _fallOfWickets.add('${_innings.totalRuns}');
          });

          _recordBall(BallEvent(
             isWicket: true,
             wicketMode: wMode,
             runs: runOutRuns,
             batsmanId: outBatter.player.id,
             bowlerId: wMode == WicketMode.retiredHurt ? null : _currentBowler?.player.id,
             fielderId: fielder?.id,
          ), originalStriker: originalStrikerToCredit);
        },
        child: Container(
          width: double.infinity,
          height: 60,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.black54, width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Wicket',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade800,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(width: 10),
              Row(
                children: List.generate(
                  3,
                      (_) => Container(
                    width: 4,
                    height: 28,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: Colors.brown.shade600,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.red.shade700,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Runs section ─────────────────────────────────────────────────────────

  Widget _buildRunsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Runs',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 10),
          Row(
            children: [0, 1, 2, 3]
                .map((r) => Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _runButton(r),
              ),
            ))
                .toList(),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              ...[4, 5, 6].map((r) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _runButton(r),
                ),
              )),
              const Expanded(child: SizedBox()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _runButton(int runs) {
    bool isDisabled = runs == 0 && (_pendingExtraType == ExtraType.byes || _pendingExtraType == ExtraType.legByes);

    return GestureDetector(
      onTap: isDisabled ? null : () => _onRun(runs),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: isDisabled ? Colors.grey.shade300 : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDisabled ? Colors.grey.shade400 : const Color(0xFF2E7D32), 
            width: 1.5
          ),
        ),
        child: Center(
          child: Text(
            '$runs',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDisabled ? Colors.grey.shade500 : const Color(0xFF2E7D32),
            ),
          ),
        ),
      ),
    );
  }

  // ─── Extras section ───────────────────────────────────────────────────────

  Widget _buildExtrasSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Extras',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 10),
          Row(
            children: [
              _extraButton('Wide',     ExtraType.wide),
              const SizedBox(width: 8),
              _extraButton('No Ball',  ExtraType.noBall),
              const SizedBox(width: 8),
              _extraButton('Byes',     ExtraType.byes),
              const SizedBox(width: 8),
              _extraButton('Leg Byes', ExtraType.legByes),
            ],
          ),
        ],
      ),
    );
  }

  Widget _extraButton(String label, ExtraType type) {
    final isSelected = _pendingExtraType == type;
    
    return Expanded(
      child: GestureDetector(
        onTap: () => _onExtra(type),
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF5D4037) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF5D4037), width: 1.5),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : const Color(0xFF5D4037),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── Table cell helpers ───────────────────────────────────────────────────

  Widget _headerCell(String text,
      {double? width, int? flex, bool bold = true}) {
    final cell = Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        color: Colors.black54,
      ),
    );
    if (flex != null) return Expanded(child: cell);
    return SizedBox(width: width, child: cell);
  }

  Widget _dataCell(String text,
      {required double width, bool bold = false}) {
    return SizedBox(
      width: width,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: bold ? FontWeight.bold : FontWeight.w500,
          color: Colors.black87,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}