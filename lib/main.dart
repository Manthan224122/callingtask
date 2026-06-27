import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/presentation/bloc/video_call_bloc.dart';
import 'features/presentation/pages/join_screen.dart';
import 'features/video_call/data/repositories/video_call_repository_impl.dart';
import 'features/video_call/domain/usecases/connect_to_room.dart';
import 'features/video_call/domain/usecases/disconnect_from_room.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = VideoCallRepositoryImpl();

  runApp(MyApp(repository: repository));
}

class MyApp extends StatelessWidget {
  final VideoCallRepositoryImpl repository;

  const MyApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VideoCallBloc(
        connectToRoom: ConnectToRoom(repository: repository),
        disconnectFromRoom: DisconnectFromRoom(repository: repository),
        repository: repository,
      ),
      child: MaterialApp(
        title: 'Video Call Task Rishabh',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1A73E8)),
          useMaterial3: true,
        ),
        home: const JoinScreen(),
      ),
    );
  }
}