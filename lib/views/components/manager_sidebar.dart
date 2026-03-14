import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ManagerSidebar extends StatelessWidget {
  final String currentRoute;

  const ManagerSidebar({super.key, required this.currentRoute});

  // Fonction de déconnexion avec confirmation
  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Déconnexion"),
        content: const Text("Voulez-vous vraiment quitter l'espace Manager ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("ANNULER", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6600)),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) Navigator.pushReplacementNamed(context, '/');
            },
            child: const Text("OUI, QUITTER", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      color: const Color(0xFF1B2559), // Bleu nuit pro pour différencier de l'Admin
      child: Column(
        children: [
          // LOGO WISSBUY
          Container(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            child: Image.asset(
              'assets/images/logo_wissbuy.png',
              height: 50,
              errorBuilder: (context, error, stackTrace) => 
                const Icon(Icons.shopping_bag, color: Color(0xFFFF6600), size: 50),
            ),
          ),
          const Divider(color: Colors.white12, indent: 20, endIndent: 20),
          
          // MENU DE NAVIGATION
          Expanded(
            child: ListView(
              children: [
                _menuItem(context, "Dashboard", Icons.grid_view_rounded, '/manager_dashboard'),
                _menuItem(context, "Suivi Temps Réel", Icons.map_rounded, '/manager_map'),
                _menuItem(context, "Gestion Stocks", Icons.inventory_2_rounded, '/manager_inventory'),
                _menuItem(context, "Assignations", Icons.assignment_turned_in_rounded, '/manager_assignments'),
                _menuItem(context, "Rapports PDG", Icons.analytics_rounded, '/manager_reports'),
                _menuItem(context, "Avis & Plaintes", Icons.rate_review_rounded, '/manager_feedback'),
              ],
            ),
          ),

          // BOUTON DECONNEXION
          const Divider(color: Colors.white12),
          ListTile(
            onTap: () => _confirmLogout(context),
            leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            title: const Text("Déconnexion", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _menuItem(BuildContext context, String title, IconData icon, String route) {
    bool isSelected = currentRoute == route;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: ListTile(
        onTap: () {
          if (!isSelected) Navigator.pushReplacementNamed(context, route);
        },
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: isSelected ? const Color(0xFFFF6600) : Colors.transparent,
        leading: Icon(icon, color: isSelected ? Colors.white : Colors.white70),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}