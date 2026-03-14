import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final authController = Provider.of<AuthController>(context);

    return Scaffold(
      body: Row(
        children: [
          // Côté Gauche : Logo et Branding (Orange/Noir)
          Expanded(
            flex: 1,
            child: Container(
              color: const Color(0xFFFF6600), // Orange Wissbuy
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/logo_wissbuy.png', width: 250),
                    const SizedBox(height: 20),
                    const Text(
                      "Plateforme de Suivi Intelligente",
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w300),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Côté Droit : Formulaire (Blanc/Soft)
          Expanded(
            flex: 1,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 80),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Bienvenue", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black)),
                  const Text("Connectez-vous à votre espace Admin", style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 40),
                  
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: "Email Professionnel", border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: "Mot de passe", border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 30),
                  
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black, // Bouton Noir
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: authController.isLoading 
                        ? null 
                        : () => authController.login(_emailController.text, _passwordController.text, context),
                      child: authController.isLoading 
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("SE CONNECTER", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}