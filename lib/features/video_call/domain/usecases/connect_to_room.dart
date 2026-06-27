// lib/features/video_call/domain/usecases/connect_to_room.dart
import '../repositories/video_call_repository.dart';

class ConnectToRoom {
  final VideoCallRepository repository;

  const ConnectToRoom({required this.repository});

  Future<void> call({
    required String roomId,
    required String userName,
  }) async {
    print('🔗 ConnectToRoom usecase: $userName -> $roomId');
    await repository.connect(roomId, userName);
    print('🔗 ConnectToRoom usecase: completed');
  }
}