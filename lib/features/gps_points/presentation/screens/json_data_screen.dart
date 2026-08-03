import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:serialization_app/features/gps_points/presentation/controllers/json_screen_provider.dart';
import 'package:serialization_app/features/gps_points/presentation/widgets/gps_map_view.dart';
import 'package:serialization_app/features/gps_points/presentation/widgets/performance_insight_card.dart';
import 'package:serialization_app/features/home/screens/home_screen.dart';

/// JSON GPS batch screen — map (top) + performance insights (bottom).
class JsonDataScreen extends StatelessWidget {
  const JsonDataScreen({super.key});

  void _backToHome(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<JsonScreenProvider>().state;

    return Scaffold(
      appBar: AppBar(
        title: const Text('JSON GPS Data'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _backToHome(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 1,
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            state.error!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      )
                    : GpsMapView(
                        points: state.points,
                        accentColor: const Color(0xFF2E7D32),
                      ),
          ),
          Expanded(
            flex: 1,
            child: PerformanceInsightCard(
              formatLabel: 'JSON',
              state: state,
            ),
          ),
        ],
      ),
    );
  }
}
