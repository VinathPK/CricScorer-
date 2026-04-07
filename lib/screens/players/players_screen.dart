import 'dart:async';
import 'package:flutter/material.dart';
import '../../app_state.dart';
import '../../models/player.dart';
import '../../theme.dart';
import 'player_detail_screen.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/decorated_background.dart';
import '../../widgets/app_click_effect.dart';
import '../../windows/create_player_dialog.dart';

class PlayersScreen extends StatefulWidget {
  const PlayersScreen({super.key});

  @override
  State<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends State<PlayersScreen> {
  final _appState = AppState();
  String _searchQuery = '';
  Timer? _debounceTimer;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Use cached data if available, or fetch
    _appState.fetchPlayers().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final players = _appState.searchPlayers(_searchQuery);
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: DecoratedBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SearchBarWidget(
                  onChanged: (q) {
                    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
                    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
                      if (mounted) setState(() => _searchQuery = q);
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _appState.isLoadingPlayers
                    ? const Center(child: CircularProgressIndicator())
                    : players.isEmpty
                    ? const Center(
                  child: Text(
                    'No players yet.\nTap Create to add one.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                )
                    : ListView.builder(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: players.length,
                  itemBuilder: (ctx, i) =>
                      _buildPlayerCard(ctx, players[i]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: Column(
        children: [
          // Row 1: Back button at top right
          Align(
            alignment: Alignment.topRight,
            child: AppClickEffect(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_back,
                    color: Colors.white, size: 28),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Row 2: Title & Create Button
          Row(
            children: [
              const Text('Players',
                  style: TextStyle(
                      fontSize: 42, fontWeight: FontWeight.w900)),
              const Spacer(),
              AppClickEffect(
                onTap: () => _showCreatePlayerDialog(context),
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
                      Text('+ ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('Create',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerCard(BuildContext context, Player player) {
    return AppClickEffect(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PlayerDetailScreen(player: player),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          '${player.name}  •  Age: ${player.age}  •  ${player.gender}',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  void _showCreatePlayerDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => CreatePlayerDialog(
        onCreated: (player) async {
          _appState.addPendingPlayer(player);
          if (mounted) setState(() {});
        },
      ),
    );
  }
}