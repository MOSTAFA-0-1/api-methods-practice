import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:serialization_app/core/network/api_handler.dart';
import 'package:serialization_app/features/gps_points/data/datasources/gps_remote_data_source.dart';
import 'package:serialization_app/features/gps_points/data/repositories/gps_repository.dart';
import 'package:serialization_app/features/home/screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SerializationApp());
}

class SerializationApp extends StatelessWidget {
  const SerializationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiHandler>(
          create: (_) => ApiHandler(),
          dispose: (_, api) => api.dispose(),
        ),
        Provider<GpsRepository>(
          create: (context) => GpsRepository(
            remoteDataSource: GpsRemoteDataSource(
              apiHandler: context.read<ApiHandler>(),
            ),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'GPS Serialization Lab',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0D47A1),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(centerTitle: false),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
