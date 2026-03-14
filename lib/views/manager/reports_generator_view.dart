import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
// Importation de la sidebar
import '../components/manager_sidebar.dart';  

class ReportsGeneratorView extends StatefulWidget {
  const ReportsGeneratorView({super.key});

  @override
  State<ReportsGeneratorView> createState() => _ReportsGeneratorViewState();
}

class _ReportsGeneratorViewState extends State<ReportsGeneratorView> {
  String _selectedReportType = 'Journalier';
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FE),
      body: Row(
        children: [
          // 1. Sidebar fixe à gauche
          const ManagerSidebar(currentRoute: '/manager_reports'),

          // 2. Contenu principal à droite
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(35),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 30),
                  _buildReportSelector(),
                  const SizedBox(height: 30),
                  _buildSummaryCards(),
                  const SizedBox(height: 30),
                  _buildPerformanceChart(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- ENTÊTE AVEC BOUTON EXPORT ---
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Générateur de Rapports", 
              style: TextStyle(
                fontSize: 32, 
                fontWeight: FontWeight.bold, 
                color: const Color(0xFF1B2559),
                fontFamily: 'Poppins'
              ),
            ),
            const Text(
              "Analyse des performances pour la direction générale de Wissbuy.",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: () => _generatePDFReport(),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1B2559),
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            elevation: 0,
          ),
          icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
          label: const Text(
            "EXPORTER PDF", 
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
          ),
        )
      ],
    );
  }

  // --- SÉLECTEUR DE PÉRIODE ---
  Widget _buildReportSelector() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: ['Journalier', 'Mensuel', 'Annuel'].map((type) {
          bool isSelected = _selectedReportType == type;
          return GestureDetector(
            onTap: () => setState(() => _selectedReportType = type),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFFF6600) : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                type, 
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey[600],
                  fontWeight: FontWeight.bold,
                )
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // --- CARTES DE RÉSUMÉ ---
  Widget _buildSummaryCards() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('orders').snapshots(),
      builder: (context, snapshot) {
        double totalRevenue = 0;
        int totalOrders = 0;
        
        if (snapshot.hasData) {
          totalOrders = snapshot.data!.docs.length;
          for (var doc in snapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;
            totalRevenue += (data['prix'] ?? 0).toDouble();
          }
        }

        return Row(
          children: [
            _reportCard("Revenu Global", "${NumberFormat('#,###').format(totalRevenue)} CFA", Icons.account_balance_wallet, Colors.green),
            const SizedBox(width: 20),
            _reportCard("Total Commandes", totalOrders.toString(), Icons.shopping_cart, Colors.blue),
            const SizedBox(width: 20),
            _reportCard("Score Satisfaction", "4.8/5", Icons.stars_rounded, Colors.orange),
          ],
        );
      },
    );
  }

  Widget _reportCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white, 
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 20),
            Text(title, style: const TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 5),
            Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF1B2559))),
          ],
        ),
      ),
    );
  }

  // --- GRAPHIQUE DE PERFORMANCE ---
  Widget _buildPerformanceChart() {
    return Container(
      height: 450,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Statistiques de Croissance ($_selectedReportType)", 
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B2559))),
              const Icon(Icons.more_horiz, color: Colors.grey),
            ],
          ),
          const SizedBox(height: 50),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 30,
                barTouchData: BarTouchData(enabled: true),
                titlesData: FlTitlesData(show: false), // On simplifie pour le Dashboard
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: false),
                barGroups: [
                  _makeGroupData(0, 15),
                  _makeGroupData(1, 10),
                  _makeGroupData(2, 22),
                  _makeGroupData(3, 28),
                  _makeGroupData(4, 12),
                  _makeGroupData(5, 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _makeGroupData(int x, double y) {
    return BarChartGroupData(
      x: x, 
      barRods: [
        BarChartRodData(
          toY: y, 
          color: const Color(0xFFFF6600), 
          width: 25, 
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 30,
            color: Colors.grey[100],
          ),
        ),
      ],
    );
  }

  void _generatePDFReport() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Préparation du document PDF pour le PDG..."), 
        backgroundColor: Color(0xFF1B2559),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}