import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../video_call/domain/entities/call_participant.dart';
import '../../video_call/domain/repositories/video_call_repository.dart';
import '../../video_call/domain/usecases/connect_to_room.dart';
import '../../video_call/domain/usecases/disconnect_from_room.dart';
import 'video_call_event.dart';
import 'video_call_state.dart';

class VideoCallBloc extends Bloc<VideoCallEvent, VideoCallState> {
  final ConnectToRoom connectToRoom;
  final DisconnectFromRoom disconnectFromRoom;
  final VideoCallRepository repository;

  StreamSubscription<CallParticipant>? _localSub;
  StreamSubscription<List<CallParticipant>>? _remoteSub;

  VideoCallBloc({
    required this.connectToRoom,
    required this.disconnectFromRoom,
    required this.repository,
  }) : super(VideoCallInitial()) {
    _localSub = repository.localParticipantStream.listen(_onLocalUpdate);
    _remoteSub = repository.remoteParticipantsStream.listen(_onRemoteUpdate);

    on<JoinCall>(_onJoinCall);
    on<LeaveCall>(_onLeaveCall);
    on<ToggleMicrophone>(_onToggleMicrophone);
    on<ToggleCamera>(_onToggleCamera);
  }

  void _onLocalUpdate(CallParticipant participant) {
    if (state is VideoCallLoading || state is VideoCallConnected) {
      final remote = state is VideoCallConnected
          ? (state as VideoCallConnected).remoteParticipants
          : <CallParticipant>[];
      emit(VideoCallConnected(localParticipant: participant, remoteParticipants: remote));
    }
  }

  void _onRemoteUpdate(List<CallParticipant> participants) {
    if (state is VideoCallLoading || state is VideoCallConnected) {
      final local = state is VideoCallConnected
          ? (state as VideoCallConnected).localParticipant
          : CallParticipant(participantId: 'local', name: 'You', isLocal: true);
      emit(VideoCallConnected(localParticipant: local, remoteParticipants: participants));
    }
  }

  Future<void> _onJoinCall(JoinCall event, Emitter<VideoCallState> emit) async {
    emit(VideoCallLoading());
    try {
      await connectToRoom.call(roomId: event.roomId, userName: event.userName);
    } catch (e) {
      emit(VideoCallError(message: e.toString()));
    }
  }

  Future<void> _onLeaveCall(LeaveCall event, Emitter<VideoCallState> emit) async {
    await disconnectFromRoom.call();
    emit(VideoCallDisconnected());
  }

  Future<void> _onToggleMicrophone(ToggleMicrophone event, Emitter<VideoCallState> emit) async {
    await repository.toggleMicrophone();
  }

  Future<void> _onToggleCamera(ToggleCamera event, Emitter<VideoCallState> emit) async {
    await repository.toggleCamera();
  }

  @override
  Future<void> close() {
    _localSub?.cancel();
    _remoteSub?.cancel();
    return super.close();
  }
}