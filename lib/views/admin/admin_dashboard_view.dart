import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../components/admin_sidebar.dart';

class AdminDashboardView extends StatelessWidget {
  const AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FE),
      body: Row(
        children: [
          const AdminSidebar(currentRoute: '/dashboard'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 30),
                  _buildDynamicStatGrid(),
                  const SizedBox(height: 30),
                  _buildMainChart(),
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
        Text(
          "Tableau de bord",
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Color(0xFF1B2559)),
        ),
        Text(
          "Statistiques en temps réel de la plateforme Wissbuy.",
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      ],
    );
  }

  // --- GRILLE DYNAMIQUE CONNECTÉE À FIREBASE ---
  Widget _buildDynamicStatGrid() {
    return LayoutBuilder(builder: (context, constraints) {
      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: constraints.maxWidth > 1200 ? 4 : 2,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        childAspectRatio: 2.5,
        children: [
          // 1. Livraisons Totales (Collection 'orders' ou 'livraisons')
          _streamStatCard(
            title: "Livraisons totales",
            collection: 'livraisons', 
            icon: Icons.local_shipping,
            color: Colors.blue,
          ),
          // 2. Revenus (Somme des prix dans 'livraisons')
          _streamStatCard(
            title: "Revenus (CFA)",
            collection: 'livraisons',
            icon: Icons.payments,
            color: Colors.green,
            isRevenue: true,
          ),
          // 3. Livreurs Actifs (Utilisateurs avec role 'livreur')
          _streamStatCard(
            title: "Livreurs",
            collection: 'users',
            query: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'livreur'),
            icon: Icons.person_pin_circle,
            color: Colors.orange,
          ),
          // 4. Clients Inscrits
          _streamStatCard(
            title: "Clients",
            collection: 'users',
            query: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'client'),
            icon: Icons.group,
            color: Colors.purple,
          ),
        ],
      );
    });
  }

  Widget _streamStatCard({
    required String title, 
    required String collection, 
    required IconData icon, 
    required Color color,
    Query? query,
    bool isRevenue = false,
  }) {
    return StreamBuilder<QuerySnapshot>(
      stream: query?.snapshots() ?? FirebaseFirestore.instance.collection(collection).snapshots(),
      builder: (context, snapshot) {
        String value = "0";
        if (snapshot.hasData) {
          if (isRevenue) {
            // Calculer la somme des revenus
            double total = 0;
            for (var doc in snapshot.data!.docs) {
              total += (doc.data() as Map<String, dynamic>)['prix'] ?? 0;
            }
            value = "${total.toInt()} FCFA";
          } else {
            // Compter simplement le nombre de documents
            value = snapshot.data!.docs.length.toString();
          }
        }

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15)],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(width: 15),
              Flexible(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w600)),
                    Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1B2559))),
                  ],
                ),
              )
            ],
          ),
        );
      },
    );
  }

  // --- GRAPHIQUE (Données statiques pour l'instant car nécessite un agrégat complexe) ---
  Widget _buildMainChart() {
    return Container(
      height: 400,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Flux des livraisons hebdomadaires", 
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1B2559))),
          const SizedBox(height: 50),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.withOpacity(0.1), strokeWidth: 1)),
                titlesData: _buildChartTitles(),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [FlSpot(0, 2), FlSpot(1, 4), FlSpot(2, 3), FlSpot(3, 7), FlSpot(4, 5), FlSpot(5, 8), FlSpot(6, 6)],
                    isCurved: true,
                    color: const Color(0xFFFF6600),
                    barWidth: 6,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(show: true, color: const Color(0xFFFF6600).withOpacity(0.1)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  FlTitlesData _buildChartTitles() {
    return FlTitlesData(
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          getTitlesWidget: (value, meta) {
            const days = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
            if (value >= 0 && value < days.length) {
              return Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(days[value.toInt()], style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}