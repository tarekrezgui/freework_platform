import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late AnimationController _slideCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  final ScrollController _scrollCtrl = ScrollController();
  bool _showAppBar = false;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _slideCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOutCubic));
    _fadeCtrl.forward();
    Future.delayed(const Duration(milliseconds: 300), () => _slideCtrl.forward());
    _scrollCtrl.addListener(() {
      final show = _scrollCtrl.offset > 100;
      if (show != _showAppBar) setState(() => _showAppBar = show);
    });
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _slideCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _showAppBar
          ? AppBar(
              backgroundColor: const Color(0xFF0A1128).withOpacity(0.95),
              elevation: 0,
              title: const Text('FreeWork',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/login'),
                    child: const Text('Connexion', style: TextStyle(color: Colors.white70))),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: ElevatedButton(
                      onPressed: () => Navigator.pushNamed(context, '/register'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E88E5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                      child: const Text('Inscription', style: TextStyle(color: Colors.white, fontSize: 13))),
                ),
              ])
          : null,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A1128),
              Color(0xFF1B2845),
              Color(0xFF1A237E),
              Color(0xFF0D47A1),
            ],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: SingleChildScrollView(
          controller: _scrollCtrl,
          child: Column(children: [
            _heroSection(),
            _whyUsSection(),
            _categoriesSection(),
            _freelancersSection(),
            _howItWorksSection(),
            _abonnementSection(),
            _callToAction(),
            _securitySection(),
            _footer(),
          ]),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // 🎯 1. HERO
  // ═══════════════════════════════════════════════
  Widget _heroSection() {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 100, 24, 40),
          child: Column(children: [
            // Logo animé
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 1500),
              curve: Curves.elasticOut,
              builder: (context, value, child) => Transform.scale(
                scale: value,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                        colors: [Color(0xFF1E88E5), Color(0xFF1565C0)]),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF1E88E5).withOpacity(0.4),
                          blurRadius: 30, spreadRadius: 5),
                    ],
                  ),
                  child: const Icon(Icons.work_rounded, size: 60, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('FreeWork',
                style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900,
                    color: Colors.white, letterSpacing: 3)),
            const SizedBox(height: 16),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFF64B5F6), Color(0xFFBBDEFB)],
              ).createShader(bounds),
              child: const Text(
                'Trouvez les meilleurs freelancers\nen Algérie 🇩🇿',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700,
                    color: Colors.white, height: 1.4),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Publiez vos projets بسهولة ou travaillez en freelance\navec des clients fiables.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.white.withOpacity(0.7), height: 1.5),
            ),
            const SizedBox(height: 40),
            // Boutons principaux
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _heroButton('Se connecter', Icons.login_rounded, false,
                  () => Navigator.pushNamed(context, '/login')),
              const SizedBox(width: 16),
              _heroButton('Créer un compte', Icons.person_add_rounded, true,
                  () => Navigator.pushNamed(context, '/register')),
            ]),
            const SizedBox(height: 32),
            TextButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/freelancers'),
              icon: const Icon(Icons.people_rounded, color: Colors.white70),
              label: const Text('Voir Freelancers', style: TextStyle(color: Colors.white70, fontSize: 15)),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/abonnement'),
              icon: const Icon(Icons.card_membership_rounded, color: Colors.white70),
              label: const Text('Voir Abonnements disponibles',
                  style: TextStyle(color: Colors.white70, fontSize: 15)),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _heroButton(String label, IconData icon, bool filled, VoidCallback onTap) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutBack,
      builder: (context, value, child) => Transform.scale(
        scale: value,
        child: filled
            ? ElevatedButton.icon(
                onPressed: onTap, icon: Icon(icon, size: 18),
                label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E88E5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 8,
                    shadowColor: const Color(0xFF1E88E5).withOpacity(0.4)))
            : OutlinedButton.icon(
                onPressed: onTap, icon: Icon(icon, size: 18),
                label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(color: Colors.white.withOpacity(0.5), width: 1.5),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // 🚀 2. POURQUOI NOUS
  // ═══════════════════════════════════════════════
  Widget _whyUsSection() {
    return _FadeInSection(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white.withOpacity(0.06),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Column(children: [
          const Text('Pourquoi FreeWork ?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 20),
          _feature(Icons.flag_rounded, 'Plateforme 100% Algérienne',
              'Conçue pour le marché local', const Color(0xFF4CAF50)),
          _feature(Icons.verified_user_rounded, 'Freelancers vérifiés',
              'Profils contrôlés et évalués', const Color(0xFF2196F3)),
          _feature(Icons.security_rounded, 'Paiement sécurisé',
              'Transactions protégées', const Color(0xFFFF9800)),
          _feature(Icons.headset_mic_rounded, 'Support rapide',
              'Assistance en temps réel', const Color(0xFF9C27B0)),
        ]),
      ),
    );
  }

  Widget _feature(IconData icon, String title, String sub, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
          const SizedBox(height: 2),
          Text(sub, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
        ])),
        Icon(Icons.check_circle, color: color, size: 20),
      ]),
    );
  }

  // ═══════════════════════════════════════════════
  // 🏷️ 3. CATÉGORIES (SPÉCIALITÉS)
  // ═══════════════════════════════════════════════
  Widget _categoriesSection() {
    return _FadeInSection(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(children: [
          const Text('Nos Catégories',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          Text('Des experts dans chaque domaine',
              style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14)),
          const SizedBox(height: 24),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _categoryCard(Icons.code_rounded, 'Développement\nWeb', const Color(0xFF1E88E5), '120+ freelancers'),
              _categoryCard(Icons.phone_android_rounded, 'Développement\nMobile', const Color(0xFF00ACC1), '85+ freelancers'),
              _categoryCard(Icons.palette_rounded, 'Design\nGraphique', const Color(0xFFE91E63), '95+ freelancers'),
              _categoryCard(Icons.trending_up_rounded, 'Marketing\nDigital', const Color(0xFF4CAF50), '70+ freelancers'),
              _categoryCard(Icons.edit_note_rounded, 'Rédaction &\nTraduction', const Color(0xFFFF9800), '60+ freelancers'),
              _categoryCard(Icons.storage_rounded, 'Data Science\n& DevOps', const Color(0xFF7C4DFF), '45+ freelancers'),
              _categoryCard(Icons.videocam_rounded, 'Vidéo &\nMontage', const Color(0xFFFF5252), '50+ freelancers'),
              _categoryCard(Icons.campaign_rounded, 'Community\nManagement', const Color(0xFF26A69A), '40+ freelancers'),
            ],
          ),
        ]),
      ),
    );
  }

  Widget _categoryCard(IconData icon, String title, Color color, String count) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 22),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600,
                fontSize: 12, height: 1.3)),
            const SizedBox(height: 2),
            Text(count, style: TextStyle(color: color.withOpacity(0.8), fontSize: 10, fontWeight: FontWeight.w500)),
          ]),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // 👨‍💻 4. FREELANCERS DISPONIBLES
  // ═══════════════════════════════════════════════
  Widget _freelancersSection() {
    return _FadeInSection(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const Text('Freelancers disponibles',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          Text('Découvrez des profils professionnels',
              style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14)),
          const SizedBox(height: 24),
          Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [
            _domainChip('💻', 'Dev Web & Mobile', const Color(0xFF1E88E5)),
            _domainChip('🎨', 'Design graphique', const Color(0xFFE91E63)),
            _domainChip('📈', 'Marketing digital', const Color(0xFF4CAF50)),
            _domainChip('✍️', 'Rédaction', const Color(0xFFFF9800)),
            _domainChip('📊', 'Data Science', const Color(0xFF7C4DFF)),
            _domainChip('🎬', 'Vidéo & Montage', const Color(0xFFFF5252)),
          ]),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity, height: 48,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/freelancers'),
              icon: const Icon(Icons.people_rounded),
              label: const Text('Explorer les freelancers', style: TextStyle(fontSize: 15)),
              style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF64B5F6),
                  side: const BorderSide(color: Color(0xFF64B5F6), width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _domainChip(String emoji, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: color.withOpacity(0.12),
          border: Border.all(color: color.withOpacity(0.3))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
      ]),
    );
  }

  // ═══════════════════════════════════════════════
  // ⚙️ 5. COMMENT ÇA MARCHE
  // ═══════════════════════════════════════════════
  Widget _howItWorksSection() {
    return _FadeInSection(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [
                const Color(0xFF1E88E5).withOpacity(0.15),
                const Color(0xFF1565C0).withOpacity(0.08),
              ]),
          border: Border.all(color: const Color(0xFF1E88E5).withOpacity(0.2)),
        ),
        child: Column(children: [
          const Text('Comment ça marche ?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 24),
          _step('1', 'Créer un compte', 'Inscrivez-vous en quelques clics', const Color(0xFF42A5F5)),
          _stepLine(),
          _step('2', 'Choisir un abonnement', 'Basic ou Premium selon vos besoins', const Color(0xFF1E88E5)),
          _stepLine(),
          _step('3', 'Commencer à travailler', 'Publiez ou postulez immédiatement', const Color(0xFF1565C0)),
        ]),
      ),
    );
  }

  Widget _step(String num, String title, String sub, Color color) {
    return Row(children: [
      Container(
        width: 44, height: 44,
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [color, color.withOpacity(0.7)]),
            boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 12)]),
        child: Center(child: Text(num,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold))),
      ),
      const SizedBox(width: 16),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
        Text(sub, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
      ])),
    ]);
  }

  Widget _stepLine() {
    return Padding(
      padding: const EdgeInsets.only(left: 21),
      child: Container(width: 2, height: 24, color: Colors.white.withOpacity(0.1)),
    );
  }

  // ═══════════════════════════════════════════════
  // 💳 6. ABONNEMENTS
  // ═══════════════════════════════════════════════
  Widget _abonnementSection() {
    return _FadeInSection(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const Text('Nos Abonnements',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          Text('Choisissez un plan adapté à vos besoins',
              style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14)),
          const SizedBox(height: 24),
          // Basic
          _aboCard('Basic', '300 DA', '/mois', 'Accès limité',
              Icons.star_border_rounded, const Color(0xFF42A5F5), false),
          const SizedBox(height: 16),
          // Premium
          _aboCard('Premium', '500 DA', '/mois', 'Accès complet + avantages',
              Icons.star_rounded, const Color(0xFFFFB300), true),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity, height: 48,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/abonnement'),
              icon: const Icon(Icons.card_membership_rounded),
              label: const Text('Voir les offres', style: TextStyle(fontSize: 15)),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF8F00), foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _aboCard(String name, String price, String period, String desc,
      IconData icon, Color color, bool popular) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: popular ? color.withOpacity(0.12) : Colors.white.withOpacity(0.06),
        border: Border.all(color: popular ? color.withOpacity(0.4) : Colors.white.withOpacity(0.1)),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12), color: color.withOpacity(0.2)),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            if (popular) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
                child: const Text('Populaire', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold))),
            ],
          ]),
          Text(desc, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
        ])),
        Text(price, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
      ]),
    );
  }

  // ═══════════════════════════════════════════════
  // 📢 7. CALL TO ACTION
  // ═══════════════════════════════════════════════
  Widget _callToAction() {
    return _FadeInSection(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF1565C0), Color(0xFF0D47A1)]),
          boxShadow: [BoxShadow(
              color: const Color(0xFF1565C0).withOpacity(0.3),
              blurRadius: 20, offset: const Offset(0, 10))],
        ),
        child: Column(children: [
          const Icon(Icons.rocket_launch_rounded, size: 48, color: Colors.white),
          const SizedBox(height: 16),
          const Text('Prêt à commencer\nvotre projet ?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white, height: 1.3)),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity, height: 50,
            child: ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/register'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white, foregroundColor: const Color(0xFF1565C0),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              child: const Text('Créer un compte', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/login'),
            child: const Text('Déjà un compte ? Se connecter',
                style: TextStyle(color: Colors.white70, fontSize: 14))),
        ]),
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // 🔒 8. SÉCURITÉ
  // ═══════════════════════════════════════════════
  Widget _securitySection() {
    return _FadeInSection(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          _securityItem(Icons.lock_rounded, 'Protection\ndes données'),
          _securityItem(Icons.star_rounded, 'Système\nd\'évaluation'),
          _securityItem(Icons.headset_mic_rounded, 'Support\nclient'),
        ]),
      ),
    );
  }

  Widget _securityItem(IconData icon, String label) {
    return Column(children: [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.06),
            border: Border.all(color: Colors.white.withOpacity(0.1))),
        child: Icon(icon, color: const Color(0xFF64B5F6), size: 26),
      ),
      const SizedBox(height: 8),
      Text(label, textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11, height: 1.3)),
    ]);
  }

  // ═══════════════════════════════════════════════
  // 🔻 9. FOOTER
  // ═══════════════════════════════════════════════
  Widget _footer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08)))),
      child: Column(children: [
        const Text('FreeWork',
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2)),
        const SizedBox(height: 12),
        Wrap(spacing: 16, children: [
          TextButton(onPressed: () {},
              child: Text('À propos', style: TextStyle(color: Colors.white.withOpacity(0.5)))),
          TextButton(onPressed: () {},
              child: Text('Contact', style: TextStyle(color: Colors.white.withOpacity(0.5)))),
          TextButton(onPressed: () {},
              child: Text('Conditions', style: TextStyle(color: Colors.white.withOpacity(0.5)))),
        ]),
        const SizedBox(height: 12),
        Text('© 2026 FreeWork - Tous droits réservés',
            style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 11)),
        const SizedBox(height: 20),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════
// WIDGET: Animation fade-in عند الظهور
// ═══════════════════════════════════════════════
class _FadeInSection extends StatefulWidget {
  final Widget child;
  const _FadeInSection({required this.child});
  @override
  State<_FadeInSection> createState() => _FadeInSectionState();
}

class _FadeInSectionState extends State<_FadeInSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) _ctrl.forward();
      });
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
            .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic)),
        child: widget.child,
      ),
    );
  }
}