import 'package:flutter/material.dart';
import '../../models/match.dart';
import '../../models/team.dart';
import '../../firebase_service.dart';
import 'live_scoring_screen.dart';
import '../home_screen.dart';
import '../../app_state.dart';
import '../widgets/decorated_background.dart';

class ScorecardSummaryScreen extends StatefulWidget {
  final CricketMatch match;
  
  const ScorecardSummaryScreen({super.key, required this.match});

  @override
  State<ScorecardSummaryScreen> createState() => _ScorecardSummaryScreenState();
}

class _ScorecardSummaryScreenState extends State<ScorecardSummaryScreen> {
  late int _selectedIndex; // 0 for 1st Innings, 1 for 2nd Innings
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Default to the first innings batting team
    _selectedIndex = 0;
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

  Innings get _visibleInnings => widget.match.innings[_selectedIndex];
  
  // Actually, wait, if the match has 2 innings, the match is over.
  // We'll determine this by checking the number of innings.
  bool get _isMatchComplete => widget.match.innings.length >= 2;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
            ),
          ),
        ),
        title: const Text('Scorecard', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: DecoratedBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(_visibleInnings),
              if (widget.match.innings.isNotEmpty && _visibleInnings.ballEvents.isNotEmpty) _buildTimelineRow(_visibleInnings),
              _buildTeamToggles(),
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias, // So that the headers don't bleed out of rounded corners
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildBattingTable(_visibleInnings),
                        _buildFoW(_visibleInnings),
                        _buildBowlingTable(_visibleInnings),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildActionButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Innings innings) {
    final rpo = innings.runRate.toStringAsFixed(1);
    final isFirstInnings = widget.match.innings.indexOf(innings) == 0;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${innings.totalRuns} / ${innings.wickets}',
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2B0A5A),
                  height: 1.0,
                ),
              ),
              Text(
                isFirstInnings ? '1st Innings' : '2nd Innings',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6B1020),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${innings.oversDisplay}/${widget.match.maxOvers} - Overs ($rpo RPO)',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              Text(
                'Toss - ${widget.match.tossWinnerId == widget.match.teamA?.id ? widget.match.teamA?.name : widget.match.teamB?.name}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Extras - ${innings.extras}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6B1020),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineRow(Innings innings) {
    List<Widget> timelineWidgets = [];
    int legalCount = 0;
    
    // We reverse the list for display later, so we process it chronologically
    for (var event in innings.ballEvents) {
      timelineWidgets.add(_ballChip(event));
      if (_isLegal(event)) {
        legalCount++;
        if (legalCount % 6 == 0) {
          timelineWidgets.add(
            Container(
              height: 28,
              width: 14,
              alignment: Alignment.center,
              child: const Text('|', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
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
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true, // typical timeline follows Right-to-Left orientation
              child: Row(
                // We actually want the newest ball on the right if reversed, 
                // Wait. if reverse is true, children[0] is on the far right.
                // So if we just pass timelineWidgets, the first ball is on the right! That's backwards.
                // Reversing the list itself so index 0 = last ball, appearing on the far right.
                children: timelineWidgets.reversed.toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isLegal(BallEvent event) =>
      event.extraType != ExtraType.wide &&
      event.extraType != ExtraType.noBall;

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
      margin: const EdgeInsets.symmetric(horizontal: 2),
      constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.white24, width: 0.5),
      ),
      child: Center(
        child: Text(
          e.displayText,
          style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildTeamToggles() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          _buildToggleButton(
            team: widget.match.innings[0].battingTeam,
            isSelected: _selectedIndex == 0,
            onTap: () => setState(() => _selectedIndex = 0),
          ),
          if (widget.match.innings.length > 1) ...[
            const SizedBox(width: 8),
            _buildToggleButton(
              team: widget.match.innings[1].battingTeam,
              isSelected: _selectedIndex == 1,
              onTap: () => setState(() => _selectedIndex = 1),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildToggleButton({required Team team, required bool isSelected, required VoidCallback onTap}) {
    final primary = _primaryColor(team);
    final secondary = _secondaryColor(team);
    
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? primary : Colors.white.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? primary : primary.withOpacity(0.3),
            width: 2,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: primary.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ] : [],
        ),
        child: Text(
          team.name,
          style: TextStyle(
            color: isSelected ? secondary : Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildBattingTable(Innings innings) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: _primaryColor(innings.battingTeam),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          child: Text(
            innings.battingTeam.name.toUpperCase(),
            style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 16,
                letterSpacing: 1.2,
                color: _secondaryColor(innings.battingTeam)),
          ),
        ),
        Container(
          color: const Color(0xFFE5E5E5),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              _headerCell('Pos', width: 30),
              Expanded(child: _headerCell('Batters', align: TextAlign.left)),
              _headerCell('Runs', width: 40),
              _headerCell('Balls', width: 40),
              _headerCell('4s', width: 30),
              _headerCell('6s', width: 30),
              _headerCell('SR', width: 45),
            ],
          ),
        ),
        const Divider(height: 1, color: Colors.black12),
        ...innings.batters.map((b) => _buildBattingRow(b, innings, innings.battingTeam.captainId)),
      ],
    );
  }

  Widget _buildBattingRow(BatterScore b, Innings innings, String? captainId) {
    final sr = b.strikeRate.toStringAsFixed(0);
    final howOut = _getHowOutStr(b, innings);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: Colors.transparent,
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '${b.position}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "${b.player.name}${b.player.id == captainId ? ' (c)' : ''}",
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.black87),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  howOut,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              '${b.runs}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              '${b.balls}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(
            width: 30,
            child: Text(
              '${b.fours}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(
            width: 30,
            child: Text(
              '${b.sixes}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(
            width: 45,
            child: Text(
              sr,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  String _getHowOutStr(BatterScore b, Innings innings) {
    if (!b.isOut) return 'not out';

    String bowlerName = '';
    if (b.bowlerId != null) {
      // Find the bowler in the bowling team
      final bowler = innings.bowlingTeam.players.where((p) => p.id == b.bowlerId).firstOrNull;
      bowlerName = bowler?.name ?? '';
    }

    String fielderName = '';
    if (b.fielderId != null) {
      // Find fielder (typically in the bowling team)
      final fielder = innings.bowlingTeam.players.where((p) => p.id == b.fielderId).firstOrNull;
      fielderName = fielder?.name ?? '';
    }

    switch (b.wicketMode) {
      case WicketMode.caught:
        return 'c $fielderName b $bowlerName';
      case WicketMode.bowled:
        return 'b $bowlerName';
      case WicketMode.lbw:
        return 'lbw b $bowlerName';
      case WicketMode.stumped:
        return 'st $fielderName b $bowlerName';
      case WicketMode.runOut:
        return fielderName.isNotEmpty ? 'run out ($fielderName)' : 'run out';
      case WicketMode.hitWicket:
        return 'hit wicket b $bowlerName';
      case WicketMode.retiredHurt:
        return 'retired hurt';
      default:
        return 'out';
    }
  }

  Widget _buildFoW(Innings innings) {
    if (innings.wickets == 0 || innings.ballEvents.isEmpty) return const SizedBox.shrink();

    int currentScore = 0;
    int currentWickets = 0;
    int legalBalls = 0;
    List<String> fowList = [];

    for (var event in innings.ballEvents) {
      if (event.extraType != ExtraType.wide && event.extraType != ExtraType.noBall) {
        legalBalls++;
      }
      currentScore += event.runs + event.extraRuns;

      if (event.isWicket) {
        currentWickets++;
        int overs = legalBalls ~/ 6;
        int balls = legalBalls % 6;
        String batterName = '';
        if (event.batsmanId != null) {
          for (var b in innings.batters) {
            if (b.player.id == event.batsmanId) {
              batterName = b.player.name;
              break;
            }
          }
        }
        fowList.add('$currentScore-$currentWickets ($batterName, $overs.$balls)');
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Fall of Wickets',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black),
          ),
          const SizedBox(height: 4),
          Text(
            fowList.join('  •  '),
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildBowlingTable(Innings innings) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: _primaryColor(innings.bowlingTeam),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          child: Text(
            innings.bowlingTeam.name.toUpperCase(),
            style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 16,
                letterSpacing: 1.2,
                color: _secondaryColor(innings.bowlingTeam)),
          ),
        ),
        Container(
          color: const Color(0xFFE5E5E5),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              Expanded(child: _headerCell('Bowler', align: TextAlign.left)),
              _headerCell('O', width: 35),
              _headerCell('R', width: 35),
              _headerCell('W', width: 35),
              _headerCell('E', width: 45),
              _headerCell('Ex', width: 35),
            ],
          ),
        ),
        const Divider(height: 1, color: Colors.black12),
        ...innings.bowlers.map((b) => _buildBowlingRow(b, innings.bowlingTeam.captainId)),
      ],
    );
  }

  Widget _buildBowlingRow(BowlerScore b, String? captainId) {
    final econ = b.economy.toStringAsFixed(2);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: Colors.transparent,
      child: Row(
        children: [
          Expanded(
            child: Text(
              "${b.player.name}${b.player.id == captainId ? ' (c)' : ''}",
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.black87),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(
            width: 35,
            child: Text(
              b.overs,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(
            width: 35,
            child: Text(
              '${b.runs}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(
            width: 35,
            child: Text(
              '${b.wickets}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(
            width: 45,
            child: Text(
              econ,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(
            width: 35,
            child: Text(
              '${b.extras}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerCell(String title, {double? width, TextAlign align = TextAlign.center}) {
    return SizedBox(
      width: width,
      child: Text(
        title,
        textAlign: align,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildActionButton() {
    if (widget.match.isComplete) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16.0),
      color: const Color(0xFFEEEEEE),
      child: GestureDetector(
        onTap: () async {
          if (_isSaving) return;
          if (_isMatchComplete) {
            // End Game!
            // First mark innings complete
            widget.match.isComplete = true;
            widget.match.innings.last.isComplete = true;

            // Determine winner
            final i1 = widget.match.innings[0];
            final i2 = widget.match.innings[1];
            if (i2.totalRuns > i1.totalRuns) {
              widget.match.winnerId = i2.battingTeam.id;
              widget.match.result = '${i2.battingTeam.name} won by ${i2.battingTeam.players.length - i2.wickets} wickets';
            } else if (i1.totalRuns > i2.totalRuns) {
              widget.match.winnerId = i1.battingTeam.id;
              widget.match.result = '${i1.battingTeam.name} won by ${i1.totalRuns - i2.totalRuns} runs';
            } else {
              widget.match.result = 'Match Tied';
            }

            // Save to DB
            setState(() => _isSaving = true);
            try {
              final appState = AppState();
              await appState.saveCompletedMatch(widget.match);

              // Navigate Home
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
                (route) => false,
              );
            } catch (e) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Failed to save to Firebase: $e'),
                  backgroundColor: Colors.red,
                  duration: const Duration(seconds: 5),
                ),
              );
              // Option to still go home or retry? We can just leave them here
              // so they see the error and know it didn't save.
              setState(() => _isSaving = false);
            }
          } else {
            // Proceed to 2nd Innings
            widget.match.innings[0].isComplete = true;

            // Initialize 2nd Innings
            final t1 = widget.match.innings[0].battingTeam;
            final t2 = widget.match.innings[0].bowlingTeam;

            final i2 = Innings(
              battingTeam: t2,
              bowlingTeam: t1,
              targetRuns: widget.match.innings[0].totalRuns + 1,
            );
            widget.match.innings.add(i2);

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => LiveScoringScreen(match: widget.match)),
            );
          }
        },
        child: Container(
          width: double.infinity,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Center(
            child: _isSaving 
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : Text(
                  _isMatchComplete ? 'End Game' : 'Proceed to 2nd Innings',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
          ),
        ),
      ),
    );
  }
}
