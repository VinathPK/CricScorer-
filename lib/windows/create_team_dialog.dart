import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../app_state.dart';
import '../models/player.dart';
import '../models/team.dart';
import 'create_player_dialog.dart';
import 'select_player_dialog.dart';

class CreateTeamDialog extends StatefulWidget {
  final VoidCallback onCreated;
  final List<String> excludedPlayerIds;
  const CreateTeamDialog({super.key, required this.onCreated, this.excludedPlayerIds = const []});

  @override
  State<CreateTeamDialog> createState() => _CreateTeamDialogState();
}

class _CreateTeamDialogState extends State<CreateTeamDialog> {
  final _appState = AppState();
  final _nameController = TextEditingController();

  Color _primaryColor = const Color(0xFFAAAAAA);
  Color _secondaryColor = const Color(0xFFFFFFFF);
  final List<Player> _players = [];
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _openColorPicker({required bool isPrimary}) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
            isPrimary ? 'Pick a primary colour' : 'Pick a secondary colour'),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: isPrimary ? _primaryColor : _secondaryColor,
            onColorChanged: (c) => setState(() {
              if (isPrimary) {
                _primaryColor = c;
              } else {
                _secondaryColor = c;
              }
            }),
            enableAlpha: false,
            labelTypes: const [],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveTeam() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a team name.')));
      return;
    }
    if (_players.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please add at least 2 players to the team.')));
      return;
    }
    
    setState(() => _saving = true);
    try {
      final captain = await showDialog<Player>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _SelectCaptainDialog(players: _players),
      );

      if (captain == null) return; // User cancelled select captain

      final team = Team(
        id: _appState.generateId(),
        name: name,
        players: List.from(_players),
        captainId: captain.id,
        primaryColor:
        '#${_primaryColor.value.toRadixString(16).substring(2).toUpperCase()}',
        secondaryColor:
        '#${_secondaryColor.value.toRadixString(16).substring(2).toUpperCase()}',
      );
      
      await _appState.addTeam(team); // Immediate Firebase upload
      widget.onCreated();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save team: $e')),
        );
      }
    }
  }

  Widget _colorRow({required bool isPrimary}) {
    final color = isPrimary ? _primaryColor : _secondaryColor;
    return Row(
      children: [
        GestureDetector(
          onTap: () => _openColorPicker(isPrimary: isPrimary),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const SweepGradient(
                colors: [
                  Colors.red,
                  Colors.yellow,
                  Colors.green,
                  Colors.cyan,
                  Colors.blue,
                  Colors.purple,
                  Colors.red,
                ],
              ),
              border: Border.all(color: Colors.black, width: 1.5),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.black, width: 1.5),
          ),
        ),
      ],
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
        child: SizedBox(
          width: 360,
          height: 600,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    'Create Team',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.brown.shade700,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                const Text('Team Name',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameController,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                    LengthLimitingTextInputFormatter(30),
                  ],
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                const Text('Primary Color',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 10),
                _colorRow(isPrimary: true),
                const SizedBox(height: 20),

                const Text('Secondary Color',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 10),
                _colorRow(isPrimary: false),
                const SizedBox(height: 20),

                if (_players.isNotEmpty) ...[
                  const Text('Players',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 8),
                  Column(
                    children: List.generate(
                      _players.length,
                          (i) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(_players[i].name,
                                  style: const TextStyle(fontSize: 15)),
                            ),
                            GestureDetector(
                                onTap: () => setState(() => _players.removeAt(i)),
                                child: const Icon(Icons.close,
                                    size: 18, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final selected = await showDialog<Player>(
                            context: context,
                            builder: (_) => SelectPlayerDialog(
                              alreadyAdded: _players,
                              excludedPlayerIds: widget.excludedPlayerIds,
                            ),
                          );
                          if (selected != null) {
                            setState(() => _players.add(selected));
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.black),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Import / Select',
                            style: TextStyle(color: Colors.black)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final created = await showDialog<Player>(
                            context: context,
                            builder: (_) => const CreatePlayerDialog(),
                          );
                          if (created != null && mounted) {
                            setState(() => _saving = true);
                            try {
                              await _appState.addPlayer(created); // Immediate Firebase upload
                              setState(() {
                                _players.add(created);
                                _saving = false;
                              });
                            } catch (e) {
                              if (mounted) {
                                setState(() => _saving = false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Failed to save player: $e')),
                                );
                              }
                            }
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.black),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Create',
                            style: TextStyle(color: Colors.black)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _saveTeam,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B0000),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    child: _saving
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                        : const Text('Save Team',
                        style: TextStyle(color: Colors.white, fontSize: 16)),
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

class _SelectCaptainDialog extends StatefulWidget {
  final List<Player> players;
  const _SelectCaptainDialog({required this.players});

  @override
  State<_SelectCaptainDialog> createState() => _SelectCaptainDialogState();
}

class _SelectCaptainDialogState extends State<_SelectCaptainDialog> {
  Player? _selected;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFFF0F0F0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.black, width: 2),
      ),
      title: const Text('Select Team Captain',
          style: TextStyle(fontWeight: FontWeight.bold)),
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