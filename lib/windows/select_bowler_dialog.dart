import 'package:flutter/material.dart';
import '../models/player.dart';
import '../models/match.dart';
import 'dart:ui';

/// A reusable dialog for selecting a bowler before each over.
///
/// Shows each player's overs left, wickets taken, and economy rate.
/// The [maxOvers] param is used to calculate overs left per bowler
/// (standard cricket: a bowler can bowl at most maxOvers/5 overs,
///  adjust the rule inside [_oversLeft] as needed).
///
/// Usage:
/// ```dart
/// final bowler = await SelectBowlerDialog.show(
///   context,
///   bowlingTeamPlayers: bowlingTeam.players,
///   existingBowlers: innings.bowlers,
///   maxOvers: match.maxOvers,
///   lastBowlerId: lastBowlerId, // prevent same bowler bowling consecutive overs
/// );
/// if (bowler == null) return;
/// ```
class SelectBowlerDialog extends StatefulWidget {
  final List<Player> bowlingTeamPlayers;
  final List<BowlerScore> existingBowlers;
  final int maxOvers;
  final int maxBowlerOvers;
  final int currentOver;

  /// The player ID of the bowler who bowled the previous over.
  /// That bowler cannot be selected again consecutively.
  final String? lastBowlerId;

  const SelectBowlerDialog({
    super.key,
    required this.bowlingTeamPlayers,
    required this.existingBowlers,
    required this.maxOvers,
    required this.maxBowlerOvers,
    required this.currentOver,
    this.lastBowlerId,
  });

  static Future<Player?> show(
      BuildContext context, {
        required List<Player> bowlingTeamPlayers,
        required List<BowlerScore> existingBowlers,
        required int maxOvers,
        required int maxBowlerOvers,
        required int currentOver,
        String? lastBowlerId,
      }) {
    return showDialog<Player>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SelectBowlerDialog(
        bowlingTeamPlayers: bowlingTeamPlayers,
        existingBowlers: existingBowlers,
        maxOvers: maxOvers,
        maxBowlerOvers: maxBowlerOvers,
        currentOver: currentOver,
        lastBowlerId: lastBowlerId,
      ),
    );
  }

  @override
  State<SelectBowlerDialog> createState() => _SelectBowlerDialogState();
}

class _SelectBowlerDialogState extends State<SelectBowlerDialog> {
  Player? _selected;

  // Max overs any single bowler can bowl
  int get _maxBowlerOvers => widget.maxBowlerOvers;

  BowlerScore? _existingScore(Player p) {
    try {
      return widget.existingBowlers.firstWhere((b) => b.player.id == p.id);
    } catch (_) {
      return null;
    }
  }

  int _oversBowled(Player p) {
    final score = _existingScore(p);
    if (score == null) return 0;
    return score.ballsBowled ~/ 6;
  }

  int _oversLeft(Player p) {
    return (_maxBowlerOvers - _oversBowled(p)).clamp(0, _maxBowlerOvers);
  }

  int _wickets(Player p) => _existingScore(p)?.wickets ?? 0;

  double _economy(Player p) => _existingScore(p)?.economy ?? 0.0;

  bool _isDisabled(Player p) {
    // Cannot bowl if no overs left
    if (_oversLeft(p) <= 0) return true;
    // Cannot bowl consecutive overs
    if (widget.lastBowlerId != null && p.id == widget.lastBowlerId) return true;
    return false;
  }

  void _confirm() {
    if (_selected == null) return;
    Navigator.pop(context, _selected);
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
      child: Dialog(
        backgroundColor: const Color(0xFFEEEBE4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: SizedBox(
            width: 340,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Title ──
                Center(
                  child: Text(
                    'Select Bowler (Over ${widget.currentOver})',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade800,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ── Table header ──
                _buildTableHeader(),

                const SizedBox(height: 8),

                // ── Player list ──
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: widget.bowlingTeamPlayers.length,
                    itemBuilder: (_, i) =>
                        _buildPlayerRow(widget.bowlingTeamPlayers[i]),
                  ),
                ),

                const SizedBox(height: 20),

                // ── Select button ──
                GestureDetector(
                  onTap: _selected != null ? _confirm : null,
                  child: Container(
                    width: double.infinity,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _selected != null
                          ? const Color(0xFFFFF0F0)
                          : const Color(0xFFF5F0EC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _selected != null
                            ? Colors.brown.shade400
                            : Colors.brown.shade200,
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'Select',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _selected != null
                              ? Colors.brown.shade700
                              : Colors.brown.shade300,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // ── Legend ──
                Text(
                  'OL - Overs Left       W - Wickets\nE   - Economy',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTableHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          // Bowler name col
          const Expanded(
            child: Text(
              'Bowler',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
          ),
          _colHeader('OL'),
          _colHeader('W'),
          _colHeader('E'),
        ],
      ),
    );
  }

  Widget _colHeader(String text) {
    return SizedBox(
      width: 48,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildPlayerRow(Player p) {
    final disabled = _isDisabled(p);
    final isSelected = _selected?.id == p.id;
    final ol = _oversLeft(p);
    final w = _wickets(p);
    final e = _economy(p);

    return GestureDetector(
      onTap: disabled ? null : () => setState(() => _selected = p),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.green.shade100
              : disabled
              ? Colors.grey.shade100
              : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: isSelected
              ? Border.all(color: Colors.green.shade600, width: 1.5)
              : null,
        ),
        child: Row(
          children: [
            // Name
            Expanded(
              child: Text(
                p.name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: disabled ? Colors.grey : Colors.black87,
                ),
              ),
            ),
            // OL
            SizedBox(
              width: 48,
              child: Text(
                '$ol',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: disabled
                      ? Colors.grey
                      : ol == 0
                      ? Colors.red
                      : Colors.black87,
                ),
              ),
            ),
            // W
            SizedBox(
              width: 48,
              child: Text(
                '$w',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: disabled ? Colors.grey : Colors.black87,
                ),
              ),
            ),
            // E
            SizedBox(
              width: 48,
              child: Text(
                e == 0 ? '-' : e.toStringAsFixed(1),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: disabled ? Colors.grey : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}