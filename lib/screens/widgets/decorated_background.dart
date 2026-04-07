import 'package:flutter/material.dart';

class DecoratedBackground extends StatelessWidget {
  final Widget child;
  const DecoratedBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFFEEEEEE), // Fallback to theme background color
      child: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              'lib/assets/background.webp',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox.shrink(); 
              },
            ),
          ),
          child,
        ],
      ),
    );
  }
}
