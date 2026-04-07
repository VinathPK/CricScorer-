import 'package:flutter/material.dart';
import '../../models/player.dart';
import '../../models/team.dart';
import '../players/player_detail_screen.dart';
import '../widgets/decorated_background.dart';
import '../../widgets/app_click_effect.dart';
import '../../app_state.dart';
import '../../windows/create_player_dialog.dart';

class TeamPlayersScreen extends StatefulWidget {
  final Team team;
  const TeamPlayersScreen({super.key, required this.team});

  @override
  State<TeamPlayersScreen> createState() => _TeamPlayersScreenState();
}

class _TeamPlayersScreenState extends State<TeamPlayersScreen> {
  @override
  Widget build(BuildContext context) {
    final players = widget.team.players;

    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => CreatePlayerDialog(
              onCreated: (player) async {
                // Add the player globally
                await AppState().addPlayer(player);
                // Add to the team and save
                setState(() {
                  widget.team.players.add(player);
                });
                await AppState().updateTeam(widget.team);
              },
            ),
          );
        },
        backgroundColor: const Color(0xFF8B0000),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Create Player', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: DecoratedBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 16),
              Expanded(
                child: players.isEmpty
                    ? const Center(
                        child: Text(
                          'No players in this team yet.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(bottom: 80), // padding for FAB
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(
                    widget.team.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const Text(
                    'Team Players',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              AppClickEffect(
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
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerCard(BuildContext context, Player player) {
    final isCaptain = widget.team.captainId == player.id;
    
    return AppClickEffect(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PlayerDetailScreen(player: player, team: widget.team),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '${player.name}  •  Age: ${player.age}  •  ${player.gender}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            if (isCaptain)
              const Row(
                children: [
                  SizedBox(width: 8),
                  Icon(Icons.stars, color: Color(0xFF8B0000), size: 20),
                  SizedBox(width: 4),
                  Text(
                    'Captain',
                    style: TextStyle(
                      color: Color(0xFF8B0000),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
