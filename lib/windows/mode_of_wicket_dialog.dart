import 'package:flutter/material.dart';

class ModeOfWicketDialog extends StatefulWidget {
  final bool isFreeHitOrNoBall;
  const ModeOfWicketDialog({super.key, this.isFreeHitOrNoBall = false});

  static Future<String?> show(BuildContext context, {bool isFreeHitOrNoBall = false}) {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ModeOfWicketDialog(isFreeHitOrNoBall: isFreeHitOrNoBall),
    );
  }

  @override
  State<ModeOfWicketDialog> createState() => _ModeOfWicketDialogState();
}

class _ModeOfWicketDialogState extends State<ModeOfWicketDialog> {
  String? _selectedMode;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFEBEBEB),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Colors.grey, width: 2.0),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title and Icon
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Mode of Wicket',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF5A0E0E),
                  ),
                ),
                SizedBox(width: 8),
                Text('🏏', style: TextStyle(fontSize: 26)),
              ],
            ),
            const SizedBox(height: 32),

            // Grid
            Row(
              children: [
                _buildModeButton('Caught'),
                const SizedBox(width: 16),
                _buildModeButton('Bowled'),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildModeButton('Stumped'),
                const SizedBox(width: 16),
                _buildModeButton('Run Out'),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildModeButton('Hit Wicket'),
                const SizedBox(width: 16),
                _buildModeButton('Retd. Hurt'),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildModeButton('LBW'),
                const SizedBox(width: 16),
                _buildBackButton(),
              ],
            ),
            const SizedBox(height: 32),

            // Confirm
            _buildConfirmButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildModeButton(String title) {
    final bool isDisabled = widget.isFreeHitOrNoBall && title != 'Run Out';
    final isSelected = _selectedMode == title;
    return Expanded(
      child: GestureDetector(
        onTap: isDisabled ? null : () {
          setState(() {
            _selectedMode = title;
          });
        },
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: isDisabled ? const Color(0xFFD0D0D0) : (isSelected ? Colors.grey.shade400 : const Color(0xFFE2E2E2)),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDisabled ? Colors.grey.shade400 : (isSelected ? const Color(0xFF5A0E0E) : Colors.black87),
              width: isSelected ? 2.0 : 1.5,
            ),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDisabled ? Colors.grey.shade500 : (isSelected ? const Color(0xFF5A0E0E) : Colors.black87),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton() {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          Navigator.pop(context); // Close without returning anything
        },
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.black, width: 1.5),
          ),
          child: const Center(
            child: Icon(Icons.arrow_back, color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildConfirmButton() {
    return GestureDetector(
      onTap: () {
        if (_selectedMode != null) {
          Navigator.pop(context, _selectedMode);
        } else {
          // Do nothing if none selected (as per typical flow)
          Navigator.pop(context, null); // Actually we can just pop null to close it
        }
      },
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          color: const Color(0xFF4A0808),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black, width: 1.0),
        ),
        child: const Center(
          child: Text(
            'Confirm',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}
