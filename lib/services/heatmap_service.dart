// lib/services/heatmap_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class HeatmapService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Fetches complaints to generate heatmap points based on frequency
  Future<Set<WeightedLatLng>> getComplaintHeatmapPoints() async {
    final snapshot = await _db.collection('complaints').get();

    List<LatLng> coords = snapshot.docs.map((doc) {
      final data = doc.data();
      // Use stored lat/lng or map Ward IDs to specific center coordinates
      return LatLng(data['latitude'] ?? 11.0168, data['longitude'] ?? 76.9558);
    }).toList();

    return coords.map((point) => WeightedLatLng(point, weight: 1)).toSet();
  }
}