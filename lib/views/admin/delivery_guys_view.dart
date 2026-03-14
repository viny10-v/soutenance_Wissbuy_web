import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../components/admin_sidebar.dart';

class DeliveryGuysView extends StatelessWidget {
  const DeliveryGuysView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Row(
        children: [
          const AdminSidebar(currentRoute: '/delivery_guys'),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(30.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 30),
                  Expanded(child: _buildDeliveryGrid()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Livreurs Wissbuy", 
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        Text("Suivi en temps réel des partenaires de livraison."),
      ],
    );
  }

  Widget _buildDeliveryGrid() {
    return StreamBuilder<QuerySnapshot>(
      // FILTRE PRÉCIS : On ne récupère que les livreurs
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'livreur')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text("Erreur de flux"));
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return const Center(child: Text("Aucun livreur enregistré dans le système."));
        }

        return GridView.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 400,
            mainAxisExtent: 200,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
          ),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            var data = docs[index].data() as Map<String, dynamic>;
            return _buildDeliveryCard(data);
          },
        );
      },
    );
  }

  Widget _buildDeliveryCard(Map<String, dynamic> data) {
    // On simule un statut "En ligne" pour le design, tu pourras le lier à Firestore plus tard
    bool isOnline = true; 

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: const Color(0xFFFF6600).withOpacity(0.1),
                child: const Icon(Icons.person, color: Color(0xFFFF6600), size: 30),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("${data['prenom']} ${data['nom']}", 
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    Text(data['phone'] ?? "Pas de numéro", 
                        style: TextStyle(color: Colors.grey[600])),
                  ],
                ),
              ),
              _statusBadge(isOnline),
            ],
          ),
          const Divider(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _infoTile("Commandes", "12"), // À lier à ta collection 'orders'
              _infoTile("Note", "4.8/5"),
              _infoTile("Véhicule", "Moto"),
            ],
          )
        ],
      ),
    );
  }

  Widget _statusBadge(bool online) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: online ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 4, backgroundColor: online ? Colors.green : Colors.grey),
          const SizedBox(width: 5),
          Text(online ? "En ligne" : "Hors ligne", 
              style: TextStyle(color: online ? Colors.green : Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}