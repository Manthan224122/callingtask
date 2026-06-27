import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/video_call_bloc.dart';
import '../bloc/video_call_event.dart';
import '../bloc/video_call_state.dart';
import '../widgets/control_buttons.dart';
import '../widgets/video_tile.dart';

class CallScreen extends StatelessWidget {
  const CallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _showLeaveDialog(context);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF1C1C1E),
        body: BlocConsumer<VideoCallBloc, VideoCallState>(
          listener: (context, state) {
            if (state is VideoCallDisconnected) {
              Navigator.pop(context);
            }
          },
          builder: (context, state) {
            if (state is VideoCallConnected) {
              return _buildCallUI(context, state);
            }
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCallUI(BuildContext context, VideoCallConnected state) {
    return SafeArea(
      child: Column(
        children: [
          // Top bar
          _buildTopBar(),

          // Video grid
          Expanded(
            child: state.remoteParticipants.isEmpty
                ? _buildWaitingScreen()
                : _buildVideoGrid(state),
          ),

          // Controls
          ControlButtons(
            isMuted: !state.localParticipant.isMicrophoneEnabled,
            isCameraOff: !state.localParticipant.isCameraEnabled,
            onToggleMute: () => context.read<VideoCallBloc>().add(ToggleMicrophone()),
            onToggleCamera: () => context.read<VideoCallBloc>().add(ToggleCamera()),
            onEndCall: () => _showLeaveDialog(context),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.black.withOpacity(0.3),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Connected',
                  style: TextStyle(color: Colors.green, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const Spacer(),
          const Icon(Icons.lock, color: Colors.green, size: 16),
          const SizedBox(width: 6),
          const Text(
            'Encrypted',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildWaitingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.people_outline, size: 50, color: Colors.white54),
          ),
          const SizedBox(height: 24),
          const Text(
            'Waiting for participants',
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          const Text(
            'Share the meeting ID to invite others',
            style: TextStyle(color: Colors.white54, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoGrid(VideoCallConnected state) {
    return Stack(
      children: [
        // Remote participants
        GridView.builder(
          padding: const EdgeInsets.all(4),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: state.remoteParticipants.length == 1 ? 1 : 2,
            childAspectRatio: 0.78,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
          ),
          itemCount: state.remoteParticipants.length,
          itemBuilder: (context, index) {
            return VideoTile(participant: state.remoteParticipants[index]);
          },
        ),

        // Local participant PIP - BOTTOM RIGHT
        Positioned(
          bottom: 8,
          right: 8,
          child: GestureDetector(
            onTap: () {
              // Swap or expand local video
            },
            child: Container(
              width: 140,
              height: 190,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: state.localParticipant.isCameraEnabled ? Colors.green : Colors.red,
                  width: 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.6),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Video placeholder
                    Container(
                      color: const Color(0xFF2C2C2E),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: Colors.blue.shade700,
                              child: Text(
                                state.localParticipant.name.isNotEmpty
                                    ? state.localParticipant.name[0].toUpperCase()
                                    : 'Y',
                                style: const TextStyle(
                                  fontSize: 24,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Name tag at bottom
                    Positioned(
                      bottom: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'You',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showLeaveDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Leave Meeting'),
        content: const Text('Are you sure you want to leave this meeting?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<VideoCallBloc>().add(LeaveCall());
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
  }
}