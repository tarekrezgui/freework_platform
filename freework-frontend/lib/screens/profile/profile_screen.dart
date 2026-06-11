import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {

  static const Color _bg      = Color(0xFFF0F4FF);
  static const Color _navy    = Color(0xFF1E3A8A);
  static const Color _white   = Color(0xFFFFFFFF);
  static const Color _ink     = Color(0xFF0F172A);
  static const Color _muted   = Color(0xFF64748B);
  static const Color _border  = Color(0xFFE2E8F0);
  static const Color _error   = Color(0xFFDC2626);
  static const Color _success = Color(0xFF16A34A);

  late TextEditingController _nomController;
  late TextEditingController _prenomController;
  late TextEditingController _emailController;
  late TextEditingController _numTelController;
  late TextEditingController _adresseController;
  late TextEditingController _bioController;
  late TextEditingController _portfolioController;
  
  bool _loading = false;
  bool _isEditing = false;

  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<double> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
    _slide = Tween<double>(begin: 18, end: 0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
    _initControllers();
    _ctrl.forward();
  }

  void _initControllers() {
    final user = context.read<AuthProvider>().user;
    _nomController = TextEditingController(text: user?['nom'] ?? '');
    _prenomController = TextEditingController(text: user?['prenom'] ?? '');
    _emailController = TextEditingController(text: user?['email'] ?? '');
    _numTelController = TextEditingController(text: user?['num_tel'] ?? '');
    _adresseController = TextEditingController(text: user?['adresse'] ?? '');
    
    // Freelancer specific fields
    final freelancer = user?['freelancer'];
    _bioController = TextEditingController(text: freelancer?['bio'] ?? '');
    _portfolioController = TextEditingController(text: freelancer?['portfolio'] ?? '');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _numTelController.dispose();
    _adresseController.dispose();
    _bioController.dispose();
    _portfolioController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _loading = true);
    
    try {
      final authProvider = context.read<AuthProvider>();
      final isFreelancer = authProvider.isFreelancer;
      
      if (isFreelancer) {
        // Update freelancer profile
        await ApiService.updateProfile(
          nom: _nomController.text.trim(),
          bio: _bioController.text.trim(),
          portfolio: _portfolioController.text.trim(),
        );
      } else {
        // Update client profile - use the same updateProfile method
        // The backend might accept nom, prenom, num_tel, adresse
        await ApiService.updateProfile(
          nom: _nomController.text.trim(),
        );
      }
      
      if (!mounted) return;
      
      // Refresh user data
      await authProvider.loadUser();
      
      setState(() => _isEditing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Profil mis à jour',
              style: GoogleFonts.inter(color: _white)),
          backgroundColor: _success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString(),
              style: GoogleFonts.inter(color: _white)),
          backgroundColor: _error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
    
    setState(() => _loading = false);
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      barrierColor: _navy.withOpacity(0.25),
      builder: (_) => Dialog(
        backgroundColor: _white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: _border),
        ),
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _error.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.logout_outlined, color: _error, size: 22),
              ),
              const SizedBox(height: 18),
              Text(
                'Déconnexion',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Êtes-vous sûr de vouloir vous déconnecter ?',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: _muted,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          border: Border.all(color: _border),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Annuler',
                          style: GoogleFonts.inter(
                            color: _muted,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        _logout();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: _error,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Quitter',
                          style: GoogleFonts.inter(
                            color: _white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final isFreelancer = auth.isFreelancer;
    
    final nom = user?['nom'] ?? '';
    final email = user?['email'] ?? '';
    final prenom = user?['prenom'] ?? '';
    final numTel = user?['num_tel'] ?? '';
    final adresse = user?['adresse'] ?? '';
    final bio = user?['freelancer']?['bio'] ?? '';
    final portfolio = user?['freelancer']?['portfolio'] ?? '';
    final noteMoyenne = user?['freelancer']?['note_moyenne'] ?? 0.0;
    final totalProjets = user?['freelancer']?['propositions_count'] ?? 0;
    final totalAvis = user?['freelancer']?['evaluations_count'] ?? 0;
    
    final initials = nom.isNotEmpty ? nom[0].toUpperCase() : '?';

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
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
          if (!_isEditing)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: GestureDetector(
                onTap: () => setState(() => _isEditing = true),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _navy.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _navy.withOpacity(0.2)),
                  ),
                  child: Text(
                    'Modifier',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: _navy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          Positioned(
            top: -60,
            right: -60,
            child: _Orb(color: _navy.withOpacity(0.05), size: 280),
          ),
          Positioned.fill(
            child: CustomPaint(painter: _DotGridPainter()),
          ),
          AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) => Opacity(
              opacity: _fade.value,
              child: Transform.translate(
                offset: Offset(0, _slide.value),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 110),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Avatar Card
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: _white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: _border, width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: _navy.withOpacity(0.07),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 66,
                              height: 66,
                              decoration: BoxDecoration(
                                color: _navy.withOpacity(0.07),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _navy.withOpacity(0.2),
                                  width: 2,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                initials,
                                style: GoogleFonts.cormorantGaramond(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  color: _navy,
                                ),
                              ),
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    nom,
                                    style: GoogleFonts.inter(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      color: _ink,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    email,
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      color: _muted,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _navy.withOpacity(0.07),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: _navy.withOpacity(0.18),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          isFreelancer
                                              ? Icons.laptop_mac_outlined
                                              : Icons.business_outlined,
                                          color: _navy,
                                          size: 11,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          isFreelancer ? 'Freelancer' : 'Client',
                                          style: GoogleFonts.inter(
                                            fontSize: 11,
                                            color: _navy,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Stats (freelancer only)
                      if (isFreelancer && !_isEditing) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 18,
                            horizontal: 24,
                          ),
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
                                value: noteMoyenne.toStringAsFixed(1),
                                label: 'Note',
                                icon: Icons.star_rounded,
                                navy: _navy,
                                muted: _muted,
                                ink: _ink,
                              ),
                              Container(width: 1, height: 36, color: _border),
                              _StatItem(
                                value: totalProjets.toString(),
                                label: 'Projets',
                                icon: Icons.work_outline_rounded,
                                navy: _navy,
                                muted: _muted,
                                ink: _ink,
                              ),
                              Container(width: 1, height: 36, color: _border),
                              _StatItem(
                                value: totalAvis.toString(),
                                label: 'Avis',
                                icon: Icons.chat_bubble_outline_rounded,
                                navy: _navy,
                                muted: _muted,
                                ink: _ink,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],

                      // Info / Edit Section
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
                                    _isEditing
                                        ? Icons.edit_outlined
                                        : Icons.info_outline,
                                    color: _navy,
                                    size: 15,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  _isEditing ? 'Modifier le profil' : 'Informations',
                                  style: GoogleFonts.inter(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: _ink,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // Nom complet
                            _ProfileField(
                              label: 'Nom complet',
                              controller: _nomController,
                              icon: Icons.person_outline,
                              isEditing: _isEditing,
                              navy: _navy,
                              border: _border,
                              ink: _ink,
                              muted: _muted,
                            ),
                            
                            const SizedBox(height: 14),

                            // Prénom (if editing)
                            if (_isEditing) ...[
                              _ProfileField(
                                label: 'Prénom',
                                controller: _prenomController,
                                icon: Icons.person_outline,
                                isEditing: _isEditing,
                                navy: _navy,
                                border: _border,
                                ink: _ink,
                                muted: _muted,
                              ),
                              const SizedBox(height: 14),
                            ] else if (prenom.isNotEmpty) ...[
                              _ProfileField(
                                label: 'Prénom',
                                controller: _prenomController,
                                icon: Icons.person_outline,
                                isEditing: false,
                                navy: _navy,
                                border: _border,
                                ink: _ink,
                                muted: _muted,
                              ),
                              const SizedBox(height: 14),
                            ],

                            // Email (non-editable)
                            _ProfileField(
                              label: 'Email',
                              controller: _emailController,
                              icon: Icons.email_outlined,
                              isEditing: false,
                              navy: _navy,
                              border: _border,
                              ink: _ink,
                              muted: _muted,
                            ),
                            
                            const SizedBox(height: 14),

                            // Numéro de téléphone
                            if (numTel.isNotEmpty || _isEditing) ...[
                              _ProfileField(
                                label: 'Téléphone',
                                controller: _numTelController,
                                icon: Icons.phone_outlined,
                                isEditing: _isEditing,
                                navy: _navy,
                                border: _border,
                                ink: _ink,
                                muted: _muted,
                              ),
                              const SizedBox(height: 14),
                            ],

                            // Adresse
                            if (adresse.isNotEmpty || _isEditing) ...[
                              _ProfileField(
                                label: 'Adresse',
                                controller: _adresseController,
                                icon: Icons.location_on_outlined,
                                isEditing: _isEditing,
                                navy: _navy,
                                border: _border,
                                ink: _ink,
                                muted: _muted,
                              ),
                              const SizedBox(height: 14),
                            ],

                            if (isFreelancer) ...[
                              // Bio
                              if (bio.isNotEmpty || _isEditing) ...[
                                _ProfileField(
                                  label: 'Bio',
                                  controller: _bioController,
                                  icon: Icons.notes_outlined,
                                  isEditing: _isEditing,
                                  maxLines: 3,
                                  navy: _navy,
                                  border: _border,
                                  ink: _ink,
                                  muted: _muted,
                                ),
                                const SizedBox(height: 14),
                              ],
                              // Portfolio
                              if (portfolio.isNotEmpty || _isEditing) ...[
                                _ProfileField(
                                  label: 'Portfolio URL',
                                  controller: _portfolioController,
                                  icon: Icons.link_outlined,
                                  isEditing: _isEditing,
                                  navy: _navy,
                                  border: _border,
                                  ink: _ink,
                                  muted: _muted,
                                ),
                                const SizedBox(height: 14),
                              ],
                            ],

                            if (_isEditing) ...[
                              const SizedBox(height: 24),
                              Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _isEditing = false;
                                          _initControllers();
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 13),
                                        decoration: BoxDecoration(
                                          border: Border.all(color: _border),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          'Annuler',
                                          style: GoogleFonts.inter(
                                            color: _muted,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _SaveButton(
                                      isLoading: _loading,
                                      onPressed: _save,
                                      navy: _navy,
                                      white: _white,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Logout Button
                      GestureDetector(
                        onTap: _showLogoutDialog,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          decoration: BoxDecoration(
                            color: _white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: _error.withOpacity(0.22)),
                            boxShadow: [
                              BoxShadow(
                                color: _error.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.logout_outlined, color: _error, size: 17),
                              const SizedBox(width: 10),
                              Text(
                                'Se déconnecter',
                                style: GoogleFonts.inter(
                                  color: _error,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Center(
                        child: Text(
                          'FreeworkDZ v1.0.0',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: _border,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Widgets ────────────────────────────────────────────────────────────────────

class _StatItem extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final Color navy, muted, ink;

  const _StatItem({
    required this.value,
    required this.label,
    required this.icon,
    required this.navy,
    required this.muted,
    required this.ink,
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
          style: GoogleFonts.inter(fontSize: 11, color: muted),
        ),
      ],
    );
  }
}

class _ProfileField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final bool isEditing;
  final int maxLines;
  final Color navy, border, ink, muted;

  const _ProfileField({
    required this.label,
    required this.controller,
    required this.icon,
    required this.isEditing,
    required this.navy,
    required this.border,
    required this.ink,
    required this.muted,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            color: muted,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 6),
        if (isEditing)
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: navy.withOpacity(0.3), width: 1.5),
            ),
            child: TextFormField(
              controller: controller,
              maxLines: maxLines,
              style: GoogleFonts.inter(fontSize: 14, color: ink),
              decoration: InputDecoration(
                prefixIcon: Icon(icon, color: navy, size: 15),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: maxLines > 1 ? 12 : 10,
                ),
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border, width: 1.5),
            ),
            child: Row(
              children: [
                Icon(icon, color: muted, size: 15),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    controller.text.isNotEmpty ? controller.text : 'Non renseigné',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: controller.text.isNotEmpty ? ink : muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SaveButton extends StatefulWidget {
  final bool isLoading;
  final VoidCallback onPressed;
  final Color navy, white;

  const _SaveButton({
    required this.isLoading,
    required this.onPressed,
    required this.navy,
    required this.white,
  });

  @override
  State<_SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<_SaveButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: _pressed ? widget.navy.withOpacity(0.85) : widget.navy,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: widget.navy.withOpacity(_pressed ? 0.4 : 0.2),
              blurRadius: _pressed ? 16 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: widget.isLoading
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(widget.white),
                ),
              )
            : Text(
                'Enregistrer',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: widget.white,
                ),
              ),
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  final Color color;
  final double size;

  const _Orb({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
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
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x121E3A8A);
    const spacing = 36.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_) => false;
}