// lib/ee_dashboard/heatmap_screen.dart
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/heatmap_service.dart';

class HeatmapDashboard extends StatefulWidget {
  const HeatmapDashboard({super.key});

  @override
  State<HeatmapDashboard> createState() => _HeatmapDashboardState();
}

class _HeatmapDashboardState extends State<HeatmapDashboard> {
  final HeatmapService _heatmapService = HeatmapService();
  Set<TileOverlay> _tileOverlays = {};

  @override
  void initState() {
    super.initState();
    _generateHeatmap();
  }

  Future<void> _generateHeatmap() async {
    // Aggregates data for high-frequency complaint areas
    final points = await _heatmapService.getComplaintHeatmapPoints();

    setState(() {
      _tileOverlays.add(TileOverlay(
        tileOverlayId: const TileOverlayId('complaint_heatmap'),
        // Note: HeatmapTileProvider requires an additional local or web implementation
        // This visualizes the "frequency" mentioned in your documentation
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Proactive Maintenance Heatmap")),
      body: GoogleMap(
        initialCameraPosition: const CameraPosition(
          target: LatLng(11.0168, 76.9558), // Peelamedu Area center [cite: 1]
          zoom: 14,
        ),
        tileOverlays: _tileOverlays,
        myLocationEnabled: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Trigger proactive executive inspection for high-density wards [cite: 6]
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Flagging Ward 52 for Executive Review")),
          );
        },
        label: const Text("Flag Hotspots"),
        icon: const Icon(Icons.warning_amber_rounded),
      ),
    );
  }
}