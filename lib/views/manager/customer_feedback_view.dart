import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
// Importation de la sidebar
import '../components/manager_sidebar.dart'; 

class CustomerFeedbackView extends StatelessWidget {
  const CustomerFeedbackView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FE),
      body: Row(
        children: [
          // 1. Sidebar fixe à gauche
          const ManagerSidebar(currentRoute: '/manager_feedback'),

          // 2. Contenu principal
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(35),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 30),
                  _buildSatisfactionOverview(),
                  const SizedBox(height: 40),
                  const Row(
                    children: [
                      Icon(Icons.history_rounded, color: Color(0xFF1B2559)),
                      SizedBox(width: 10),
                      Text(
                        "Plaintes et Avis Récents",
                        style: TextStyle(
                          fontSize: 22, 
                          fontWeight: FontWeight.bold, 
                          color: Color(0xFF1B2559)
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // On utilise un container avec une hauteur définie ou un shrinkWrap
                  _buildFeedbackList(context),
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
          "Retours Clients", 
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1B2559))
        ),
        Text(
          "Analysez la satisfaction et gérez les réclamations des utilisateurs Wissbuy.",
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      ],
    );
  }

  // --- RÉSUMÉ DE LA SATISFACTION ---
  Widget _buildSatisfactionOverview() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('feedbacks').snapshots(),
      builder: (context, snapshot) {
        double avgRating = 0;
        int totalPlaintes = 0;
        
        if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
          double sum = 0;
          for (var doc in snapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;
            sum += (data['note'] ?? 0).toDouble();
            if (data['type'] == 'plainte' && data['statut'] == 'ouvert') {
              totalPlaintes++;
            }
          }
          avgRating = sum / snapshot.data!.docs.length;
        }

        return Container(
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1B2559), Color(0xFF2B3674)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1B2559).withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              )
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _overviewStat("Note Globale", "${avgRating.toStringAsFixed(1)}/5", Icons.star_rounded, Colors.amber),
              _vDivider(),
              _overviewStat("Plaintes Actives", totalPlaintes.toString(), Icons.warning_amber_rounded, Colors.redAccent),
              _vDivider(),
              _overviewStat("Taux de Réponse", "92%", Icons.bolt_rounded, Colors.greenAccent),
            ],
          ),
        );
      },
    );
  }

  Widget _vDivider() => Container(width: 1, height: 60, color: Colors.white10);

  Widget _overviewStat(String label, String value, IconData icon, Color iconColor) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 35),
        const SizedBox(height: 12),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 14)),
      ],
    );
  }

  // --- LISTE DES FEEDBACKS ---
  Widget _buildFeedbackList(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('feedbacks')
          .orderBy('date', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var feedbackDoc = snapshot.data!.docs[index];
            var feedback = feedbackDoc.data() as Map<String, dynamic>;
            bool isPlainte = feedback['type'] == 'plainte';

            return Container(
              margin: const EdgeInsets.only(bottom: 15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
                border: isPlainte 
                    ? Border.all(color: Colors.red.withOpacity(0.2), width: 1.5) 
                    : null,
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: isPlainte ? Colors.red[50] : const Color(0xFFF4F7FE),
                          child: Icon(
                            isPlainte ? Icons.priority_high_rounded : Icons.face_rounded,
                            color: isPlainte ? Colors.red : const Color(0xFFFF6600),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              feedback['client_nom'] ?? "Utilisateur Anonyme",
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text(
                              isPlainte ? "Réclamation" : "Avis client",
                              style: TextStyle(color: isPlainte ? Colors.red : Colors.green, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        const Spacer(),
                        RatingBarIndicator(
                          rating: (feedback['note'] ?? 0).toDouble(),
                          itemBuilder: (context, index) => const Icon(Icons.star, color: Colors.amber),
                          itemCount: 5,
                          itemSize: 20.0,
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Text(
                      feedback['commentaire'] ?? "Aucun commentaire laissé.",
                      style: const TextStyle(color: Color(0xFF1B2559), fontSize: 15, height: 1.4),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Icon(Icons.shopping_cart_outlined, size: 14, color: Colors.grey),
                        const SizedBox(width: 5),
                        Text(
                          "Commande #${feedback['order_id']?.toString().substring(0, 6).toUpperCase() ?? 'N/A'}",
                          style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        if (isPlainte)
                          ElevatedButton.icon(
                            onPressed: () => _handleResponse(context, feedbackDoc.id),
                            icon: const Icon(Icons.reply_rounded, size: 16),
                            label: const Text("TRAITER LA PLAINTE"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1B2559),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              elevation: 0,
                            ),
                          )
                        else
                          Text(
                            "Reçu le ${feedback['date'] != null ? (feedback['date'] as Timestamp).toDate().toString().substring(0, 10) : ''}",
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 50),
          Icon(Icons.chat_bubble_outline_rounded, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 15),
          const Text("Aucun avis client pour le moment", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  void _handleResponse(BuildContext context, String feedbackId) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Ouverture du chat de support..."), behavior: SnackBarBehavior.floating),
    );
  }
}