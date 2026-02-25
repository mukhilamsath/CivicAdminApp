// lib/ee_dashboard/heatmap_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_heatmap/flutter_map_heatmap.dart';
import 'package:latlong2/latlong.dart';
import '../services/heatmap_service.dart';

class HeatmapDashboard extends StatefulWidget {
  const HeatmapDashboard({super.key});

  @override
  State<HeatmapDashboard> createState() => _HeatmapDashboardState();
}

class _HeatmapDashboardState extends State<HeatmapDashboard> {
  final HeatmapService _heatmapService = HeatmapService();
  List<WeightedLatLng> _heatPoints = [];

  @override
  void initState() {
    super.initState();
    _generateHeatmap();
  }

  Future<void> _generateHeatmap() async {
    final points = await _heatmapService.getComplaintPoints();

    setState(() {
      _heatPoints = points
          .map((p) => WeightedLatLng(p, 20.0))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Proactive Maintenance Heatmap"),
        backgroundColor: Colors.deepPurple,
      ),
      body: FlutterMap(
        options: MapOptions(
          center: LatLng(11.0168, 76.9558), // Peelamedu
          zoom: 14,
        ),
        children: [
          /// OpenStreetMap Tiles
          TileLayer(
            urlTemplate:
            "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
            userAgentPackageName: 'com.example.civic_admin_app',
          ),

          /// Heatmap Layer
          HeatMapLayer(
            heatMapDataSource: InMemoryHeatMapDataSource(
              data: _heatPoints,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.redAccent,
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content:
              Text("Flagging High-Density Complaint Wards for Review"),
            ),
          );
        },
        label: const Text("Flag Hotspots"),
        icon: const Icon(Icons.warning_amber_rounded),
      ),
    );
  }
}