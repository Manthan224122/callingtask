import '../repositories/video_call_repository.dart';

class DisconnectFromRoom {
  final VideoCallRepository repository;

  const DisconnectFromRoom({required this.repository});

  Future<void> call() async {
    await repository.disconnect();
  }
}