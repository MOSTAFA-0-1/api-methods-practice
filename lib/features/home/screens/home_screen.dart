import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:serialization_app/features/gps_points/data/repositories/gps_repository.dart';
import 'package:serialization_app/features/gps_points/presentation/controllers/json_screen_provider.dart';
import 'package:serialization_app/features/gps_points/presentation/controllers/protobuf_screen_provider.dart';
import 'package:serialization_app/features/gps_points/presentation/screens/json_data_screen.dart';
import 'package:serialization_app/features/gps_points/presentation/screens/protobuf_data_screen.dart';

/// Hub that routes to JSON or Protobuf data screens via [pushReplacement].
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openJson(BuildContext context) {
    final repository = context.read<GpsRepository>();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => JsonScreenProvider(repository: repository)..load(),
          child: const JsonDataScreen(),
        ),
      ),
    );
  }

  void _openProtobuf(BuildContext context) {
    final repository = context.read<GpsRepository>();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider(
          create: (_) =>
              ProtobufScreenProvider(repository: repository)..load(),
          child: const ProtobufDataScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'GPS Serialization Lab',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Compare loading and performance of GPS batch payloads over '
                'JSON versus Protocol Buffers. Each screen fires a single '
                'HTTP request on open.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 32),
              _FormatCard(
                title: 'JSON Data',
                description:
                    'UTF-8 JSON decode path with map visualization and payload metrics.',
                accent: const Color(0xFF2E7D32),
                icon: Icons.data_object,
                onTap: () => _openJson(context),
              ),
              const SizedBox(height: 16),
              _FormatCard(
                title: 'Protobuf Data',
                description:
                    'Binary Protocol Buffer path using generated GpsTrack messages.',
                accent: const Color(0xFF1565C0),
                icon: Icons.hub_outlined,
                onTap: () => _openProtobuf(context),
              ),
              const Spacer(),
              Text(
                'Navigation uses pushReplacement so each screen is disposed '
                'for accurate DevTools memory profiling.',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormatCard extends StatelessWidget {
  const _FormatCard({
    required this.title,
    required this.description,
    required this.accent,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String description;
  final Color accent;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: accent.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}
