import 'package:equatable/equatable.dart';

import '../../video_call/domain/entities/call_participant.dart';

abstract class VideoCallState extends Equatable {
  const VideoCallState();

  @override
  List<Object?> get props => [];
}

class VideoCallInitial extends VideoCallState {}

class VideoCallLoading extends VideoCallState {}

class VideoCallConnected extends VideoCallState {
  final CallParticipant localParticipant;
  final List<CallParticipant> remoteParticipants;

  const VideoCallConnected({
    required this.localParticipant,
    required this.remoteParticipants,
  });

  @override
  List<Object?> get props => [localParticipant, remoteParticipants];
}

class VideoCallDisconnected extends VideoCallState {}

class VideoCallError extends VideoCallState {
  final String message;

  const VideoCallError({required this.message});

  @override
  List<Object?> get props => [message];
}