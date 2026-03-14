import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AuthController extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<void> login(String email, String password, BuildContext context) async {
    final String cleanEmail = email.trim();

    if (cleanEmail.isEmpty || password.isEmpty) {
      _showError(context, "Veuillez remplir tous les champs");
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      // 1. Tentative de connexion via Firebase Auth
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: cleanEmail, 
        password: password,
      );

      // 2. Récupération du document utilisateur pour vérifier le rôle
      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      if (userDoc.exists) {
        // On récupère le rôle et on le passe en majuscules pour correspondre à ta DB
        String role = (userDoc.get('role') ?? "").toString().toUpperCase();

        if (context.mounted) {
          if (role == 'ADMIN') {
            // Direction le Dashboard Administrateur
            Navigator.pushReplacementNamed(context, '/dashboard');
          } 
          else if (role == 'MANAGER') {
            // Direction le Dashboard Manager
            Navigator.pushReplacementNamed(context, '/manager_dashboard');
          } 
          else {
            // Rôle inconnu ou non autorisé (ex: client/livreur essayant de se connecter ici)
            await _auth.signOut();
            _showError(context, "Accès refusé : Rôle non autorisé sur cette plateforme.");
          }
        }
      } else {
        await _auth.signOut();
        if (context.mounted) _showError(context, "Erreur : Profil utilisateur introuvable.");
      }

    } on FirebaseAuthException catch (e) {
      String message = "Une erreur est survenue";
      if (e.code == 'user-not-found') message = "Utilisateur non trouvé";
      else if (e.code == 'wrong-password') message = "Mot de passe incorrect";
      else if (e.code == 'invalid-email') message = "Format d'email invalide";
      else if (e.code == 'user-disabled') message = "Ce compte a été désactivé";
      
      if (context.mounted) _showError(context, message);
    } catch (e) {
      if (context.mounted) _showError(context, "Erreur système : ${e.toString()}");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message), 
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // Optionnel : Fonction de déconnexion globale
  Future<void> logout(BuildContext context) async {
    await _auth.signOut();
    if (context.mounted) {
      Navigator.pushReplacementNamed(context, '/');
    }
  }
}