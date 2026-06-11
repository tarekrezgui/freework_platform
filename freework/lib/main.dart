import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/demande_provider.dart';
import 'providers/freelancer_provider.dart';
import 'providers/proposition_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/abonnement_screen.dart';
import 'screens/client_dashboard.dart';
import 'screens/freelancer_dashboard.dart';
import 'screens/admin_dashboard.dart';
import 'screens/demande_detail_screen.dart';
import 'screens/evaluation_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/specialite_screen.dart';
import 'screens/freelancer_list_screen.dart';

void main() => runApp(const FreeWorkApp());

class FreeWorkApp extends StatelessWidget {
  const FreeWorkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DemandeProvider()),
        ChangeNotifierProvider(create: (_) => FreelancerProvider()),
        ChangeNotifierProvider(create: (_) => PropositionProvider()),
      ],
      child: MaterialApp(
        title: 'FreeWork',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF1565C0),
          useMaterial3: true,
        ),
        home: const _SplashScreen(),
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/':
              return MaterialPageRoute(builder: (_) => const HomeScreen());
            case '/login':
              return MaterialPageRoute(builder: (_) => const LoginScreen());
            case '/register':
              return MaterialPageRoute(builder: (_) => const RegisterScreen());
            case '/abonnement':
              return MaterialPageRoute(builder: (_) => const AbonnementScreen());
            case '/client-dashboard':
              return MaterialPageRoute(builder: (_) => const ClientDashboard());
            case '/freelancer-dashboard':
              return MaterialPageRoute(builder: (_) => const FreelancerDashboard());
            case '/admin-dashboard':
              return MaterialPageRoute(builder: (_) => const AdminDashboard());
            case '/demande-detail':
              final id = settings.arguments as int;
              return MaterialPageRoute(builder: (_) => DemandeDetailScreen(demandeId: id));
            case '/evaluation':
              final id = settings.arguments as int;
              return MaterialPageRoute(builder: (_) => EvaluationScreen(freelancerId: id));
            case '/profile':
              return MaterialPageRoute(builder: (_) => const ProfileScreen());
            case '/specialites':
              return MaterialPageRoute(builder: (_) => const SpecialiteScreen());
            case '/freelancers':
              return MaterialPageRoute(builder: (_) => const FreelancerListScreen());
            default:
              return MaterialPageRoute(builder: (_) => const HomeScreen());
          }
        },
      ),
    );
  }
}

class _SplashScreen extends StatefulWidget {
  const _SplashScreen();
  @override
  State<_SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<_SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuth();
    });
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    try {
      final auth = context.read<AuthProvider>();
      final loggedIn = await auth.tryAutoLogin();
      if (!mounted) return;

      late Widget destination;

      if (loggedIn) {
        if (auth.isAdmin) {
          destination = const AdminDashboard();
        } else if (auth.isClient) {
          destination = const ClientDashboard();
        } else {
          destination = const FreelancerDashboard();
        }
      } else {
        destination = const HomeScreen();
      }

      // استعملي pushReplacement مباشرة بدل Named route
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => destination),
      );
    } catch (e) {
      // أي خطأ → روحي للـ Home
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.work_outline, size: 80, color: Color(0xFF1565C0)),
            SizedBox(height: 16),
            Text('FreeWork',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold,
                color: Color(0xFF1565C0))),
            SizedBox(height: 24),
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Chargement...', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}