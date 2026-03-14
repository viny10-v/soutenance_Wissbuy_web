import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../components/admin_sidebar.dart';
import '../components/user_form_dialog.dart';

class UsersManagementView extends StatefulWidget {
  const UsersManagementView({super.key});

  @override
  State<UsersManagementView> createState() => _UsersManagementViewState();
}

class _UsersManagementViewState extends State<UsersManagementView> {
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FE),
      body: Row(
        children: [
          const AdminSidebar(currentRoute: '/users_management'),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 30),
                  _buildSearchBar(),
                  const SizedBox(height: 20),
                  Expanded(child: _buildUserDataTable()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Annuaire des Utilisateurs", 
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Color(0xFF1B2559))),
            Text("Visualisez et gérez tous les acteurs du système Wissbuy."),
          ],
        ),
        ElevatedButton.icon(
          onPressed: () => _showUserForm(context),
          icon: const Icon(Icons.person_add_alt_1, color: Colors.white),
          label: const Text("NOUVEL UTILISATEUR", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1)),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF6600),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 5,
            shadowColor: const Color(0xFFFF6600).withOpacity(0.4),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
      ),
      child: TextField(
        onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
        decoration: InputDecoration(
          hintText: "Rechercher un nom, un email ou un rôle...",
          prefixIcon: const Icon(Icons.search, color: Color(0xFFFF6600)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget _buildUserDataTable() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text("Erreur système de chargement"));
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

        final users = snapshot.data!.docs.where((doc) {
          var data = doc.data() as Map<String, dynamic>;
          // Sécurisation des chaînes pour la recherche
          String nom = (data['nom'] ?? "").toString().toLowerCase();
          String prenom = (data['prenom'] ?? "").toString().toLowerCase();
          String email = (data['email'] ?? "").toString().toLowerCase();
          String role = (data['role'] ?? "").toString().toLowerCase();
          
          return nom.contains(_searchQuery) || 
                 prenom.contains(_searchQuery) || 
                 email.contains(_searchQuery) || 
                 role.contains(_searchQuery);
        }).toList();

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: DataTable(
              headingRowHeight: 70,
              dataRowHeight: 80,
              horizontalMargin: 30,
              columns: const [
                DataColumn(label: Text("UTILISATEUR", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
                DataColumn(label: Text("CONTACT", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
                DataColumn(label: Text("RÔLE / STATUT", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
                DataColumn(label: Text("ACTIONS", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
              ],
              rows: users.map((doc) {
                var user = doc.data() as Map<String, dynamic>;
                String docId = doc.id;
                String role = (user['role'] ?? 'client').toString().toLowerCase();

                return DataRow(cells: [
                  DataCell(Row(
                    children: [
                      _buildRoleAvatar(role, user['nom']),
                      const SizedBox(width: 15),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("${user['prenom'] ?? ''} ${user['nom'] ?? 'Utilisateur'}", 
                               style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text("ID: ${docId.substring(0, docId.length > 8 ? 8 : docId.length)}...", 
                               style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                        ],
                      ),
                    ],
                  )),
                  DataCell(Text(user['email'] ?? "-")),
                  DataCell(_buildRoleBadge(role)),
                  DataCell(Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_note, color: Colors.blue), 
                        onPressed: () => _showUserForm(context, user: user, docId: docId)
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent), 
                        onPressed: () => _deleteUser(context, docId)
                      ),
                    ],
                  )),
                ]);
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  // AVATAR SÉCURISÉ CONTRE LES VALEURS NULL
  Widget _buildRoleAvatar(String role, String? name) {
    IconData icon = Icons.person;
    Color color = Colors.green;
    
    if (role == 'admin') { icon = Icons.admin_panel_settings; color = Colors.red; }
    else if (role == 'livreur') { icon = Icons.delivery_dining; color = Colors.orange; }

    // Correction de l'erreur : On vérifie si name n'est pas null et n'est pas vide
    String firstLetter = (name != null && name.trim().isNotEmpty) 
        ? name.trim()[0].toUpperCase() 
        : "?";

    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
      child: Center(
        child: Text(
          firstLetter, 
          style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)
        ),
      ),
    );
  }

  // BADGE SÉCURISÉ
  Widget _buildRoleBadge(String? role) {
    String displayRole = (role ?? 'client').toLowerCase();
    Color color = Colors.green;
    
    if (displayRole == 'admin') color = Colors.red;
    else if (displayRole == 'livreur') color = Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        displayRole.toUpperCase(), 
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.5)
      ),
    );
  }

  void _showUserForm(BuildContext context, {Map<String, dynamic>? user, String? docId}) {
    showDialog(context: context, builder: (context) => UserFormDialog(user: user, docId: docId));
  }

  void _deleteUser(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Confirmation de suppression"),
        content: const Text("Voulez-vous vraiment retirer cet utilisateur de Wissbuy ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ANNULER")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await FirebaseFirestore.instance.collection('users').doc(docId).delete();
              if (mounted) Navigator.pop(context);
            }, 
            child: const Text("SUPPRIMER", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}