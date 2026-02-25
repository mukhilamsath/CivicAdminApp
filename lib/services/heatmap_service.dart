// lib/services/heatmap_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

class HeatmapService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<LatLng>> getComplaintPoints() async {
    final snapshot = await _db.collection('complaints').get();

    print("Documents found: ${snapshot.docs.length}");

    return snapshot.docs.map((doc) {
      final data = doc.data();

      print("Lat: ${data['latitude']} Lng: ${data['longitude']}");

      return LatLng(
        (data['latitude'] ?? 11.0168).toDouble(),
        (data['longitude'] ?? 76.9558).toDouble(),
      );
    }).toList();
  }
}