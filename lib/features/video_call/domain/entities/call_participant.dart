import 'package:equatable/equatable.dart';

class CallParticipant extends Equatable {
  final String participantId;
  final String name;
  final bool isLocal;
  final bool isCameraEnabled;
  final bool isMicrophoneEnabled;

  const CallParticipant({
    required this.participantId,
    required this.name,
    this.isLocal = false,
    this.isCameraEnabled = true,
    this.isMicrophoneEnabled = true,
  });

  @override
  List<Object?> get props => [
    participantId,
    name,
    isLocal,
    isCameraEnabled,
    isMicrophoneEnabled,
  ];

  CallParticipant copyWith({
    String? participantId,
    String? name,
    bool? isLocal,
    bool? isCameraEnabled,
    bool? isMicrophoneEnabled,
  }) {
    return CallParticipant(
      participantId: participantId ?? this.participantId,
      name: name ?? this.name,
      isLocal: isLocal ?? this.isLocal,
      isCameraEnabled: isCameraEnabled ?? this.isCameraEnabled,
      isMicrophoneEnabled: isMicrophoneEnabled ?? this.isMicrophoneEnabled,
    );
  }
}