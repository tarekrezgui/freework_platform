import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _prenomCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _telCtrl = TextEditingController();
  final _adresseCtrl = TextEditingController();
  String _role = 'client';
  bool _obscure = true;
  int _currentStep = 0; // 0 = infos, 1 = type compte

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _nomCtrl.dispose(); _prenomCtrl.dispose();
    _emailCtrl.dispose(); _passCtrl.dispose();
    _telCtrl.dispose(); _adresseCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      nom: _nomCtrl.text.trim(), prenom: _prenomCtrl.text.trim(),
      email: _emailCtrl.text.trim(), motDePasse: _passCtrl.text, role: _role);
    if (ok && mounted) Navigator.pushReplacementNamed(context, '/abonnement');
    else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(auth.error ?? 'Erreur d\'inscription'),
        backgroundColor: Colors.red.shade700, behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity, height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0xFF0A1128), Color(0xFF1B2845), Color(0xFF1A237E)]),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Form(
                  key: _formKey,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    // Retour
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10)),
                          child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20))),
                    ),
                    const SizedBox(height: 16),

                    // Logo
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 1200),
                      curve: Curves.elasticOut,
                      builder: (context, value, child) => Transform.scale(
                        scale: value,
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                                colors: [Color(0xFF1E88E5), Color(0xFF1565C0)]),
                            boxShadow: [BoxShadow(
                              color: const Color(0xFF1E88E5).withOpacity(0.3),
                              blurRadius: 25, spreadRadius: 3)]),
                          child: const Icon(Icons.person_add_rounded, size: 40, color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 20),

                    const Text('Créer un compte',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
                    const SizedBox(height: 8),
                    Text('Rejoignez la communauté FreeWork 🇩🇿',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.6))),
                    const SizedBox(height: 12),

                    // Progress bar
                    _buildProgressBar(),
                    const SizedBox(height: 24),

                    // Formulaire card
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      transitionBuilder: (child, anim) => SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.3, 0), end: Offset.zero).animate(anim),
                        child: FadeTransition(opacity: anim, child: child)),
                      child: _currentStep == 0 ? _step1() : _step2(),
                    ),
                    const SizedBox(height: 24),

                    // Boutons navigation
                    if (_currentStep == 0)
                      SizedBox(height: 54, child: ElevatedButton(
                        onPressed: () {
                          if (_nomCtrl.text.isEmpty || _emailCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: const Text('Remplissez les champs obligatoires *'),
                              backgroundColor: Colors.orange.shade700, behavior: SnackBarBehavior.floating));
                            return;
                          }
                          setState(() => _currentStep = 1);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E88E5), foregroundColor: Colors.white,
                          elevation: 8, shadowColor: const Color(0xFF1E88E5).withOpacity(0.4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                        child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text('Continuer', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                          SizedBox(width: 8), Icon(Icons.arrow_forward_rounded, size: 20)]),
                      ))
                    else
                      Column(children: [
                        Consumer<AuthProvider>(builder: (ctx, auth, _) {
                          return SizedBox(height: 54, child: ElevatedButton(
                            onPressed: auth.isLoading ? null : _register,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E88E5), foregroundColor: Colors.white,
                              elevation: 8, shadowColor: const Color(0xFF1E88E5).withOpacity(0.4),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                            child: auth.isLoading
                                ? const SizedBox(height: 24, width: 24,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                                : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                    Icon(Icons.check_circle_rounded, size: 20),
                                    SizedBox(width: 10),
                                    Text('Créer le compte', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                                  ]),
                          ));
                        }),
                        const SizedBox(height: 12),
                        TextButton.icon(
                          onPressed: () => setState(() => _currentStep = 0),
                          icon: const Icon(Icons.arrow_back_rounded, size: 16),
                          label: const Text('Retour'),
                          style: TextButton.styleFrom(foregroundColor: Colors.white.withOpacity(0.5))),
                      ]),
                    const SizedBox(height: 24),

                    // Lien login
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('Déjà un compte ? ', style: TextStyle(color: Colors.white.withOpacity(0.5))),
                      TextButton(
                        onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                        child: const Text('Se connecter',
                          style: TextStyle(color: Color(0xFF64B5F6), fontWeight: FontWeight.w700))),
                    ]),
                    const SizedBox(height: 20),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ═══ Progress Bar ═══
  Widget _buildProgressBar() {
    return Row(children: [
      Expanded(child: Container(height: 4,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(2),
          color: const Color(0xFF1E88E5)))),
      const SizedBox(width: 8),
      Expanded(child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 4,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(2),
          color: _currentStep >= 1 ? const Color(0xFF1E88E5) : Colors.white.withOpacity(0.1)))),
    ]);
  }

  // ═══ Step 1: Informations ═══
  Widget _step1() {
    return Container(
      key: const ValueKey('step1'),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withOpacity(0.07),
        border: Border.all(color: Colors.white.withOpacity(0.1))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF1E88E5).withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.person_rounded, color: Color(0xFF64B5F6), size: 18)),
          const SizedBox(width: 10),
          const Text('Informations personnelles',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: _field(_nomCtrl, 'Nom *', Icons.person_rounded,
            validator: (v) => v == null || v.isEmpty ? 'Requis' : null)),
          const SizedBox(width: 12),
          Expanded(child: _field(_prenomCtrl, 'Prénom', Icons.person_outline_rounded)),
        ]),
        const SizedBox(height: 16),
        _field(_emailCtrl, 'Email *', Icons.email_rounded,
          keyboard: TextInputType.emailAddress,
          validator: (v) => v == null || !v.contains('@') ? 'Email invalide' : null),
        const SizedBox(height: 16),
        _field(_passCtrl, 'Mot de passe *', Icons.lock_rounded,
          obscure: _obscure,
          suffixIcon: IconButton(
            icon: Icon(_obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
              color: Colors.white.withOpacity(0.4), size: 20),
            onPressed: () => setState(() => _obscure = !_obscure)),
          validator: (v) => v != null && v.length < 6 ? 'Min 6 caractères' : null),
        const SizedBox(height: 16),
        _field(_telCtrl, 'Téléphone', Icons.phone_rounded, keyboard: TextInputType.phone),
        const SizedBox(height: 16),
        _field(_adresseCtrl, 'Adresse', Icons.location_on_rounded),
      ]),
    );
  }

  // ═══ Step 2: Type de compte ═══
  Widget _step2() {
    return Container(
      key: const ValueKey('step2'),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withOpacity(0.07),
        border: Border.all(color: Colors.white.withOpacity(0.1))),
      child: Column(children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF1E88E5).withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.badge_rounded, color: Color(0xFF64B5F6), size: 18)),
          const SizedBox(width: 10),
          const Text('Type de compte',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 24),

        // Client
        _roleCard(
          'Client',
          'Publiez vos projets et trouvez\nles meilleurs freelancers',
          Icons.business_center_rounded,
          'client',
          const Color(0xFF1E88E5),
        ),
        const SizedBox(height: 16),

        // Freelancer
        _roleCard(
          'Freelancer',
          'Postulez aux projets et développez\nvotre activité freelance',
          Icons.code_rounded,
          'freelancer',
          const Color(0xFF4CAF50),
        ),
        const SizedBox(height: 20),

        // Info
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: const Color(0xFF1E88E5).withOpacity(0.1),
            border: Border.all(color: const Color(0xFF1E88E5).withOpacity(0.2))),
          child: Row(children: [
            const Icon(Icons.info_outline_rounded, color: Color(0xFF64B5F6), size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(
              'Après l\'inscription, vous devrez choisir un abonnement pour accéder à la plateforme.',
              style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12, height: 1.4))),
          ]),
        ),
      ]),
    );
  }

  Widget _roleCard(String title, String desc, IconData icon, String value, Color color) {
    final selected = _role == value;
    return GestureDetector(
      onTap: () => setState(() => _role = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: selected ? color.withOpacity(0.12) : Colors.white.withOpacity(0.03),
          border: Border.all(
            color: selected ? color.withOpacity(0.5) : Colors.white.withOpacity(0.08),
            width: selected ? 2 : 1),
          boxShadow: selected
              ? [BoxShadow(color: color.withOpacity(0.15), blurRadius: 15)]
              : null,
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(selected ? 0.2 : 0.1),
              borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 28)),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(color: Colors.white, fontSize: 18,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600)),
            const SizedBox(height: 4),
            Text(desc, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12, height: 1.3)),
          ])),
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 24, height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? color : Colors.transparent,
              border: Border.all(color: selected ? color : Colors.white.withOpacity(0.3), width: 2)),
            child: selected ? const Icon(Icons.check, color: Colors.white, size: 14) : null,
          ),
        ]),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon, {
    TextInputType? keyboard, bool obscure = false,
    Widget? suffixIcon, String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl, keyboardType: keyboard, obscureText: obscure,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13),
        prefixIcon: Icon(icon, color: const Color(0xFF64B5F6), size: 18),
        suffixIcon: suffixIcon,
        filled: true, fillColor: Colors.white.withOpacity(0.05),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1E88E5), width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent)),
      ),
    );
  }
}