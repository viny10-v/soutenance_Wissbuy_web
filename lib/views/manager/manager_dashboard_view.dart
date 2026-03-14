import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import '../components/manager_sidebar.dart';  

class ManagerDashboardView extends StatelessWidget {
  const ManagerDashboardView({super.key});

  // Couleurs de la charte Wissbuy Premium
  static const Color primaryBlue = Color(0xFF1B2559);
  static const Color secondaryOrange = Color(0xFFFF6600);
  static const Color bgColor = Color(0xFFF4F7FE);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Row(
        children: [
          const ManagerSidebar(currentRoute: '/manager_dashboard'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 40),
                  _buildQuickStats(),
                  const SizedBox(height: 40),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: _buildRecentOrdersCard()),
                      const SizedBox(width: 30),
                      Expanded(flex: 1, child: _buildStockAlertsCard()),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- HEADER MODERNE ---
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Tableau de Bord",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 34,
                fontWeight: FontWeight.w800,
                color: primaryBlue,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Bienvenue, voici l'état de Wissbuy aujourd'hui.",
              style: GoogleFonts.plusJakartaSans(
                color: Colors.grey[600],
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        _buildHeaderAction(),
      ],
    );
  }

  Widget _buildHeaderAction() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: const Icon(Icons.notifications_none_rounded, color: primaryBlue),
    );
  }

  // --- STATS AVEC EFFET DE PROFONDEUR ---
  Widget _buildQuickStats() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('orders').snapshots(),
      builder: (context, snapshot) {
        int pending = 0;
        int transit = 0;
        if (snapshot.hasData) {
          pending = snapshot.data!.docs.where((d) => (d.data() as Map)['status'] == 'en attente').length;
          transit = snapshot.data!.docs.where((d) => (d.data() as Map)['status'] == 'en transit').length;
        }

        return Row(
          children: [
            _statCard("Commandes", pending.toString(), Icons.shopping_basket_rounded, Colors.orange, "en attente"),
            const SizedBox(width: 25),
            _statCard("Livraisons", transit.toString(), Icons.local_shipping_rounded, Colors.blue, "en cours"),
            const SizedBox(width: 25),
            _statCard("Alertes", "3", Icons.warning_rounded, Colors.red, "plaintes"),
          ],
        );
      },
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color, String subtitle) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
                  child: Icon(icon, color: color, size: 28),
                ),
                Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 30, fontWeight: FontWeight.w800, color: primaryBlue)),
              ],
            ),
            const SizedBox(height: 20),
            Text(title, style: TextStyle(color: Colors.grey[500], fontSize: 14, fontWeight: FontWeight.w600)),
            Text(subtitle, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  // --- CARTES DE CONTENU STYLE "DASHBOARD PRO" ---
  Widget _buildRecentOrdersCard() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 20)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Commandes Récentes", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryBlue)),
              TextButton(onPressed: () {}, child: const Text("Voir tout", style: TextStyle(color: secondaryOrange))),
            ],
          ),
          const SizedBox(height: 20),
          _buildOrdersTable(),
        ],
      ),
    );
  }

  Widget _buildOrdersTable() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('orders').orderBy('date', descending: true).limit(5).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const LinearProgressIndicator();
        
        return Column(
          children: snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
              decoration: BoxDecoration(
                color: bgColor.withOpacity(0.5),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  CircleAvatar(backgroundColor: Colors.white, child: Text("#${doc.id.substring(0,2)}", style: const TextStyle(fontSize: 10, color: primaryBlue))),
                  const SizedBox(width: 15),
                  Expanded(child: Text(data['client_nom'] ?? "Client", style: const TextStyle(fontWeight: FontWeight.w600))),
                  Text("${data['prix']} CFA", style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 20),
                  _statusChip(data['status'] ?? 'attente'),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildStockAlertsCard() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [primaryBlue, Color(0xFF2B3674)]),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.bolt, color: Colors.yellow),
              SizedBox(width: 10),
              Text("Alertes Stock", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 20),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('products').where('quantite', isLessThan: 5).snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Text("Inventaire optimal ✅", style: TextStyle(color: Colors.white70));
              }
              return Column(
                children: snapshot.data!.docs.map((doc) {
                  final prod = doc.data() as Map<String, dynamic>;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(prod['nom'] ?? 'Produit', style: const TextStyle(color: Colors.white)),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(8)),
                          child: Text("${prod['quantite']}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        )
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String status) {
    Color color = status == 'effectué' ? Colors.green : (status == 'en transit' ? Colors.blue : Colors.orange);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(status, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}