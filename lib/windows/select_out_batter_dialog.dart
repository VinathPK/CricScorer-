import 'package:flutter/material.dart';
import 'dart:ui';
import '../models/match.dart';

class SelectOutBatterDialog extends StatelessWidget {
  final BatterScore striker;
  final BatterScore nonStriker;

  const SelectOutBatterDialog({
    super.key,
    required this.striker,
    required this.nonStriker,
  });

  static Future<BatterScore?> show(
      BuildContext context, {
        required BatterScore striker,
        required BatterScore nonStriker,
      }) {
    return showDialog<BatterScore>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SelectOutBatterDialog(
        striker: striker,
        nonStriker: nonStriker,
      ),
    );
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
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Who was run out?',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade800,
                ),
              ),
              const SizedBox(height: 24),
              _buildBatterButton(context, striker, 'Striker'),
              const SizedBox(height: 16),
              _buildBatterButton(context, nonStriker, 'Non-Striker'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBatterButton(BuildContext context, BatterScore batter, String role) {
    return GestureDetector(
      onTap: () => Navigator.pop(context, batter),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.shade800, width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              batter.player.name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            Text(
              role,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
