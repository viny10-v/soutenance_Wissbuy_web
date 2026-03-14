import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserFormDialog extends StatefulWidget {
  final Map<String, dynamic>? user; // Null si c'est un ajout
  final String? docId;              // Null si c'est un ajout

  const UserFormDialog({super.key, this.user, this.docId});

  @override
  State<UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  
  // Contrôleurs pour les champs de texte
  late TextEditingController _nomController;
  late TextEditingController _prenomController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  String _selectedRole = 'client';

  @override
  void initState() {
    super.initState();
    // Initialisation avec les données existantes si modification
    _nomController = TextEditingController(text: widget.user?['nom'] ?? '');
    _prenomController = TextEditingController(text: widget.user?['prenom'] ?? '');
    _emailController = TextEditingController(text: widget.user?['email'] ?? '');
    _phoneController = TextEditingController(text: widget.user?['phone'] ?? '');
    _selectedRole = widget.user?['role'] ?? 'client';
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveUser() async {
    if (_formKey.currentState!.validate()) {
      final userData = {
        'nom': _nomController.text.trim(),
        'prenom': _prenomController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'role': _selectedRole,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      try {
        if (widget.docId == null) {
          // CREATE : Ajout d'un nouvel utilisateur
          userData['createdAt'] = FieldValue.serverTimestamp();
          await FirebaseFirestore.instance.collection('users').add(userData);
        } else {
          // UPDATE : Mise à jour de l'existant
          await FirebaseFirestore.instance.collection('users').doc(widget.docId).update(userData);
        }
        if (mounted) Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(30),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.docId == null ? "Ajouter un Utilisateur" : "Modifier l'Utilisateur",
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 25),
              
              Row(
                children: [
                  Expanded(child: _buildTextField("Prénom", _prenomController)),
                  const SizedBox(width: 15),
                  Expanded(child: _buildTextField("Nom", _nomController)),
                ],
              ),
              const SizedBox(height: 15),
              _buildTextField("Email Professionnel", _emailController, isEmail: true),
              const SizedBox(height: 15),
              _buildTextField("Téléphone", _phoneController),
              const SizedBox(height: 15),
              
              // SÉLECTEUR DE RÔLE
              const Text("Rôle de l'utilisateur", style: TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _selectedRole,
                decoration: _inputDecoration(""),
                items: ['admin', 'livreur', 'client'].map((role) {
                  return DropdownMenuItem(value: role, child: Text(role.toUpperCase()));
                }).toList(),
                onChanged: (val) => setState(() => _selectedRole = val!),
              ),
              
              const SizedBox(height: 35),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Annuler", style: TextStyle(color: Colors.grey)),
                  ),
                  const SizedBox(width: 15),
                  ElevatedButton(
                    onPressed: _saveUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6600),
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(widget.docId == null ? "Créer" : "Enregistrer", 
                        style: const TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {bool isEmail = false}) {
    return TextFormField(
      controller: controller,
      decoration: _inputDecoration(label),
      validator: (val) => val!.isEmpty ? "Champ requis" : null,
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey[100],
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12), 
        borderSide: const BorderSide(color: Color(0xFFFF6600), width: 1)
      ),
    );
  }
}