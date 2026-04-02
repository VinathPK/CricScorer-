import 'package:flutter/material.dart';
import 'dart:ui';
import '../models/player.dart';

class SelectFielderDialog extends StatefulWidget {
  final List<Player> fieldingTeamPlayers;
  final String title;

  const SelectFielderDialog({
    super.key,
    required this.fieldingTeamPlayers,
    required this.title,
  });

  static Future<Player?> show(
      BuildContext context, {
        required List<Player> fieldingTeamPlayers,
        required String title,
      }) {
    return showDialog<Player>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SelectFielderDialog(
        fieldingTeamPlayers: fieldingTeamPlayers,
        title: title,
      ),
    );
  }

  @override
  State<SelectFielderDialog> createState() => _SelectFielderDialogState();
}

class _SelectFielderDialogState extends State<SelectFielderDialog> {
  Player? _selected;

  void _confirm() {
    if (_selected != null) {
      Navigator.pop(context, _selected);
    }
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
                Center(
                  child: Text(
                    widget.title,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade800,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: widget.fieldingTeamPlayers.length,
                    itemBuilder: (_, i) => _buildPlayerRow(widget.fieldingTeamPlayers[i]),
                  ),
                ),
                const SizedBox(height: 20),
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerRow(Player p) {
    final isSelected = _selected?.id == p.id;

    return GestureDetector(
      onTap: () => setState(() => _selected = p),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.green.shade100 : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: isSelected ? Border.all(color: Colors.green.shade600, width: 1.5) : null,
        ),
        child: Text(
          p.name,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }
}
