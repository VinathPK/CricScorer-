import 'package:flutter/material.dart';
import '../theme.dart';
import '../auth_service.dart';
import '../app_state.dart';
import '../firebase_service.dart';
import '../widgets/app_click_effect.dart';
import 'new_game/new_game_flow.dart';
import 'players/players_screen.dart';
import 'teams/teams_screen.dart';
import 'match_history/match_history_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('lib/assets/homepagebackground.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.topRight,
                  child: AppClickEffect(
                    onTap: () => _showAccountDialog(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.white.withAlpha(200),
                      ),
                      child: const Icon(Icons.account_circle, size: 24),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              _buildMenuItems(context),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItems(BuildContext context) {
    final items = [
      {'label': 'New Game', 'active': true, 'image': 'lib/assets/new game logo.webp'},
      {'label': 'Players', 'active': true, 'image': 'lib/assets/players.logo.webp'},
      {'label': 'Teams', 'active': true, 'image': 'lib/assets/teams logo.webp'},
      {'label': 'Match History', 'active': true, 'image': 'lib/assets/match history logo.webp'},
    ];

    return Column(
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: _buildMenuItem(
            context,
            label: item['label'] as String,
            active: item['active'] as bool,
            imagePath: item['image'] as String,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMenuItem(BuildContext context,
      {required String label, required bool active, required String imagePath}) {
    const double slant = 18.0;
    const double buttonHeight = 50.0;
    const double imageWidth = 60.0;
    const double borderWidth = 1.8;
    final double screenWidth = MediaQuery.of(context).size.width;
    final double buttonWidth = screenWidth - imageWidth + slant - 100;

    return AppClickEffect(
      onTap: active ? () => _navigate(context, label) : null,
      child: Opacity(
        opacity: active ? 1.0 : 0.5,
        child: SizedBox(
          height: buttonHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // ── Main button ──
              Positioned(
                left: 0,
                child: CustomPaint(
                  painter: _SlantPainter(
                    fillColor: const Color(0xFFDDDDDD),
                    borderColor: Colors.black,
                    borderWidth: borderWidth,
                    slantAmount: slant,
                    width: buttonWidth,
                    height: buttonHeight,
                    drawLeftEdge: true,
                    drawRightEdge: true,
                  ),
                  child: SizedBox(
                    width: buttonWidth,
                    height: buttonHeight,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 20, right: 36),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          label,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF8B0000),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // ── Image placeholder — overlaps at the slant seam ──
              Positioned(
                left: buttonWidth - slant,
                child: CustomPaint(
                  painter: _SlantPainter(
                    fillColor: const Color(0xFFCCCCCC),
                    borderColor: Colors.black,
                    borderWidth: borderWidth,
                    slantAmount: slant,
                    width: imageWidth,
                    height: buttonHeight,
                    drawLeftEdge: true,
                    drawRightEdge: true,
                  ),
                  child: SizedBox(
                    width: imageWidth,
                    height: buttonHeight,
                    child: Center(
                      child: Image.asset(
                        imagePath,
                        width: 32,
                        height: 32,
                        fit: BoxFit.contain,
                        errorBuilder: (ctx, err, stack) => const Icon(Icons.image, color: Color(0xFF888888), size: 26),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigate(BuildContext context, String label) {
    if (label == 'New Game') {
      showDialog(context: context, builder: (_) => NewGameFlow());
    } else if (label == 'Players') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PlayersScreen()),
      );
    } else if (label == 'Teams') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const TeamsScreen()),
      );
    } else if (label == 'Match History') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const MatchHistoryScreen()),
      );
    }
  }

  void _showAccountDialog(BuildContext context) {
    final user = AuthService().currentUser;
    final email = user?.email ?? 'Unknown';

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, Colors.grey.shade50],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Profile icon ──
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B0000).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_circle,
                  size: 48,
                  color: Color(0xFF8B0000),
                ),
              ),
              const SizedBox(height: 16),
              // ── User email ──
              Text(
                email,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              // ── Sign Out button ──
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.pop(context);
                    AppState().reset();
                    FirebaseService().clearUserId();
                    await AuthService().signOut();
                  },
                  icon: const Icon(Icons.logout, size: 18),
                  label: const Text(
                    'Sign Out',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B0000),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // ── Created by credit ──
              Text(
                'Created by Vinath P K',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade400,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlantPainter extends CustomPainter {
  final Color fillColor;
  final Color borderColor;
  final double borderWidth;
  final double slantAmount;
  final double width;
  final double height;
  final bool drawLeftEdge;
  final bool drawRightEdge;

  const _SlantPainter({
    required this.fillColor,
    required this.borderColor,
    required this.borderWidth,
    required this.slantAmount,
    required this.width,
    required this.height,
    this.drawLeftEdge = true,
    this.drawRightEdge = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final topLeft = Offset(0, 0);
    final topRight = Offset(width, 0);
    final bottomRight = Offset(width - slantAmount, height);
    final bottomLeft = Offset(0, height);

    final fillPath = Path()
      ..moveTo(topLeft.dx, topLeft.dy)
      ..lineTo(topRight.dx, topRight.dy)
      ..lineTo(bottomRight.dx, bottomRight.dy)
      ..lineTo(bottomLeft.dx, bottomLeft.dy)
      ..close();

    canvas.drawShadow(fillPath, Colors.black, 6.0, false);
    canvas.drawPath(fillPath, Paint()..color = fillColor);

    final borderPaint = Paint()
      ..color = borderColor
      ..strokeWidth = borderWidth
      ..strokeCap = StrokeCap.square
      ..style = PaintingStyle.stroke;

    canvas.drawLine(topLeft, topRight, borderPaint);
    canvas.drawLine(bottomLeft, bottomRight, borderPaint);
    if (drawLeftEdge) canvas.drawLine(topLeft, bottomLeft, borderPaint);
    if (drawRightEdge) canvas.drawLine(topRight, bottomRight, borderPaint);
  }

  @override
  bool shouldRepaint(_SlantPainter old) =>
      old.fillColor != fillColor ||
          old.borderColor != borderColor ||
          old.borderWidth != borderWidth ||
          old.slantAmount != slantAmount ||
          old.width != width ||
          old.height != height ||
          old.drawLeftEdge != drawLeftEdge ||
          old.drawRightEdge != drawRightEdge;
}