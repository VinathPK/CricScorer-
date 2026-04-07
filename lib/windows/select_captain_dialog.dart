import 'package:flutter/material.dart';
import '../models/player.dart';

class SelectCaptainDialog extends StatefulWidget {
  final List<Player> players;
  final String teamName;

  const SelectCaptainDialog({
    super.key,
    required this.players,
    required this.teamName,
  });

  @override
  State<SelectCaptainDialog> createState() => _SelectCaptainDialogState();
}

class _SelectCaptainDialogState extends State<SelectCaptainDialog> {
  Player? _selected;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFFF0F0F0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.black, width: 2),
      ),
      title: Text('Select Captain for ${widget.teamName}',
          style: const TextStyle(fontWeight: FontWeight.bold)),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: widget.players.map((player) {
              return RadioListTile<Player>(
                title: Text(player.name),
                value: player,
                groupValue: _selected,
                activeColor: const Color(0xFF8B0000),
                onChanged: (val) => setState(() => _selected = val),
              );
            }).toList(),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _selected == null
              ? null
              : () => Navigator.pop(context, _selected),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF8B0000),
          ),
          child: const Text('Confirm', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
