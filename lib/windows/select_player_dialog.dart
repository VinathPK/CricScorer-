import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app_state.dart';
import '../models/player.dart';

class SelectPlayerDialog extends StatefulWidget {
  final List<Player> alreadyAdded;
  final List<String> excludedPlayerIds;
  const SelectPlayerDialog({super.key, required this.alreadyAdded,this.excludedPlayerIds = const []});

  @override
  State<SelectPlayerDialog> createState() => _SelectPlayerDialogState();
}

class _SelectPlayerDialogState extends State<SelectPlayerDialog> {
  final _appState = AppState();
  List<Player> _filtered = [];
  bool _hasTyped = false;

  void _onSearchChanged(String value) {
    final addedIds = widget.alreadyAdded.map((p) => p.id).toSet();
    final excluded = widget.excludedPlayerIds.toSet();
    setState(() {
      _hasTyped = true;
      _filtered = value.isEmpty
          ? []
          : _appState.searchPlayers(value)
          .where((p) => !addedIds.contains(p.id))
          .where((p) => !excluded.contains(p.id))
          .toList();
    });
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
          height: 520,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  'Select Player',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown.shade700,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                autofocus: true,
                onChanged: _onSearchChanged,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s]')),
                ],
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: 'Type to search players...',
                  suffixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(child: _buildPlayerList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerList() {
    if (!_hasTyped) {
      return const Center(
        child: Text('Start typing to search...',
            style: TextStyle(color: Colors.grey)),
      );
    }
    if (_filtered.isEmpty) {
      return const Center(
        child: Text('No matching players.',
            style: TextStyle(color: Colors.grey)),
      );
    }
    return ListView.builder(
      itemCount: _filtered.length,
      itemBuilder: (_, i) {
        final player = _filtered[i];
        return GestureDetector(
          onTap: () => Navigator.pop(context, player),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(player.name,
                style: const TextStyle(fontSize: 15)),
          ),
        );
      },
    );
  }
}