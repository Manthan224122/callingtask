import 'package:flutter/material.dart';

class ControlButtons extends StatelessWidget {
  final bool isMuted;
  final bool isCameraOff;
  final VoidCallback onToggleMute;
  final VoidCallback onToggleCamera;
  final VoidCallback onEndCall;

  const ControlButtons({
    super.key,
    required this.isMuted,
    required this.isCameraOff,
    required this.onToggleMute,
    required this.onToggleCamera,
    required this.onEndCall,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2E),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildButton(
            icon: isMuted ? Icons.mic_off : Icons.mic,
            label: isMuted ? 'Unmute' : 'Mute',
            color: isMuted ? Colors.red : Colors.white,
            bgColor: isMuted ? Colors.red.withOpacity(0.2) : Colors.white.withOpacity(0.1),
            onTap: () {
              print('🎤 Mute button pressed. isMuted: $isMuted');
              onToggleMute();
            },
          ),
          _buildButton(
            icon: isCameraOff ? Icons.videocam_off : Icons.videocam,
            label: isCameraOff ? 'Start Video' : 'Stop Video',
            color: isCameraOff ? Colors.red : Colors.white,
            bgColor: isCameraOff ? Colors.red.withOpacity(0.2) : Colors.white.withOpacity(0.1),
            onTap: () {
              print('📹 Camera button pressed. isCameraOff: $isCameraOff');
              onToggleCamera();
            },
          ),
          _buildButton(
            icon: Icons.call_end,
            label: 'Leave',
            color: Colors.white,
            bgColor: Colors.red,
            onTap: onEndCall,
            isEndCall: true,
          ),
        ],
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
    bool isEndCall = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(50),
          child: Container(
            width: isEndCall ? 64 : 56,
            height: isEndCall ? 64 : 56,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: isEndCall ? 30 : 26),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}