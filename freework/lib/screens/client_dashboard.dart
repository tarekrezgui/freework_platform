import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/demande_provider.dart';
import '../providers/proposition_provider.dart';
import '../services/abonnement_service.dart';
import '../services/demande_service.dart';
import '../services/evaluation_service.dart';
import '../models/abonnement.dart';
import '../models/demande.dart';

class ClientDashboard extends StatefulWidget {
  const ClientDashboard({super.key});
  @override
  State<ClientDashboard> createState() => _ClientDashboardState();
}

class _ClientDashboardState extends State<ClientDashboard>
    with SingleTickerProviderStateMixin {
  int _tab = 0;
  Abonnement? _abo;
  Demande? _selectedDemande;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
    Future.microtask(() {
      context.read<DemandeProvider>().loadDemandes();
      _loadAbo();
    });
  }

  Future<void> _loadAbo() async {
    try { _abo = await AbonnementService.getActive(); if (mounted) setState(() {}); } catch (_) {}
  }

  @override
  void dispose() { _animCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity, height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0xFF0A1128), Color(0xFF1B2845), Color(0xFF0D47A1)])),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: Column(children: [
              _buildHeader(),
              Expanded(child: IndexedStack(index: _tab, children: [
                _dashboardTab(),
                _mesDemandesTab(),
                _propositionsTab(),
                _evaluationsTab(),
                _profileTab(),
              ])),
              _buildBottomNav(),
            ]),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════
  // 🧩 1. HEADER
  // ═══════════════════════════════════════════
  Widget _buildHeader() {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Row(children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 1000),
          curve: Curves.elasticOut,
          builder: (ctx, val, _) => Transform.scale(
            scale: val,
            child: Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: [Color(0xFF1E88E5), Color(0xFF1565C0)]),
                boxShadow: [BoxShadow(color: const Color(0xFF1E88E5).withOpacity(0.3), blurRadius: 12)]),
              child: Center(child: Text(
                (user?.nom ?? 'C')[0].toUpperCase(),
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)))),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Bonjour, ${user?.prenom ?? user?.nom ?? "Client"} 👋',
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
          Text('Client', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
        ])),
        _headerIcon(Icons.notifications_rounded, badge: 2),
        const SizedBox(width: 8),
        _headerIcon(Icons.settings_rounded, onTap: () => Navigator.pushNamed(context, '/profile')),
      ]),
    );
  }

  Widget _headerIcon(IconData icon, {int badge = 0, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.08))),
          child: Icon(icon, color: Colors.white.withOpacity(0.7), size: 20)),
        if (badge > 0)
          Positioned(right: 0, top: 0, child: Container(
            width: 16, height: 16,
            decoration: const BoxDecoration(color: Color(0xFFEF5350), shape: BoxShape.circle),
            child: Center(child: Text('$badge',
              style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold))))),
      ]),
    );
  }

  // ═══════════════════════════════════════════
  // 🏠 TAB 0: DASHBOARD
  // ═══════════════════════════════════════════
  Widget _dashboardTab() {
    final auth = context.watch<AuthProvider>();
    final dp = context.watch<DemandeProvider>();
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(children: [
        // Info Client Card
        _buildClientInfoCard(auth),
        const SizedBox(height: 16),

        // Quick Stats
        _buildQuickStats(dp),
        const SizedBox(height: 16),

        // Abonnement
        _buildAboCard(),
        const SizedBox(height: 16),

        // Bouton publier
        SizedBox(width: double.infinity, height: 54, child: ElevatedButton.icon(
          onPressed: _showPublierDemande,
          icon: const Icon(Icons.add_circle_rounded, size: 22),
          label: const Text('Publier une demande', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1E88E5), foregroundColor: Colors.white,
            elevation: 8, shadowColor: const Color(0xFF1E88E5).withOpacity(0.4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))))),
        const SizedBox(height: 16),

        // Quick actions
        Row(children: [
          _quickAction('Demandes', Icons.list_alt_rounded, const Color(0xFF1E88E5), () => setState(() => _tab = 1)),
          const SizedBox(width: 12),
          _quickAction('Propositions', Icons.inbox_rounded, const Color(0xFF4CAF50), () => setState(() => _tab = 2)),
          const SizedBox(width: 12),
          _quickAction('Évaluations', Icons.star_rounded, const Color(0xFFFF8F00), () => setState(() => _tab = 3)),
        ]),
        const SizedBox(height: 24),
      ]),
    );
  }

  Widget _buildClientInfoCard(AuthProvider auth) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (ctx, val, _) => Transform.scale(
        scale: 0.9 + (val * 0.1),
        child: Opacity(opacity: val, child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(colors: [
              const Color(0xFF1E88E5).withOpacity(0.2),
              const Color(0xFF1565C0).withOpacity(0.1)]),
            border: Border.all(color: const Color(0xFF1E88E5).withOpacity(0.2))),
          child: Column(children: [
            Row(children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [Color(0xFF1E88E5), Color(0xFF1565C0)]),
                  boxShadow: [BoxShadow(color: const Color(0xFF1E88E5).withOpacity(0.3), blurRadius: 15)]),
                child: Center(child: Text((auth.user?.nom ?? 'C')[0].toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)))),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(auth.user?.fullName ?? 'Client',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(auth.user?.email ?? '', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
              ])),
            ]),
          ]),
        ))),
    );
  }

  Widget _buildQuickStats(DemandeProvider dp) {
    final totalDemandes = dp.demandes.length;
    final ouvertes = dp.demandes.where((d) => d.statut == 'ouverte').length;
    final enCours = dp.demandes.where((d) => d.statut == 'en_cours').length;
    return Row(children: [
      _statCard('Publiées', '$totalDemandes', Icons.list_alt_rounded, const Color(0xFF42A5F5)),
      const SizedBox(width: 10),
      _statCard('Ouvertes', '$ouvertes', Icons.lock_open_rounded, const Color(0xFF4CAF50)),
      const SizedBox(width: 10),
      _statCard('En cours', '$enCours', Icons.pending_rounded, const Color(0xFFFF8F00)),
      const SizedBox(width: 10),
      _statCard('Terminés', '0', Icons.check_circle_rounded, const Color(0xFF7C4DFF)),
    ]);
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Expanded(child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.2))),
      child: Column(children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 9), textAlign: TextAlign.center),
      ])));
  }

  Widget _buildAboCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.white.withOpacity(0.06),
        border: Border.all(color: Colors.white.withOpacity(0.08))),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFFF8F00).withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.card_membership_rounded, color: Color(0xFFFFB300), size: 22)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_abo != null ? 'Plan ${_abo!.type.toUpperCase()}' : 'Pas d\'abonnement',
            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
          Text(_abo != null ? 'Expire: ${_abo!.dateFin}' : 'Souscrivez maintenant',
            style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
        ])),
        if (_abo == null)
          TextButton(onPressed: () => Navigator.pushNamed(context, '/abonnement'),
            child: const Text('Souscrire', style: TextStyle(color: Color(0xFFFFB300), fontSize: 12))),
      ]),
    );
  }

  Widget _quickAction(String label, IconData icon, Color color, VoidCallback onTap) {
    return Expanded(child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: color.withOpacity(0.1),
          border: Border.all(color: color.withOpacity(0.2))),
        child: Column(children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
        ]))));
  }

  // ═══════════════════════════════════════════
  // 📄 PUBLIER DEMANDE (Popup)
  // ═══════════════════════════════════════════
  void _showPublierDemande() {
    final descCtrl = TextEditingController();
    final budgetCtrl = TextEditingController();
    final deadlineCtrl = TextEditingController();
    String specialite = 'Dev Web';
    final specs = ['Dev Web', 'Mobile', 'Design', 'Marketing', 'Rédaction', 'Data Science', 'Autre'];

    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: const Color(0xFF1B2845),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(left: 24, right: 24, top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.add_circle_rounded, color: Color(0xFF1E88E5), size: 24),
              SizedBox(width: 8),
              Text('Publier une demande',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 24),

            // Description
            _modalField(descCtrl, 'Description du projet *', Icons.description_rounded, maxLines: 4,
              hint: 'Décrivez votre projet en détail (min 20 caractères)'),
            const SizedBox(height: 16),

            // Budget + Deadline
            Row(children: [
              Expanded(child: _modalField(budgetCtrl, 'Budget (DA)', Icons.payments_rounded,
                keyboard: TextInputType.number, hint: 'Optionnel')),
              const SizedBox(width: 12),
              Expanded(child: _modalField(deadlineCtrl, 'Deadline', Icons.calendar_today_rounded,
                hint: 'Ex: 2026-06-01')),
            ]),
            const SizedBox(height: 16),

            // Spécialité
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: Colors.white.withOpacity(0.05),
                border: Border.all(color: Colors.white.withOpacity(0.1))),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: specialite,
                  isExpanded: true,
                  dropdownColor: const Color(0xFF1B2845),
                  icon: Icon(Icons.expand_more_rounded, color: Colors.white.withOpacity(0.4)),
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  items: specs.map((s) => DropdownMenuItem(value: s, child: Row(children: [
                    const Icon(Icons.category_rounded, color: Color(0xFF64B5F6), size: 18),
                    const SizedBox(width: 10), Text(s)]))).toList(),
                  onChanged: (v) => setModalState(() => specialite = v!))),
            ),
            const SizedBox(height: 24),

            // Bouton Publier
            SizedBox(width: double.infinity, height: 52, child: ElevatedButton.icon(
              onPressed: () async {
                if (descCtrl.text.length < 20) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: const Text('Description trop courte (min 20 caractères)'),
                    backgroundColor: Colors.orange.shade700, behavior: SnackBarBehavior.floating));
                  return;
                }
                final ok = await context.read<DemandeProvider>().createDemande(
                  description: descCtrl.text,
                  budget: budgetCtrl.text.isNotEmpty ? double.tryParse(budgetCtrl.text) : null,
                  deadline: deadlineCtrl.text.isNotEmpty ? deadlineCtrl.text : null);
                if (ok && mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: const Text('Demande publiée ! 🎉'),
                    backgroundColor: const Color(0xFF4CAF50), behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
                }
              },
              icon: const Icon(Icons.publish_rounded),
              label: const Text('Publier', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5), foregroundColor: Colors.white,
                elevation: 6, shadowColor: const Color(0xFF1E88E5).withOpacity(0.4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))))),
          ])),
        ),
      ),
    );
  }

  Widget _modalField(TextEditingController ctrl, String label, IconData icon, {
    int maxLines = 1, String? hint, TextInputType? keyboard}) {
    return TextField(
      controller: ctrl, maxLines: maxLines, keyboardType: keyboard,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: label, hintText: hint,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13),
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 12),
        prefixIcon: Icon(icon, color: const Color(0xFF64B5F6), size: 18),
        filled: true, fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF1E88E5)))));
  }

  // ═══════════════════════════════════════════
  // 📄 TAB 1: MES DEMANDES
  // ═══════════════════════════════════════════
  Widget _mesDemandesTab() {
    return Consumer<DemandeProvider>(builder: (ctx, dp, _) {
      if (dp.isLoading) return const Center(child: CircularProgressIndicator(color: Color(0xFF1E88E5)));
      if (dp.demandes.isEmpty) return _emptyState(Icons.list_alt_rounded, 'Aucune demande',
        'Publiez votre première demande pour trouver un freelancer');
      return Column(children: [
        // Bouton publier en haut
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: SizedBox(width: double.infinity, height: 44, child: ElevatedButton.icon(
            onPressed: _showPublierDemande,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Nouvelle demande', style: TextStyle(fontSize: 14)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E88E5), foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))))),
        Expanded(child: RefreshIndicator(
          color: const Color(0xFF1E88E5),
          onRefresh: () => dp.loadDemandes(),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            itemCount: dp.demandes.length,
            itemBuilder: (ctx, i) => _demandeCard(dp.demandes[i], i)))),
      ]);
    });
  }

  Widget _demandeCard(Demande d, int index) {
    final statusColor = d.statut == 'ouverte' ? const Color(0xFF4CAF50)
        : d.statut == 'en_cours' ? const Color(0xFFFF8F00) : const Color(0xFFEF5350);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (index * 80)),
      curve: Curves.easeOutCubic,
      builder: (ctx, val, _) => Opacity(
        opacity: val,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white.withOpacity(0.06),
            border: Border.all(color: statusColor.withOpacity(0.15))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(d.description, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: statusColor.withOpacity(0.12),
                  border: Border.all(color: statusColor.withOpacity(0.3))),
                child: Text(d.statut, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.w700))),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              if (d.budget != null) _tag('💰 ${d.budget} DA', const Color(0xFF4CAF50)),
              if (d.deadline != null) ...[const SizedBox(width: 8), _tag('⏳ ${d.deadline}', const Color(0xFFFF8F00))],
              const Spacer(),
              Text(d.datePublication ?? '', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 10)),
            ]),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, height: 36, child: OutlinedButton(
              onPressed: () => Navigator.pushNamed(context, '/demande-detail', arguments: d.id),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF64B5F6),
                side: BorderSide(color: const Color(0xFF64B5F6).withOpacity(0.3)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: const Text('Voir détails & propositions', style: TextStyle(fontSize: 12)))),
          ]))));
  }

  Widget _tag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: color.withOpacity(0.12),
        border: Border.all(color: color.withOpacity(0.25))),
      child: Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)));
  }

  // ═══════════════════════════════════════════
  // 📥 TAB 2: PROPOSITIONS REÇUES
  // ═══════════════════════════════════════════
  Widget _propositionsTab() {
    return Consumer<DemandeProvider>(builder: (ctx, dp, _) {
      if (dp.isLoading) return const Center(child: CircularProgressIndicator(color: Color(0xFF1E88E5)));
      // Collect all demandes qui ont des propositions
      final demandesWithProps = dp.demandes.where((d) => d.propositions != null && d.propositions!.isNotEmpty).toList();
      if (demandesWithProps.isEmpty) {
        return _emptyState(Icons.inbox_rounded, 'Aucune proposition reçue',
          'Les freelancers postuleront à vos demandes');
      }
      return ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: demandesWithProps.length,
        itemBuilder: (ctx, i) {
          final d = demandesWithProps[i];
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('📄 ${d.description}', maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...d.propositions!.map((p) => _propositionCard(p, d)),
            const SizedBox(height: 16),
          ]);
        });
    });
  }

  Widget _propositionCard(Proposition p, Demande d) {
    final freelancerName = p.freelancer?.utilisateur?.fullName ?? 'Freelancer #${p.freelancerId}';
    final note = p.freelancer?.noteMoyenne ?? 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.white.withOpacity(0.06),
        border: Border.all(color: p.accepted
            ? const Color(0xFF4CAF50).withOpacity(0.3)
            : Colors.white.withOpacity(0.08))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: const Color(0xFF4CAF50).withOpacity(0.15)),
            child: Center(child: Text(freelancerName[0].toUpperCase(),
              style: const TextStyle(color: Color(0xFF4CAF50), fontSize: 16, fontWeight: FontWeight.bold)))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(freelancerName, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
            Row(children: [
              ...List.generate(5, (j) => Icon(
                j < note.round() ? Icons.star_rounded : Icons.star_border_rounded,
                color: const Color(0xFFFFB300), size: 14)),
              const SizedBox(width: 4),
              Text('${note.toStringAsFixed(1)}', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
            ]),
          ])),
          Text(p.dateProposition ?? '', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 10)),
        ]),
        const SizedBox(height: 12),
        if (p.accepted)
          Container(
            width: double.infinity, padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: const Color(0xFF4CAF50).withOpacity(0.1)),
            child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.check_circle_rounded, color: Color(0xFF4CAF50), size: 16),
              SizedBox(width: 6),
              Text('Acceptée ✓', style: TextStyle(color: Color(0xFF4CAF50), fontSize: 13, fontWeight: FontWeight.w700))]))
        else
          Row(children: [
            Expanded(child: SizedBox(height: 38, child: ElevatedButton.icon(
              onPressed: () async {
                final ok = await context.read<PropositionProvider>()
                    .acceptProposition(p.freelancerId, p.demandeId);
                if (ok && mounted) {
                  context.read<DemandeProvider>().loadDemandes();
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: const Text('Proposition acceptée ! 🎉'),
                    backgroundColor: const Color(0xFF4CAF50), behavior: SnackBarBehavior.floating));
                }
              },
              icon: const Icon(Icons.check_rounded, size: 16),
              label: const Text('Accepter', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50), foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)))))),
            const SizedBox(width: 10),
            Expanded(child: SizedBox(height: 38, child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.close_rounded, size: 16),
              label: const Text('Refuser', style: TextStyle(fontSize: 12)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFEF5350),
                side: const BorderSide(color: Color(0xFFEF5350)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)))))),
          ]),
      ]));
  }

  // ═══════════════════════════════════════════
  // ⭐ TAB 3: ÉVALUATIONS
  // ═══════════════════════════════════════════
  Widget _evaluationsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        Container(
          width: double.infinity, padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(colors: [
              const Color(0xFFFF8F00).withOpacity(0.15),
              const Color(0xFFFF6F00).withOpacity(0.05)]),
            border: Border.all(color: const Color(0xFFFF8F00).withOpacity(0.2))),
          child: Column(children: [
            const Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 48),
            const SizedBox(height: 12),
            const Text('Évaluez vos freelancers',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Après chaque projet terminé, donnez une note au freelancer',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13)),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, height: 44, child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: const Text('Sélectionnez un freelancer depuis les propositions acceptées'),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
              },
              icon: const Icon(Icons.rate_review_rounded, size: 18),
              label: const Text('Évaluer un freelancer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF8F00), foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))))),
          ])),
      ]),
    );
  }

  // ═══════════════════════════════════════════
  // 👤 TAB 4: PROFIL
  // ═══════════════════════════════════════════
  Widget _profileTab() {
    final auth = context.watch<AuthProvider>();
    final u = auth.user;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        const SizedBox(height: 20),
        Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(colors: [Color(0xFF1E88E5), Color(0xFF1565C0)]),
            boxShadow: [BoxShadow(color: const Color(0xFF1E88E5).withOpacity(0.3), blurRadius: 20)]),
          child: Center(child: Text((u?.nom ?? 'C')[0].toUpperCase(),
            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)))),
        const SizedBox(height: 16),
        Text(u?.fullName ?? '', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        _profileRow(Icons.email_rounded, 'Email', u?.email ?? ''),
        _profileRow(Icons.badge_rounded, 'Rôle', 'Client'),
        _profileRow(Icons.calendar_today_rounded, 'Inscription', u?.dateInscription ?? ''),
        _profileRow(Icons.card_membership_rounded, 'Abonnement',
          _abo != null ? '${_abo!.type.toUpperCase()} (${_abo!.dateFin})' : 'Aucun'),
        const SizedBox(height: 24),
        _profileAction('Modifier le profil', Icons.edit_rounded, () => Navigator.pushNamed(context, '/profile')),
        _profileAction('Se déconnecter', Icons.logout_rounded, () async {
          await auth.logout(); if (mounted) Navigator.pushReplacementNamed(context, '/');
        }, danger: true),
      ]),
    );
  }

  Widget _profileRow(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white.withOpacity(0.06),
        border: Border.all(color: Colors.white.withOpacity(0.08))),
      child: Row(children: [
        Icon(icon, color: const Color(0xFF64B5F6), size: 18),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13)),
        const Spacer(),
        Flexible(child: Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
          overflow: TextOverflow.ellipsis)),
      ]));
  }

  Widget _profileAction(String label, IconData icon, VoidCallback onTap, {bool danger = false}) {
    final color = danger ? const Color(0xFFEF5350) : const Color(0xFF64B5F6);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: color.withOpacity(0.06),
          border: Border.all(color: color.withOpacity(0.15))),
        child: Row(children: [
          Icon(icon, color: color, size: 18), const SizedBox(width: 12),
          Text(label, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w600)),
          const Spacer(),
          Icon(Icons.chevron_right_rounded, color: color.withOpacity(0.5), size: 18),
        ])));
  }

  // ═══════════════════════════════════════════
  // BOTTOM NAVIGATION
  // ═══════════════════════════════════════════
  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1128).withOpacity(0.95),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.06)))),
      child: Row(children: [
        _navItem(0, Icons.dashboard_rounded, 'Dashboard'),
        _navItem(1, Icons.list_alt_rounded, 'Demandes'),
        _navItem(2, Icons.inbox_rounded, 'Propositions'),
        _navItem(3, Icons.star_rounded, 'Évaluations'),
        _navItem(4, Icons.person_rounded, 'Profil'),
      ]),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final active = _tab == index;
    return Expanded(child: GestureDetector(
      onTap: () => setState(() => _tab = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: active ? 24 : 0, height: 2,
            margin: const EdgeInsets.only(bottom: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF1E88E5), borderRadius: BorderRadius.circular(1))),
          Icon(icon, color: active ? const Color(0xFF1E88E5) : Colors.white.withOpacity(0.3),
            size: active ? 22 : 20),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(
            color: active ? const Color(0xFF1E88E5) : Colors.white.withOpacity(0.3),
            fontSize: 9, fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
        ]))));
  }

  Widget _emptyState(IconData icon, String title, String sub) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon, size: 56, color: Colors.white.withOpacity(0.15)),
      const SizedBox(height: 16),
      Text(title, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 18, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      Text(sub, style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 13), textAlign: TextAlign.center),
    ]));
  }
}