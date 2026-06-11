import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/abonnement_service.dart';
import '../models/abonnement.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  Abonnement? _abo;
  bool _isEditing = false;

  late TextEditingController _nomCtrl;
  late TextEditingController _prenomCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _telCtrl;
  late TextEditingController _adresseCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();

    final user = context.read<AuthProvider>().user;
    _nomCtrl = TextEditingController(text: user?.nom ?? '');
    _prenomCtrl = TextEditingController(text: user?.prenom ?? '');
    _emailCtrl = TextEditingController(text: user?.email ?? '');
    _telCtrl = TextEditingController();
    _adresseCtrl = TextEditingController();
    _loadAbo();
  }

  Future<void> _loadAbo() async {
    try { _abo = await AbonnementService.getActive(); if (mounted) setState(() {}); } catch (_) {}
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _nomCtrl.dispose(); _prenomCtrl.dispose();
    _emailCtrl.dispose(); _telCtrl.dispose(); _adresseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final u = auth.user;
    if (u == null) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Color(0xFF0A1128), Color(0xFF1B2845)])),
          child: const Center(child: Text('Non connecté', style: TextStyle(color: Colors.white)))));
    }

    return Scaffold(
      body: Container(
        width: double.infinity, height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0xFF0A1128), Color(0xFF1B2845), Color(0xFF1A237E)])),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                // Top bar
                _buildTopBar(),
                const SizedBox(height: 24),

                // Avatar + Nom
                _buildAvatarSection(u),
                const SizedBox(height: 24),

                // Infos personnelles
                _buildInfoSection(u),
                const SizedBox(height: 16),

                // Abonnement
                _buildAboSection(),
                const SizedBox(height: 16),

                // Actions spécialités (freelancer)
                if (u.isFreelancer) ...[
                  _buildActionCard('Mes Spécialités', 'Gérer vos domaines d\'expertise',
                    Icons.category_rounded, const Color(0xFF4CAF50),
                    () => Navigator.pushNamed(context, '/specialites')),
                  const SizedBox(height: 12),
                ],

                // Modifier profil
                _buildActionCard(
                  _isEditing ? 'Annuler les modifications' : 'Modifier le profil',
                  _isEditing ? 'Revenir au mode affichage' : 'Changer vos informations',
                  _isEditing ? Icons.close_rounded : Icons.edit_rounded,
                  const Color(0xFF1E88E5),
                  () => setState(() => _isEditing = !_isEditing)),
                const SizedBox(height: 12),

                // Sauvegarder (en mode édition)
                if (_isEditing) ...[
                  SizedBox(width: double.infinity, height: 50, child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() => _isEditing = false);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: const Text('Profil mis à jour ! ✅'),
                        backgroundColor: const Color(0xFF4CAF50),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
                    },
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('Sauvegarder', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF50), foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))))),
                  const SizedBox(height: 12),
                ],

                // Déconnexion
                _buildActionCard('Se déconnecter', 'Quitter votre compte',
                  Icons.logout_rounded, const Color(0xFFEF5350),
                  () async {
                    await auth.logout();
                    if (mounted) Navigator.pushReplacementNamed(context, '/');
                  }),
                const SizedBox(height: 30),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════
  // TOP BAR
  // ═══════════════════════════════════════════
  Widget _buildTopBar() {
    return Row(children: [
      GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.08))),
          child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20))),
      const SizedBox(width: 14),
      const Text('Mon Profil', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
      const Spacer(),
      GestureDetector(
        onTap: () => setState(() => _isEditing = !_isEditing),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF1E88E5).withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF1E88E5).withOpacity(0.2))),
          child: Icon(_isEditing ? Icons.close_rounded : Icons.edit_rounded,
            color: const Color(0xFF64B5F6), size: 20))),
    ]);
  }

  // ═══════════════════════════════════════════
  // AVATAR + NOM
  // ═══════════════════════════════════════════
  Widget _buildAvatarSection(dynamic u) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.elasticOut,
      builder: (ctx, val, _) => Transform.scale(
        scale: val,
        child: Column(children: [
          Container(
            width: 100, height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [Color(0xFF1E88E5), Color(0xFF1565C0)]),
              boxShadow: [BoxShadow(color: const Color(0xFF1E88E5).withOpacity(0.4), blurRadius: 25, spreadRadius: 3)]),
            child: Center(child: Text(
              u.nom.isNotEmpty ? u.nom[0].toUpperCase() : 'U',
              style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900)))),
          const SizedBox(height: 16),
          Text(u.fullName, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: u.isClient
                  ? const Color(0xFF1E88E5).withOpacity(0.15)
                  : u.isFreelancer
                      ? const Color(0xFF4CAF50).withOpacity(0.15)
                      : const Color(0xFFEF5350).withOpacity(0.15),
              border: Border.all(color: u.isClient
                  ? const Color(0xFF1E88E5).withOpacity(0.3)
                  : u.isFreelancer
                      ? const Color(0xFF4CAF50).withOpacity(0.3)
                      : const Color(0xFFEF5350).withOpacity(0.3))),
            child: Text(u.role.toUpperCase(),
              style: TextStyle(
                color: u.isClient ? const Color(0xFF64B5F6)
                    : u.isFreelancer ? const Color(0xFF81C784) : const Color(0xFFEF9A9A),
                fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1))),
        ])),
    );
  }

  // ═══════════════════════════════════════════
  // INFOS PERSONNELLES
  // ═══════════════════════════════════════════
  Widget _buildInfoSection(dynamic u) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withOpacity(0.06),
        border: Border.all(color: Colors.white.withOpacity(0.1))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF1E88E5).withOpacity(0.15),
              borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.person_rounded, color: Color(0xFF64B5F6), size: 18)),
          const SizedBox(width: 10),
          const Text('Informations personnelles',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 20),

        _infoField('Nom', _nomCtrl, Icons.person_rounded),
        const SizedBox(height: 12),
        _infoField('Prénom', _prenomCtrl, Icons.person_outline_rounded),
        const SizedBox(height: 12),
        _infoField('Email', _emailCtrl, Icons.email_rounded, enabled: false),
        const SizedBox(height: 12),
        _infoField('Téléphone', _telCtrl, Icons.phone_rounded),
        const SizedBox(height: 12),
        _infoField('Adresse', _adresseCtrl, Icons.location_on_rounded),
        const SizedBox(height: 12),
        _infoRow(Icons.calendar_today_rounded, 'Date inscription', u.dateInscription ?? 'N/A'),
      ]),
    );
  }

  Widget _infoField(String label, TextEditingController ctrl, IconData icon, {bool enabled = true}) {
    if (!_isEditing) {
      return _infoRow(icon, label, ctrl.text.isNotEmpty ? ctrl.text : '-');
    }
    return TextField(
      controller: ctrl, enabled: enabled,
      style: TextStyle(color: enabled ? Colors.white : Colors.white.withOpacity(0.4), fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13),
        prefixIcon: Icon(icon, color: const Color(0xFF64B5F6), size: 18),
        filled: true,
        fillColor: enabled ? Colors.white.withOpacity(0.05) : Colors.white.withOpacity(0.02),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1E88E5), width: 1.5)),
        disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.05)))));
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white.withOpacity(0.03)),
      child: Row(children: [
        Icon(icon, color: const Color(0xFF64B5F6), size: 18),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13)),
        const Spacer(),
        Flexible(child: Text(value,
          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
          overflow: TextOverflow.ellipsis, textAlign: TextAlign.end)),
      ]));
  }

  // ═══════════════════════════════════════════
  // ABONNEMENT
  // ═══════════════════════════════════════════
  Widget _buildAboSection() {
    final hasAbo = _abo != null;
    final color = hasAbo ? const Color(0xFFFFB300) : const Color(0xFF64B5F6);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(colors: [
          color.withOpacity(0.12), color.withOpacity(0.04)]),
        border: Border.all(color: color.withOpacity(0.2))),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(14)),
          child: Icon(
            hasAbo ? Icons.workspace_premium_rounded : Icons.card_membership_rounded,
            color: color, size: 28)),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(hasAbo ? 'Plan ${_abo!.type.toUpperCase()}' : 'Aucun abonnement',
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          if (hasAbo) ...[
            Text('Début: ${_abo!.dateDebut}',
              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
            Text('Expire: ${_abo!.dateFin}',
              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: _abo!.actif
                    ? const Color(0xFF4CAF50).withOpacity(0.15)
                    : const Color(0xFFEF5350).withOpacity(0.15)),
              child: Text(_abo!.actif ? 'Actif ✓' : 'Expiré',
                style: TextStyle(
                  color: _abo!.actif ? const Color(0xFF81C784) : const Color(0xFFEF9A9A),
                  fontSize: 10, fontWeight: FontWeight.w700))),
          ] else
            Text('Souscrivez pour accéder à toutes les fonctionnalités',
              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
        ])),
        if (!hasAbo)
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/abonnement'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E88E5), foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: const Text('Souscrire', style: TextStyle(fontSize: 12))),
      ]),
    );
  }

  // ═══════════════════════════════════════════
  // ACTION CARDS
  // ═══════════════════════════════════════════
  Widget _buildActionCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: color.withOpacity(0.06),
          border: Border.all(color: color.withOpacity(0.15))),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w600)),
            Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 11)),
          ])),
          Icon(Icons.chevron_right_rounded, color: color.withOpacity(0.5), size: 20),
        ])),
    );
  }
}