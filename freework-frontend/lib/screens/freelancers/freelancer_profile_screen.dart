import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';
import '../../providers/auth_provider.dart';
import '../evaluations/evaluation_screen.dart';
import '../../models/freelancer.dart';
import '../../models/evaluation.dart';

class FreelancerProfileScreen extends StatefulWidget {
  final int id;

  const FreelancerProfileScreen({super.key, required this.id});

  @override
  State<FreelancerProfileScreen> createState() => _FreelancerProfileScreenState();
}

class _FreelancerProfileScreenState extends State<FreelancerProfileScreen> 
    with TickerProviderStateMixin {
  
  // Your exact aesthetic colors from profile screen
  static const Color _bg      = Color(0xFFF0F4FF);
  static const Color _navy    = Color(0xFF1E3A8A);
  static const Color _orange  = Color(0xFFFF6B35);
  static const Color _white   = Color(0xFFFFFFFF);
  static const Color _ink     = Color(0xFF0F172A);
  static const Color _muted   = Color(0xFF64748B);
  static const Color _border  = Color(0xFFE2E8F0);
  
  Freelancer? _freelancer;
  bool _loading = true;
  bool _isFavorite = false;
  String? _error;
  
  // For animations
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    
    _slideAnimation = Tween<double>(begin: 18, end: 0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    
    _load();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    
    try {
      final result = await ApiService.getFreelancer(widget.id);
      if (result['success']) {
        setState(() {
          _freelancer = result['freelancer'];
          _loading = false;
        });
        _animationController.forward();
      } else {
        setState(() {
          _error = result['message'];
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Erreur de connexion: $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: _bg,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(_navy),
                strokeWidth: 2,
              ),
              const SizedBox(height: 16),
              Text(
                'Chargement du profil...',
                style: GoogleFonts.inter(color: _muted, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null || _freelancer == null) {
      return Scaffold(
        backgroundColor: _bg,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: _navy.withOpacity(0.07),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.error_outline,
                    size: 40,
                    color: _navy.withOpacity(0.4),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Freelancer introuvable',
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _error ?? 'Ce profil n\'existe pas ou a été supprimé',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: _muted,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: _navy,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: _navy.withOpacity(0.22),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      'Retour',
                      style: GoogleFonts.inter(
                        color: _white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final freelancer = _freelancer!;
    final nom = freelancer.utilisateur.nom;
    final prenom = freelancer.utilisateur.prenom;
    final fullName = prenom != null && prenom.isNotEmpty ? '$prenom $nom' : nom;
    final email = freelancer.utilisateur.email;
    final note = freelancer.noteMoyenne;
    final totalEvaluations = freelancer.evaluations?.length ?? 0;
    final photo = freelancer.photoUrl;
    final bio = freelancer.bio ?? '';
    final portfolio = freelancer.portfolio ?? '';
    final specs = freelancer.specialites;
    final evals = freelancer.evaluations ?? [];
    final auth = context.read<AuthProvider>();

    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          // Decorative orb
          Positioned(
            top: -60,
            right: -60,
            child: _Orb(color: _navy.withOpacity(0.05), size: 280),
          ),
          Positioned.fill(
            child: CustomPaint(painter: _DotGridPainter()),
          ),

          AnimatedBuilder(
            animation: _animationController,
            builder: (_, __) => Opacity(
              opacity: _fadeAnimation.value,
              child: Transform.translate(
                offset: Offset(0, _slideAnimation.value),
                child: CustomScrollView(
                  slivers: [
                    // App Bar
                    SliverAppBar(
                      expandedHeight: 280,
                      pinned: true,
                      backgroundColor: _bg,
                      elevation: 0,
                      leading: IconButton(
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 17,
                          color: _ink,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      title: Text(
                        'Profil',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                        ),
                      ),
                      centerTitle: false,
                      actions: [
                        IconButton(
                          icon: Icon(
                            _isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: _orange,
                            size: 22,
                          ),
                          onPressed: () {
                            setState(() => _isFavorite = !_isFavorite);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  _isFavorite ? 'Ajouté aux favoris' : 'Retiré des favoris',
                                  style: GoogleFonts.inter(color: _white),
                                ),
                                backgroundColor: _navy,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                      ],
                      flexibleSpace: FlexibleSpaceBar(
                        background: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                _navy.withOpacity(0.03),
                                _orange.withOpacity(0.03),
                              ],
                            ),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                bottom: 30,
                                left: 0,
                                right: 0,
                                child: Column(
                                  children: [
                                    // Avatar
                                    Container(
                                      width: 100,
                                      height: 100,
                                      decoration: BoxDecoration(
                                        color: _white,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: _navy.withOpacity(0.2),
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: _navy.withOpacity(0.1),
                                            blurRadius: 16,
                                            offset: const Offset(0, 6),
                                          ),
                                        ],
                                      ),
                                      child: photo != null && photo.isNotEmpty
                                          ? ClipOval(
                                              child: Image.network(
                                                photo,
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error, stackTrace) {
                                                  return Center(
                                                    child: Text(
                                                      nom.isNotEmpty ? nom[0].toUpperCase() : '?',
                                                      style: GoogleFonts.cormorantGaramond(
                                                        fontSize: 36,
                                                        fontWeight: FontWeight.w700,
                                                        color: _navy,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            )
                                          : Center(
                                              child: Text(
                                                nom.isNotEmpty ? nom[0].toUpperCase() : '?',
                                                style: GoogleFonts.cormorantGaramond(
                                                  fontSize: 36,
                                                  fontWeight: FontWeight.w700,
                                                  color: _navy,
                                                ),
                                              ),
                                            ),
                                    ),
                                    const SizedBox(height: 12),
                                    
                                    // Name
                                    Text(
                                      fullName,
                                      style: GoogleFonts.cormorantGaramond(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w700,
                                        color: _ink,
                                      ),
                                    ),
                                    
                                    const SizedBox(height: 8),
                                    
                                    // Rating
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        ...List.generate(5, (i) {
                                          if (i < note.floor()) {
                                            return Icon(Icons.star_rounded, color: _orange, size: 20);
                                          } else if (i < note) {
                                            return Icon(Icons.star_half_rounded, color: _orange, size: 20);
                                          } else {
                                            return Icon(Icons.star_border_rounded, color: _orange, size: 20);
                                          }
                                        }),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _navy.withOpacity(0.07),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            '$totalEvaluations avis',
                                            style: GoogleFonts.inter(
                                              fontSize: 11,
                                              color: _navy,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Main Content
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 110),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          // Quick Stats
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
                            decoration: BoxDecoration(
                              color: _white,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: _border, width: 1.5),
                              boxShadow: [
                                BoxShadow(
                                  color: _navy.withOpacity(0.05),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _StatItem(
                                  value: '${specs.length}',
                                  label: 'Spécialités',
                                  icon: Icons.work_outline_rounded,
                                  navy: _navy,
                                  ink: _ink,
                                  muted: _muted,
                                ),
                                Container(width: 1, height: 36, color: _border),
                                _StatItem(
                                  value: note.toStringAsFixed(1),
                                  label: 'Note',
                                  icon: Icons.star_rounded,
                                  navy: _navy,
                                  ink: _ink,
                                  muted: _muted,
                                ),
                                Container(width: 1, height: 36, color: _border),
                                _StatItem(
                                  value: '$totalEvaluations',
                                  label: 'Avis',
                                  icon: Icons.chat_bubble_outline_rounded,
                                  navy: _navy,
                                  ink: _ink,
                                  muted: _muted,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Contact Card
                          Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: _white,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: _border, width: 1.5),
                              boxShadow: [
                                BoxShadow(
                                  color: _navy.withOpacity(0.05),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: _navy.withOpacity(0.07),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.email_outlined,
                                        color: _navy,
                                        size: 15,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'Contact',
                                      style: GoogleFonts.inter(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: _ink,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Icon(Icons.email_outlined, size: 14, color: _muted),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        email,
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          color: _ink,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Fonctionnalité à venir',
                                              style: GoogleFonts.inter(color: _white),
                                            ),
                                            backgroundColor: _navy,
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: _navy.withOpacity(0.07),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          Icons.send_outlined,
                                          color: _navy,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Bio Section
                          if (bio.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            _buildSection(
                              title: 'À propos',
                              icon: Icons.info_outline,
                              navy: _navy,
                              ink: _ink,
                              border: _border,
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFF),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: _border, width: 1.5),
                                ),
                                child: Text(
                                  bio,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: _ink,
                                    height: 1.6,
                                  ),
                                ),
                              ),
                            ),
                          ],

                          // Portfolio Section
                          if (portfolio.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            _buildSection(
                              title: 'Portfolio',
                              icon: Icons.link_outlined,
                              navy: _navy,
                              ink: _ink,
                              border: _border,
                              child: GestureDetector(
                                onTap: () {
                                  // Open URL
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFF),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: _border, width: 1.5),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.link_outlined, color: _navy, size: 18),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          portfolio,
                                          style: GoogleFonts.inter(
                                            fontSize: 14,
                                            color: _navy,
                                            fontWeight: FontWeight.w500,
                                            decoration: TextDecoration.underline,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],

                          // Specialties Section
                          if (specs.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            _buildSection(
                              title: 'Spécialités',
                              icon: Icons.sell_outlined,
                              navy: _navy,
                              ink: _ink,
                              border: _border,
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: specs.map((s) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _navy.withOpacity(0.07),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: _navy.withOpacity(0.2),
                                      ),
                                    ),
                                    child: Text(
                                      s.nom,
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: _navy,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],

                          // Evaluations Section
                          const SizedBox(height: 14),
                          _buildSection(
                            title: 'Avis clients',
                            icon: Icons.rate_review_outlined,
                            navy: _navy,
                            ink: _ink,
                            border: _border,
                            badge: '${evals.length}',
                            child: evals.isEmpty
                                ? _buildEmptyEvaluations()
                                : Column(
                                    children: evals.map((evaluation) {
                                      return _EvalCardFromModel(
                                        evaluation: evaluation,
                                        navy: _navy,
                                        orange: _orange,
                                        white: _white,
                                        ink: _ink,
                                        muted: _muted,
                                        border: _border,
                                      );
                                    }).toList(),
                                  ),
                          ),

                          const SizedBox(height: 24),

                          // Action Buttons
                          if (auth.isClient) ...[
                            Row(
                              children: [
                                Expanded(
                                  child: _buildActionButton(
                                    label: 'Message',
                                    icon: Icons.message_outlined,
                                    isOutlined: true,
                                    navy: _navy,
                                    white: _white,
                                    muted: _muted,
                                    border: _border,
                                    onPressed: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Fonctionnalité à venir',
                                            style: GoogleFonts.inter(color: _white),
                                          ),
                                          backgroundColor: _navy,
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildActionButton(
                                    label: 'Contacter',
                                    icon: Icons.handshake_outlined,
                                    isOutlined: false,
                                    navy: _navy,
                                    white: _white,
                                    muted: _muted,
                                    border: _border,
                                    onPressed: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Fonctionnalité à venir',
                                            style: GoogleFonts.inter(color: _white),
                                          ),
                                          backgroundColor: _navy,
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _buildActionButton(
                              label: 'Évaluer ce freelancer',
                              icon: Icons.star_outline,
                              isOutlined: false,
                              fullWidth: true,
                              navy: _navy,
                              white: _white,
                              muted: _muted,
                              border: _border,
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EvaluationScreen(
                                      freelancerId: widget.id,
                                      freelancerNom: fullName,
                                    ),
                                  ),
                                ).then((_) => _load());
                              },
                            ),
                          ],
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
    required Color navy,
    required Color ink,
    required Color border,
    String? badge,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: navy.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: navy, size: 15),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: ink,
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: navy.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    badge,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: navy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        child,
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required bool isOutlined,
    required VoidCallback onPressed,
    required Color navy,
    required Color white,
    required Color muted,
    required Color border,
    bool fullWidth = false,
  }) {
    if (isOutlined) {
      return GestureDetector(
        onTap: onPressed,
        child: Container(
          width: fullWidth ? double.infinity : null,
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            border: Border.all(color: border),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: muted, size: 16),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.inter(
                  color: muted,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: fullWidth ? double.infinity : null,
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: navy,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: navy.withOpacity(0.22),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: white, size: 16),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.inter(
                color: white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyEvaluations() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFF),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _border, width: 1.5),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: _navy.withOpacity(0.07),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.rate_review_outlined,
              size: 30,
              color: _navy.withOpacity(0.4),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Aucun avis',
            style: GoogleFonts.cormorantGaramond(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: _ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Soyez le premier à donner votre avis !',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: _muted,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stat Item Widget ────────────────────────────────────────────────────────

class _StatItem extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final Color navy;
  final Color ink;
  final Color muted;

  const _StatItem({
    required this.value,
    required this.label,
    required this.icon,
    required this.navy,
    required this.ink,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: navy, size: 17),
        const SizedBox(height: 7),
        Text(
          value,
          style: GoogleFonts.cormorantGaramond(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: ink,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            color: muted,
          ),
        ),
      ],
    );
  }
}

// ── Evaluation Card from Model ────────────────────────────────────────────

class _EvalCardFromModel extends StatelessWidget {
  final Evaluation evaluation;
  final Color navy;
  final Color orange;
  final Color white;
  final Color ink;
  final Color muted;
  final Color border;

  const _EvalCardFromModel({
    required this.evaluation,
    required this.navy,
    required this.orange,
    required this.white,
    required this.ink,
    required this.muted,
    required this.border,
  });

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) return "Aujourd'hui";
      if (difference.inDays == 1) return 'Hier';
      if (difference.inDays < 7) return 'Il y a ${difference.inDays} j';
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final client = evaluation.client ?? {};
    final utilisateur = client['utilisateur'] ?? {};
    final nom = utilisateur['nom'] ?? 'Client';
    final prenom = utilisateur['prenom'] ?? '';
    final note = evaluation.note;
    final comment = evaluation.commentaire ?? '';
    final date = evaluation.dateEvaluation;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: navy.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: navy.withOpacity(0.07),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: navy.withOpacity(0.2),
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${nom[0]}${prenom.isNotEmpty ? prenom[0] : ''}',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: navy,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              
              // Name and date
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$nom ${prenom.isNotEmpty ? prenom : ''}'.trim(),
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: ink,
                      ),
                    ),
                    Text(
                      _formatDate(date),
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Rating
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: navy.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.star_rounded,
                      color: orange,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      note.toStringAsFixed(1),
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: navy,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border),
              ),
              child: Text(
                comment,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: ink,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Helpers (exactly like profile screen) ─────────────────────────────────

class _Orb extends StatelessWidget {
  final Color color;
  final double size;
  const _Orb({required this.color, required this.size});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: [color, Colors.transparent],
      ),
    ),
  );
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0x121E3A8A);
    const s = 36.0;
    for (double x = 0; x < size.width; x += s) {
      for (double y = 0; y < size.height; y += s) {
        canvas.drawCircle(Offset(x, y), 1.2, p);
      }
    }
  }
  @override
  bool shouldRepaint(_) => false;
}