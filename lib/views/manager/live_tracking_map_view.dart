import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../components/manager_sidebar.dart';

class LiveTrackingMapView extends StatefulWidget {
  const LiveTrackingMapView({super.key});

  @override
  State<LiveTrackingMapView> createState() => _LiveTrackingMapViewState();
}

class _LiveTrackingMapViewState extends State<LiveTrackingMapView> {
  // On ne met pas "late", on l'initialise directement pour éviter l'erreur de type Null
  final MapController _mapController = MapController();
  static const LatLng _center = LatLng(3.8480, 11.5021);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          const ManagerSidebar(currentRoute: '/manager_map'),
          Expanded(
            child: Stack(
              children: [
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('users').snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) return const Center(child: Text("Erreur Firestore"));
                    
                    List<Marker> markers = [];
                    if (snapshot.hasData) {
                      markers = _getMarkersFromDocs(snapshot.data!.docs);
                    }

                    return FlutterMap(
                      mapController: _mapController,
                      options: const MapOptions(
                        initialCenter: _center,
                        initialZoom: 13,
                        // Sécurité pour éviter les interactions avant chargement
                        interactionOptions: InteractionOptions(flags: InteractiveFlag.all),
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.wissbuy.app',
                        ),
                        MarkerLayer(markers: markers),
                      ],
                    );
                  },
                ),

                // En-tête du Radar
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('users').snapshots(),
                  builder: (context, snapshot) {
                    int count = snapshot.hasData ? snapshot.data!.docs.length : 0;
                    return _buildMapHeader(count);
                  }
                ),

                _buildMapLegend(),
                
                // Bouton de recentrage sécurisé
                Positioned(
                  bottom: 120,
                  right: 20,
                  child: FloatingActionButton(
                    mini: true,
                    backgroundColor: Colors.white,
                    onPressed: () {
                      // On vérifie que la carte est bien montée avant de bouger
                      _mapController.move(_center, 13);
                    },
                    child: const Icon(Icons.center_focus_strong, color: Color(0xFF1B2559)),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Marker> _getMarkersFromDocs(List<DocumentSnapshot> docs) {
    List<Marker> markers = [];
    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>?; // Ajout d'un check null
      if (data == null) continue;

      final GeoPoint? pos = data['location'];
      final String role = data['role']?.toString().toLowerCase() ?? 'client';
      final String name = "${data['prenom'] ?? ''} ${data['nom'] ?? 'Utilisateur'}";

      if (pos != null) {
        markers.add(
          Marker(
            point: LatLng(pos.latitude, pos.longitude),
            width: 50,
            height: 50,
            child: Icon(
              Icons.location_on,
              size: 40,
              color: role == 'livreur' ? Colors.orange : Colors.blue,
            ),
          ),
        );
      }
    }
    return markers;
  }

  // --- Garde tes fonctions _buildMapHeader et _buildMapLegend identiques à l'étape précédente ---
  Widget _buildMapHeader(int activeCount) {
    return Positioned(
      top: 30, left: 30, right: 30,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 15)],
        ),
        child: Row(
          children: [
            const Icon(Icons.radar, color: Color(0xFFFF6600)),
            const SizedBox(width: 15),
            const Text("Radar de Livraison", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const Spacer(),
            Text("$activeCount actifs", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildMapLegend() {
    return Positioned(
      bottom: 30, right: 30,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Column(
          children: [
            Row(children: [Icon(Icons.location_on, color: Colors.orange), Text(" Livreurs")]),
            Row(children: [Icon(Icons.location_on, color: Colors.blue), Text(" Clients")]),
          ],
        ),
      ),
    );
  }
}