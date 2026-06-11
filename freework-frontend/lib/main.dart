import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/welcome_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/discover_page.dart';
import 'screens/home/home_screen.dart';
import 'screens/freelancers/freelancer_list_screen.dart';
import 'screens/demandes/demande_list_screen.dart';
import 'screens/demandes/create_demande_screen.dart';
import 'screens/propositions/my_propositions_screen.dart';
import 'screens/profile/profile_screen.dart';

void main() async {
  // Ensure Flutter binding is initialized for async operations
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FreeworkApp());
}

class FreeworkApp extends StatelessWidget {
  const FreeworkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // Add more providers here if needed
      ],
      child: MaterialApp(
        title: 'FreeWork DZ',
        debugShowCheckedModeBanner: false,
        // Keep your existing theme styling
        theme: ThemeData(
          primaryColor: const Color(0xFF1E3A8A),
          scaffoldBackgroundColor: const Color(0xFFF0F4FF),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            iconTheme: IconThemeData(color: Color(0xFF1E3A8A)),
            titleTextStyle: TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E3A8A),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF1E3A8A), width: 2),
            ),
            labelStyle: const TextStyle(color: Color(0xFF64748B)),
          ),
        ),
        home: const WelcomeScreen(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/discover': (context) => const DiscoverPage(),
          '/home': (context) => const HomeScreen(),
          '/freelancers': (context) => const FreelancerListScreen(),
          '/demandes': (context) => const DemandeListScreen(),
          '/create-demande': (context) => const CreateDemandeScreen(),
          '/my-propositions': (context) => const MyPropositionsScreen(),
          '/profile': (context) => const ProfileScreen(),
        },
      ),
    );
  }
}