// lib/features/video_call/presentation/bloc/video_call_event.dart

import 'package:equatable/equatable.dart';

abstract class VideoCallEvent extends Equatable {
  const VideoCallEvent();

  @override
  List<Object?> get props => [];
}

class JoinCall extends VideoCallEvent {
  final String roomId;
  final String userName;

  const JoinCall({
    required this.roomId,
    required this.userName,
  });

  @override
  List<Object?> get props => [roomId, userName];
}

class LeaveCall extends VideoCallEvent {}

class ToggleMicrophone extends VideoCallEvent {}

class ToggleCamera extends VideoCallEvent {}

