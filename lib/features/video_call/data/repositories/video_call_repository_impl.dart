// lib/features/video_call/data/repositories/video_call_repository_impl.dart
import 'dart:async';
import 'package:livekit_client/livekit_client.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../domain/entities/call_participant.dart';
import '../../domain/repositories/video_call_repository.dart';

class VideoCallRepositoryImpl implements VideoCallRepository {
  Room? _room;
  LocalParticipant? _localParticipant;
  String _userName = '';
  bool _isCameraOn = true;
  bool _isMicOn = true;

  // DEMO MODE ON
  static const bool demoMode = true;

  final StreamController<CallParticipant> _localParticipantController =
  StreamController<CallParticipant>.broadcast();
  final StreamController<List<CallParticipant>> _remoteParticipantsController =
  StreamController<List<CallParticipant>>.broadcast();
  final StreamController<bool> _connectionStateController =
  StreamController<bool>.broadcast();

  @override
  Stream<CallParticipant> get localParticipantStream => _localParticipantController.stream;
  @override
  Stream<List<CallParticipant>> get remoteParticipantsStream => _remoteParticipantsController.stream;
  @override
  Stream<bool> get connectionStateStream => _connectionStateController.stream;

  @override
  Future<void> connect(String roomId, String userName) async {
    _userName = userName;

    if (demoMode) {
      await _connectDemoMode();
      return;
    }

    // Real connection
    try {
      await Permission.camera.request();
      await Permission.microphone.request();

      _room = Room();
      _room!.addListener(_onRoomEvent);
      // ... real connection code
    } catch (e) {
      _connectionStateController.add(false);
      throw Exception(e.toString());
    }
  }

  Future<void> _connectDemoMode() async {
    print('🎮 DEMO MODE - Starting...');
    _connectionStateController.add(true);

    await Future.delayed(const Duration(milliseconds: 500));

    // Emit local participant
    _localParticipantController.add(CallParticipant(
      participantId: 'local-demo',
      name: _userName,
      isLocal: true,
      isCameraEnabled: _isCameraOn,
      isMicrophoneEnabled: _isMicOn,
    ));

    await Future.delayed(const Duration(milliseconds: 300));

    // Emit remote participants
    _remoteParticipantsController.add([
      CallParticipant(
        participantId: 'remote-1',
        name: 'Alice',
        isLocal: false,
        isCameraEnabled: true,
        isMicrophoneEnabled: true,
      ),
      CallParticipant(
        participantId: 'remote-2',
        name: 'Bob',
        isLocal: false,
        isCameraEnabled: false,
        isMicrophoneEnabled: true,
      ),
    ]);

    print('✅ DEMO MODE - Connected with 2 remote users');
  }

  @override
  Future<void> disconnect() async {
    if (demoMode) {
      _connectionStateController.add(false);
      print('🔴 Demo disconnected');
      return;
    }
    _room?.removeListener(_onRoomEvent);
    await _room?.disconnect();
    _room = null;
    _localParticipant = null;
    _connectionStateController.add(false);
  }

  @override
  Future<void> toggleMicrophone() async {
    print('🎤 Toggle Mic - Before: $_isMicOn');

    if (demoMode) {
      _isMicOn = !_isMicOn;
      _emitDemoLocalParticipant();
      print('🎤 Toggle Mic - After: $_isMicOn');
      return;
    }

    if (_localParticipant != null) {
      _isMicOn = !_isMicOn;
      await _localParticipant!.setMicrophoneEnabled(_isMicOn);
      _emitLocalParticipant();
    }
  }

  @override
  Future<void> toggleCamera() async {
    print('📹 Toggle Camera - Before: $_isCameraOn');

    if (demoMode) {
      _isCameraOn = !_isCameraOn;
      _emitDemoLocalParticipant();
      print('📹 Toggle Camera - After: $_isCameraOn');
      return;
    }

    if (_localParticipant != null) {
      _isCameraOn = !_isCameraOn;
      await _localParticipant!.setCameraEnabled(_isCameraOn);
      _emitLocalParticipant();
    }
  }

  void _emitDemoLocalParticipant() {
    _localParticipantController.add(CallParticipant(
      participantId: 'local-demo',
      name: _userName,
      isLocal: true,
      isCameraEnabled: _isCameraOn,
      isMicrophoneEnabled: _isMicOn,
    ));
  }

  void _onRoomEvent() {
    _emitLocalParticipant();
    _emitRemoteParticipants();
  }

  void _emitLocalParticipant() {
    if (_localParticipant == null) return;
    _localParticipantController.add(CallParticipant(
      participantId: _localParticipant!.identity,
      name: _userName,
      isLocal: true,
      isCameraEnabled: _localParticipant!.isCameraEnabled(),
      isMicrophoneEnabled: _localParticipant!.isMicrophoneEnabled(),
    ));
  }

  void _emitRemoteParticipants() {
    if (_room == null) return;
    final participants = _room!.remoteParticipants.values.map((p) {
      return CallParticipant(
        participantId: p.identity,
        name: p.name ?? 'Remote',
        isLocal: false,
        isCameraEnabled: p.isCameraEnabled(),
        isMicrophoneEnabled: p.isMicrophoneEnabled(),
      );
    }).toList();
    _remoteParticipantsController.add(participants);
  }

  void dispose() {
    _room?.removeListener(_onRoomEvent);
    _localParticipantController.close();
    _remoteParticipantsController.close();
    _connectionStateController.close();
    _room?.disconnect();
  }
}