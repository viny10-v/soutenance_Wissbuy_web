import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../components/admin_sidebar.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  String _selectedLanguage = 'Français';
  final _passwordController = TextEditingController();
  final user = FirebaseAuth.instance.currentUser;

  Future<void> _changePassword() async {
    if (_passwordController.text.length < 6) {
      _showMessage("Le mot de passe doit contenir au moins 6 caractères", Colors.orange);
      return;
    }
    try {
      await user!.updatePassword(_passwordController.text);
      _passwordController.clear();
      if (mounted) _showMessage("Sécurité mise à jour avec succès !", Colors.green);
    } catch (e) {
      _showMessage("Session expirée. Reconnectez-vous pour modifier le mot de passe.", Colors.red);
    }
  }

  void _showMessage(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FE),
      body: Row(
        children: [
          const AdminSidebar(currentRoute: '/settings'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProfileHeader(),
                  const SizedBox(height: 40),
                  
                  // Utilisation d'un Grid pour un look Dashboard
                  Wrap(
                    spacing: 25,
                    runSpacing: 25,
                    children: [
                      _buildSettingsCard(
                        width: 450,
                        title: "Préférences Système",
                        subtitle: "Gérez la langue et l'affichage de l'interface",
                        icon: Icons.translate_rounded,
                        child: DropdownButtonFormField<String>(
                          value: _selectedLanguage,
                          decoration: _inputStyle("Langue de l'interface"),
                          items: ['Français', 'English'].map((val) => 
                            DropdownMenuItem(value: val, child: Text(val))).toList(),
                          onChanged: (val) => setState(() => _selectedLanguage = val!),
                        ),
                      ),
                      
                      _buildSettingsCard(
                        width: 450,
                        title: "Sécurité Avancée",
                        subtitle: "Modifiez votre mot de passe administrateur",
                        icon: Icons.shield_moon_outlined,
                        child: Column(
                          children: [
                            TextField(
                              controller: _passwordController,
                              obscureText: true,
                              decoration: _inputStyle("Nouveau mot de passe"),
                            ),
                            const SizedBox(height: 15),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _changePassword,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFF6600),
                                  padding: const EdgeInsets.symmetric(vertical: 20),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: const Text("SÉCURISER LE COMPTE", 
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ),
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

  // --- HEADER DE PROFIL MODERNISÉ ---
  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1B2559), Color(0xFF0B1437)]),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)],
      ),
      child: Row(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 45,
                backgroundColor: Colors.white.withOpacity(0.1),
                child: const Text("AD", style: TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              Positioned(
                bottom: 0, right: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                  child: const Icon(Icons.check, size: 16, color: Colors.white),
                ),
              )
            ],
          ),
          const SizedBox(width: 25),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Espace Administrateur", style: TextStyle(color: Color(0xFFFF6600), fontWeight: FontWeight.bold)),
              Text(user?.email ?? "admin@wissbuy.com", 
                style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
              const Text("Wissbuy Intelligent Tracking System v1.0", style: TextStyle(color: Colors.white60)),
            ],
          ),
        ],
      ),
    );
  }

  // --- CARTES DE PARAMÈTRES ---
  Widget _buildSettingsCard({required double width, required String title, required String subtitle, required IconData icon, required Widget child}) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFFF4F7FE), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: const Color(0xFFFF6600)),
              ),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1B2559))),
                  Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(),
          ),
          child,
        ],
      ),
    );
  }

  InputDecoration _inputStyle(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF4F7FE),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFFF6600), width: 1.5)),
    );
  }
}