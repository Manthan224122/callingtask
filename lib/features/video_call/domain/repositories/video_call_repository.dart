// lib/features/video_call/domain/repositories/video_call_repository.dart
import '../entities/call_participant.dart';

abstract class VideoCallRepository {
  Future<void> connect(String roomId, String userName);
  Future<void> disconnect();
  Future<void> toggleMicrophone();
  Future<void> toggleCamera();

  Stream<CallParticipant> get localParticipantStream;
  Stream<List<CallParticipant>> get remoteParticipantsStream;
  Stream<bool> get connectionStateStream;
}