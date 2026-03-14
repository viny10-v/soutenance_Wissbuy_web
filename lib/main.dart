import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

// --- Importations des Contrôleurs ---
import 'controllers/auth_controller.dart';

// --- Importations des Vues (Login) ---
import 'views/login_view.dart';

// --- Importations des Vues ADMIN ---
import 'views/admin/admin_dashboard_view.dart';
import 'views/admin/users_management_view.dart'; 
import 'views/admin/delivery_guys_view.dart';    
import 'views/admin/settings_view.dart';         

// --- Importations des Vues MANAGER (Nouveau) ---
import 'views/manager/manager_dashboard_view.dart';
import 'views/manager/live_tracking_map_view.dart';
import 'views/manager/inventory_management_view.dart';
import 'views/manager/delivery_assignment_view.dart';
import 'views/manager/reports_generator_view.dart';
import 'views/manager/customer_feedback_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configuration Firebase Wissbuy
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyA8KDmIsI-n97n2szYR4a7mNUeVhFWYKhU",
      authDomain: "wissproject-e9271.firebaseapp.com",
      projectId: "wissproject-e9271",
      storageBucket: "wissproject-e9271.firebasestorage.app",
      messagingSenderId: "485679490427",
      appId: "1:485679490427:web:f67cbb0580a4128062c9de",
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
      ],
      child: const WissbuyAdminApp(),
    ),
  );
}

class WissbuyAdminApp extends StatelessWidget {
  const WissbuyAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wissbuy Admin - Suivi Intelligent',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF6600),
          primary: const Color(0xFFFF6600),
          secondary: Colors.black,
          surface: Colors.white,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),

      // ROUTES : L'annuaire complet de l'application Wissbuy
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginView(),
        
        // --- ROUTES ADMIN ---
        '/dashboard': (context) => const AdminDashboardView(),
        '/users_management': (context) => const UsersManagementView(), 
        '/delivery_guys': (context) => const DeliveryGuysView(),       
        '/settings': (context) => const SettingsView(),                

        // --- ROUTES MANAGER ---
        '/manager_dashboard': (context) => const ManagerDashboardView(),
        '/manager_map': (context) => const LiveTrackingMapView(),
        '/manager_inventory': (context) => const InventoryManagementView(),
        '/manager_assignments': (context) => const DeliveryAssignmentView(),
        '/manager_reports': (context) => const ReportsGeneratorView(),
        '/manager_feedback': (context) => const CustomerFeedbackView(),
      },
    );
  }
}