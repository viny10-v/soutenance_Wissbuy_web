import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminSidebar extends StatelessWidget {
  final String currentRoute;

  const AdminSidebar({super.key, required this.currentRoute});

  // Fonction pour afficher l'alerte de déconnexion
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Color(0xFFFF6600)),
              SizedBox(width: 10),
              Text("Déconnexion"),
            ],
          ),
          content: const Text("Êtes-vous sûr de vouloir quitter la session Wissbuy Admin ?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("ANNULER", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6600),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                if (context.mounted) {
                  Navigator.pushReplacementNamed(context, '/');
                }
              },
              child: const Text("OUI, QUITTER", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      color: Colors.black,
      child: Column(
        children: [
          // LOGO
          Container(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            child: Image.asset(
              'assets/images/logo_wissbuy.png',
              height: 60,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.shopping_cart, color: Color(0xFFFF6600), size: 50),
            ),
          ),
          const Divider(color: Colors.white12, indent: 20, endIndent: 20),
          const SizedBox(height: 20),

          // NAVIGATION
          _buildMenuItem(context, title: "Tableau de bord", icon: Icons.dashboard_rounded, route: '/dashboard'),
          _buildMenuItem(context, title: "Gestion Utilisateurs", icon: Icons.group_add_rounded, route: '/users_management'),
          _buildMenuItem(context, title: "Livreurs Wissbuy", icon: Icons.delivery_dining_rounded, route: '/delivery_guys'),
          _buildMenuItem(context, title: "Paramètres", icon: Icons.settings_suggest_rounded, route: '/settings'),

          const Spacer(),

          // DÉCONNEXION
          _buildMenuItem(
            context,
            title: "Déconnexion",
            icon: Icons.logout_rounded,
            route: '/',
            isLogout: true,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context,
      {required String title,
      required IconData icon,
      required String route,
      bool isLogout = false}) {
    final bool isSelected = currentRoute == route;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: ListTile(
        onTap: () {
          if (isLogout) {
            _showLogoutDialog(context); // Appel de la permission
          } else if (currentRoute != route) {
            Navigator.pushReplacementNamed(context, route);
          }
        },
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: isSelected ? const Color(0xFFFF6600).withOpacity(0.1) : Colors.transparent,
        leading: Icon(
          icon,
          color: isLogout ? Colors.redAccent : (isSelected ? const Color(0xFFFF6600) : Colors.white70),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isLogout ? Colors.redAccent : (isSelected ? const Color(0xFFFF6600) : Colors.white70),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 15,
          ),
        ),
        hoverColor: const Color(0xFFFF6600).withOpacity(0.05),
      ),
    );
  }
}