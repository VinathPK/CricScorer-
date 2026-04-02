import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/player.dart';
import '../screens/widgets/trapezoid_painter.dart';
import 'dart:ui';

/// A reusable dialog for selecting a batsman from a list of available players.
///
/// Usage — opening selection (call twice, chained):
/// ```dart
/// final striker = await SelectBatsmanDialog.show(
///   context,
///   title: 'Select Striker',
///   availablePlayers: battingTeam.players,
/// );
/// if (striker == null) return;
///
/// final nonStriker = await SelectBatsmanDialog.show(
///   context,
///   title: 'Select Non-Striker',
///   availablePlayers: battingTeam.players,
///   excludedPlayerIds: {striker.id},
/// );
/// ```
///
/// Usage — after a wicket falls:
/// ```dart
/// final newBatter = await SelectBatsmanDialog.show(
///   context,
///   title: 'Select Batsman',
///   availablePlayers: battingTeam.players,
///   excludedPlayerIds: alreadyUsedIds,
/// );
/// ```
class SelectBatsmanDialog extends StatefulWidget {
  final String title;
  final List<Player> availablePlayers;

  /// IDs of players that should not be selectable (already batting / dismissed).
  final Set<String> excludedPlayerIds;

  const SelectBatsmanDialog({
    super.key,
    required this.title,
    required this.availablePlayers,
    this.excludedPlayerIds = const {},
  });

  /// Convenience static helper so callers don't need to write showDialog manually.
  static Future<Player?> show(
      BuildContext context, {
        required String title,
        required List<Player> availablePlayers,
        Set<String> excludedPlayerIds = const {},
      }) {
    return showDialog<Player>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SelectBatsmanDialog(
        title: title,
        availablePlayers: availablePlayers,
        excludedPlayerIds: excludedPlayerIds,
      ),
    );
  }

  @override
  State<SelectBatsmanDialog> createState() => _SelectBatsmanDialogState();
}

class _SelectBatsmanDialogState extends State<SelectBatsmanDialog> {
  final _searchController = TextEditingController();
  List<Player> _filtered = [];
  Player? _selected;

  List<Player> get _eligible => widget.availablePlayers
      .where((p) => !widget.excludedPlayerIds.contains(p.id))
      .toList();

  @override
  void initState() {
    super.initState();
    _filtered = _eligible;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    final base = _eligible;
    setState(() {
      _filtered = value.isEmpty
          ? base
          : base
          .where((p) =>
          p.name.toLowerCase().contains(value.toLowerCase()))
          .toList();
    });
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
        backgroundColor: const Color(0xFFF0F0F0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.black, width: 3.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: 420,
            height: 520,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Title ──
                Center(
                  child: Text(
                    widget.title,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.brown.shade800,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ── Search ──
                TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s]')),
                  ],
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: 'Search players...',
                    suffixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // ── Player list ──
                Expanded(
                  child: _filtered.isEmpty
                      ? const Center(
                    child: Text(
                      'No players available.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                      : ListView.builder(
                    itemCount: _filtered.length,
                    itemBuilder: (_, i) {
                      final player = _filtered[i];
                      final isSelected = _selected?.id == player.id;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selected = player),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF8B0000)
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

                // ── Confirm button ──
                SizedBox(
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: _selected != null ? _confirm : null,
                    child: CustomPaint(
                      painter: TrapezoidPainter(
                        fillColor: _selected != null
                            ? const Color(0xFF8B0000)
                            : Colors.grey.shade400,
                        borderColor: Colors.black,
                        slantAmount: 12.0,
                        borderWidth: 2.5,
                      ),
                      child: SizedBox(
                        height: 50,
                        child: Center(
                          child: Text(
                            'Confirm',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _selected != null
                                  ? Colors.white
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ),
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
}