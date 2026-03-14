import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// Importation de la sidebar
import '../components/manager_sidebar.dart';  

class DeliveryAssignmentView extends StatefulWidget {
  const DeliveryAssignmentView({super.key});

  @override
  State<DeliveryAssignmentView> createState() => _DeliveryAssignmentViewState();
}

class _DeliveryAssignmentViewState extends State<DeliveryAssignmentView> {
  String? _selectedOrderId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FE),
      body: Row(
        children: [
          // 1. Sidebar fixe à gauche
          const ManagerSidebar(currentRoute: '/manager_assignments'),

          // 2. Zone de travail (Divisée en deux colonnes)
          Expanded(
            child: Row(
              children: [
                // COLONNE GAUCHE : Commandes en attente
                Expanded(
                  flex: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(right: BorderSide(color: Colors.grey[200]!)),
                    ),
                    child: _buildPendingOrdersList(),
                  ),
                ),
                
                // COLONNE DROITE : Livreurs disponibles
                Expanded(
                  flex: 1,
                  child: _buildAvailableDriversList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- LISTE DES COMMANDES EN ATTENTE ---
  Widget _buildPendingOrdersList() {
    return Column(
      children: [
        _buildSectionHeader("Commandes à assigner", Icons.pending_actions, Colors.orange),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('orders')
                .where('status', isEqualTo: 'en attente')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return _buildEmptyState("Aucune commande en attente");

              return ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: snapshot.data!.docs.length,
                itemBuilder: (context, index) {
                  var orderDoc = snapshot.data!.docs[index];
                  var order = orderDoc.data() as Map<String, dynamic>;
                  bool isSelected = _selectedOrderId == orderDoc.id;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () => setState(() => _selectedOrderId = orderDoc.id),
                      borderRadius: BorderRadius.circular(15),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFFF6600).withOpacity(0.08) : Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: isSelected ? const Color(0xFFFF6600) : Colors.transparent, 
                            width: 2
                          ),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: isSelected ? const Color(0xFFFF6600) : Colors.grey[100],
                              child: Icon(Icons.shopping_bag, color: isSelected ? Colors.white : Colors.grey),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Commande #${orderDoc.id.substring(0, 6)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  Text("${order['prix'] ?? 0} CFA • ${order['client_nom'] ?? 'Client inconnu'}", style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                                ],
                              ),
                            ),
                            if (isSelected) const Icon(Icons.check_circle, color: Color(0xFFFF6600)),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // --- LISTE DES LIVREURS ---
  Widget _buildAvailableDriversList() {
    return Column(
      children: [
        _buildSectionHeader("Livreurs Wissbuy", Icons.delivery_dining, Colors.blue),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .where('role', isEqualTo: 'livreur')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return _buildEmptyState("Aucun livreur trouvé");

              return ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: snapshot.data!.docs.length,
                itemBuilder: (context, index) {
                  var driverDoc = snapshot.data!.docs[index];
                  var driver = driverDoc.data() as Map<String, dynamic>;
                  List activeOrders = driver['active_orders'] ?? [];
                  int count = activeOrders.length;
                  bool isFull = count >= 3;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)],
                    ),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Badge(
                        label: Text(count.toString()),
                        backgroundColor: isFull ? Colors.red : Colors.green,
                        child: CircleAvatar(
                          backgroundImage: driver['photo_url'] != null ? NetworkImage(driver['photo_url']) : null,
                          child: driver['photo_url'] == null ? const Icon(Icons.person) : null,
                        ),
                      ),
                      title: Text(driver['nom'] ?? "Livreur", style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(isFull ? "Saturé (Charge max)" : "Disponible pour livraison", style: TextStyle(color: isFull ? Colors.red : Colors.green)),
                      trailing: ElevatedButton(
                        onPressed: (_selectedOrderId != null && !isFull) 
                          ? () => _assignOrder(driverDoc.id, activeOrders) 
                          : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF6600),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey[200],
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text("Assigner"),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // --- LOGIQUE D'ASSIGNATION ---
  Future<void> _assignOrder(String driverId, List currentOrders) async {
    if (_selectedOrderId == null) return;

    try {
      await FirebaseFirestore.instance.collection('orders').doc(_selectedOrderId).update({
        'status': 'en transit',
        'livreur_id': driverId,
        'assigned_at': FieldValue.serverTimestamp(),
      });

      await FirebaseFirestore.instance.collection('users').doc(driverId).update({
        'active_orders': FieldValue.arrayUnion([_selectedOrderId]),
      });

      setState(() => _selectedOrderId = null);
      if (mounted) _showSnackBar("Livraison lancée !", Colors.green);
    } catch (e) {
      _showSnackBar("Erreur technique lors de l'assignation", Colors.red);
    }
  }

  // --- UI HELPERS ---
  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 25),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey[100]!)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 15),
          Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1B2559))),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 50, color: Colors.grey[300]),
          const SizedBox(height: 10),
          Text(msg, style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg), 
        backgroundColor: color, 
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
      )
    );
  }
}