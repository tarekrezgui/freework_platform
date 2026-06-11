import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/demande_provider.dart';
import '../providers/proposition_provider.dart';
import '../services/evaluation_service.dart';
import '../services/abonnement_service.dart';
import '../models/evaluation.dart';
import '../models/abonnement.dart';

class FreelancerDashboard extends StatefulWidget {
  const FreelancerDashboard({super.key});
  @override
  State<FreelancerDashboard> createState() => _FreelancerDashboardState();
}

class _FreelancerDashboardState extends State<FreelancerDashboard>
    with SingleTickerProviderStateMixin {
  int _tab = 0;
  List<Evaluation> _evals = [];
  Abonnement? _abo;
  String _searchQuery = '';
  String _filterCategorie = 'Tout';
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  final _categories = ['Tout', 'Dev Web', 'Mobile', 'Design', 'Marketing', 'Rédaction', 'Data'];

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
    Future.microtask(() {
      context.read<DemandeProvider>().loadDemandes();
      context.read<PropositionProvider>().loadMyPropositions();
      _loadEvals();
      _loadAbo();
    });
  }

  Future<void> _loadEvals() async {
    final auth = context.read<AuthProvider>();
    if (auth.user?.freelancer != null) {
      try {
        _evals = await EvaluationService.getForFreelancer(auth.user!.freelancer!.id);
        if (mounted) setState(() {});
      } catch (_) {}
    }
  }

  Future<void> _loadAbo() async {
    try {
      _abo = await AbonnementService.getActive();
      if (mounted) setState(() {});
    } catch (_) {}
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0xFF0A1128), Color(0xFF1B2845), Color(0xFF0D47A1)],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: Column(children: [
              _buildHeader(),
              Expanded(
                child: IndexedStack(index: _tab, children: [
                  _dashboardTab(),
                  _demandesTab(),
                  _propositionsTab(),
                  _evalsTab(),
                  _profileTab(),
                ]),
              ),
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
        // Avatar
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
                (user?.nom ?? 'F')[0].toUpperCase(),
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold))),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Bonjour, ${user?.prenom ?? user?.nom ?? "Freelancer"} 👋',
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
          Text(user?.freelancer?.specialites?.isNotEmpty == true
              ? user!.freelancer!.specialites!.first.nom
              : 'Freelancer',
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
        ])),
        // Notifications
        _headerIcon(Icons.notifications_rounded, badge: 3),
        const SizedBox(width: 8),
        // Settings
        _headerIcon(Icons.settings_rounded, onTap: () => Navigator.pushNamed(context, '/profile')),
      ]),
    );
  }

  Widget _headerIcon(IconData icon, {int badge = 0, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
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
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════
  // 🏠 TAB 0: DASHBOARD
  // ═══════════════════════════════════════════
  Widget _dashboardTab() {
    final auth = context.watch<AuthProvider>();
    final pp = context.watch<PropositionProvider>();
    final accepted = pp.propositions.where((p) => p.accepted).length;
    final refused = pp.propositions.where((p) => !p.accepted && p.id != null).length - accepted;
    final avgNote = _evals.isEmpty ? 0.0 : _evals.map((e) => e.note).reduce((a, b) => a + b) / _evals.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(children: [
        // 🧩 2. Infos Freelancer Card
        _buildInfoCard(auth, avgNote),
        const SizedBox(height: 16),

        // 🧩 3. Quick Stats
        _buildQuickStats(pp.propositions.length, accepted, refused < 0 ? 0 : refused, avgNote),
        const SizedBox(height: 16),

        // 🧩 Abonnement
        _buildAboCard(),
        const SizedBox(height: 16),

        // Quick actions
        Row(children: [
          _quickAction('Demandes', Icons.search_rounded, const Color(0xFF1E88E5), () => setState(() => _tab = 1)),
          const SizedBox(width: 12),
          _quickAction('Propositions', Icons.send_rounded, const Color(0xFF4CAF50), () => setState(() => _tab = 2)),
          const SizedBox(width: 12),
          _quickAction('Évaluations', Icons.star_rounded, const Color(0xFFFF8F00), () => setState(() => _tab = 3)),
        ]),
        const SizedBox(height: 24),
      ]),
    );
  }

  Widget _buildInfoCard(AuthProvider auth, double avgNote) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (ctx, val, _) => Transform.scale(
        scale: 0.9 + (val * 0.1),
        child: Opacity(
          opacity: val,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(colors: [
                const Color(0xFF1E88E5).withOpacity(0.2),
                const Color(0xFF1565C0).withOpacity(0.1)]),
              border: Border.all(color: const Color(0xFF1E88E5).withOpacity(0.2))),
            child: Row(children: [
              Container(
                width: 60, height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [Color(0xFF1E88E5), Color(0xFF1565C0)]),
                  boxShadow: [BoxShadow(color: const Color(0xFF1E88E5).withOpacity(0.3), blurRadius: 15)]),
                child: Center(child: Text(
                  (auth.user?.nom ?? 'F')[0].toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold))),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(auth.user?.fullName ?? 'Freelancer',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 16),
                  const SizedBox(width: 4),
                  Text('${avgNote.toStringAsFixed(1)} / 5',
                    style: const TextStyle(color: Color(0xFFFFB300), fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 8),
                  Text('(${_evals.length} avis)',
                    style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
                ]),
              ])),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStats(int total, int accepted, int refused, double note) {
    return Row(children: [
      _statCard('Envoyées', '$total', Icons.send_rounded, const Color(0xFF42A5F5)),
      const SizedBox(width: 10),
      _statCard('Gagnés', '$accepted', Icons.check_circle_rounded, const Color(0xFF4CAF50)),
      const SizedBox(width: 10),
      _statCard('Refusés', '$refused', Icons.cancel_rounded, const Color(0xFFEF5350)),
      const SizedBox(width: 10),
      _statCard('Rating', note.toStringAsFixed(1), Icons.star_rounded, const Color(0xFFFFB300)),
    ]);
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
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
          Text(label, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 9),
            textAlign: TextAlign.center),
        ]),
      ),
    );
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
    return Expanded(
      child: GestureDetector(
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
          ]),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════
  // 🔍 TAB 1: DEMANDES
  // ═══════════════════════════════════════════
  Widget _demandesTab() {
    return Consumer<DemandeProvider>(builder: (ctx, dp, _) {
      if (dp.isLoading) return const Center(child: CircularProgressIndicator(color: Color(0xFF1E88E5)));
      final filtered = dp.demandes.where((d) =>
        d.description.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
      return Column(children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: Colors.white.withOpacity(0.07),
              border: Border.all(color: Colors.white.withOpacity(0.1))),
            child: Row(children: [
              Icon(Icons.search_rounded, color: Colors.white.withOpacity(0.4), size: 20),
              const SizedBox(width: 10),
              Expanded(child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Rechercher une demande...',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14),
                  border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 14)))),
            ]),
          ),
        ),
        // Categories
        SizedBox(
          height: 36,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _categories.length,
            itemBuilder: (ctx, i) {
              final cat = _categories[i];
              final sel = _filterCategorie == cat;
              return GestureDetector(
                onTap: () => setState(() => _filterCategorie = cat),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: sel ? const Color(0xFF1E88E5) : Colors.white.withOpacity(0.06),
                    border: Border.all(color: sel ? const Color(0xFF1E88E5) : Colors.white.withOpacity(0.1))),
                  child: Center(child: Text(cat,
                    style: TextStyle(color: sel ? Colors.white : Colors.white.withOpacity(0.5),
                      fontSize: 12, fontWeight: sel ? FontWeight.w700 : FontWeight.w500))),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        // Liste
        Expanded(
          child: filtered.isEmpty
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.search_off_rounded, size: 48, color: Colors.white.withOpacity(0.2)),
                  const SizedBox(height: 12),
                  Text('Aucune demande trouvée', style: TextStyle(color: Colors.white.withOpacity(0.4)))]))
              : RefreshIndicator(
                  color: const Color(0xFF1E88E5),
                  onRefresh: () => dp.loadDemandes(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) => _demandeCard(filtered[i], i)),
                ),
        ),
      ]);
    });
  }

  Widget _demandeCard(dynamic d, int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (index * 80)),
      curve: Curves.easeOutCubic,
      builder: (ctx, val, _) => Transform.translate(
        offset: Offset(0, 20 * (1 - val)),
        child: Opacity(
          opacity: val,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white.withOpacity(0.06),
              border: Border.all(color: Colors.white.withOpacity(0.08))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: const Color(0xFF1E88E5).withOpacity(0.2)),
                  child: Center(child: Text(
                    (d.client?.utilisateur?.nom ?? 'C')[0].toUpperCase(),
                    style: const TextStyle(color: Color(0xFF64B5F6), fontSize: 14, fontWeight: FontWeight.bold))),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(d.client?.utilisateur?.fullName ?? 'Client',
                  style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12))),
                Text(d.datePublication ?? '', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 10)),
              ]),
              const SizedBox(height: 10),
              Text(d.description, maxLines: 3, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500, height: 1.4)),
              const SizedBox(height: 12),
              Row(children: [
                if (d.budget != null) _tag('💰 ${d.budget} DA', const Color(0xFF4CAF50)),
                if (d.deadline != null) ...[const SizedBox(width: 8), _tag('⏳ ${d.deadline}', const Color(0xFFFF8F00))],
              ]),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: SizedBox(height: 38, child: OutlinedButton(
                  onPressed: () => Navigator.pushNamed(context, '/demande-detail', arguments: d.id),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF64B5F6),
                    side: BorderSide(color: const Color(0xFF64B5F6).withOpacity(0.3)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  child: const Text('Voir détails', style: TextStyle(fontSize: 12))))),
                const SizedBox(width: 10),
                Expanded(child: SizedBox(height: 38, child: ElevatedButton.icon(
                  onPressed: () => _showPostulerDialog(d.id),
                  icon: const Icon(Icons.send_rounded, size: 14),
                  label: const Text('Postuler', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E88E5),
                    foregroundColor: Colors.white,
                    elevation: 4, shadowColor: const Color(0xFF1E88E5).withOpacity(0.3),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)))))),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _tag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: color.withOpacity(0.12),
        border: Border.all(color: color.withOpacity(0.25))),
      child: Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }

  // 📤 Popup Postuler
  void _showPostulerDialog(int demandeId) {
    final msgCtrl = TextEditingController();
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: const Color(0xFF1B2845),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 24, right: 24, top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4,
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          const Text('Envoyer une proposition',
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          TextField(
            controller: msgCtrl, maxLines: 4,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Décrivez votre expérience et pourquoi vous êtes le bon choix...',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 13),
              filled: true, fillColor: Colors.white.withOpacity(0.05),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFF1E88E5))))),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, height: 50, child: ElevatedButton.icon(
            onPressed: () async {
              final ok = await context.read<PropositionProvider>().postuler(demandeId);
              if (ok && mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: const Text('Proposition envoyée ! 🎉'),
                  backgroundColor: const Color(0xFF4CAF50), behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
              }
            },
            icon: const Icon(Icons.send_rounded),
            label: const Text('Envoyer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E88E5), foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))))),
        ]),
      ),
    );
  }

  // ═══════════════════════════════════════════
  // 📤 TAB 2: PROPOSITIONS
  // ═══════════════════════════════════════════
  Widget _propositionsTab() {
    return Consumer<PropositionProvider>(builder: (ctx, pp, _) {
      if (pp.isLoading) return const Center(child: CircularProgressIndicator(color: Color(0xFF1E88E5)));
      if (pp.propositions.isEmpty) return _emptyState(Icons.send_rounded, 'Aucune proposition', 'Postulez aux demandes disponibles');
      return RefreshIndicator(
        color: const Color(0xFF1E88E5),
        onRefresh: () => pp.loadMyPropositions(),
        child: ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: pp.propositions.length,
          itemBuilder: (ctx, i) {
            final p = pp.propositions[i];
            final statusColor = p.accepted ? const Color(0xFF4CAF50) : const Color(0xFFFF8F00);
            final statusText = p.accepted ? 'Acceptée' : 'En attente';
            final statusIcon = p.accepted ? Icons.check_circle_rounded : Icons.schedule_rounded;
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: Duration(milliseconds: 400 + (i * 80)),
              curve: Curves.easeOutCubic,
              builder: (ctx, val, _) => Opacity(
                opacity: val,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: Colors.white.withOpacity(0.06),
                    border: Border.all(color: statusColor.withOpacity(0.15))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(p.demande?.description ?? 'Demande #${p.demandeId}',
                        maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: statusColor.withOpacity(0.12),
                          border: Border.all(color: statusColor.withOpacity(0.3))),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(statusIcon, color: statusColor, size: 12),
                          const SizedBox(width: 4),
                          Text(statusText, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.w700)),
                        ]),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Text('Envoyée le ${p.dateProposition ?? "N/A"}',
                      style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 11)),
                  ]),
                ),
              ),
            );
          },
        ),
      );
    });
  }

  // ═══════════════════════════════════════════
  // ⭐ TAB 3: ÉVALUATIONS
  // ═══════════════════════════════════════════
  Widget _evalsTab() {
    if (_evals.isEmpty) return _emptyState(Icons.star_rounded, 'Aucune évaluation', 'Vos clients vous évalueront après chaque projet');
    final avg = _evals.map((e) => e.note).reduce((a, b) => a + b) / _evals.length;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        // Note moyenne card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(colors: [
              const Color(0xFFFF8F00).withOpacity(0.15),
              const Color(0xFFFF6F00).withOpacity(0.05)]),
            border: Border.all(color: const Color(0xFFFF8F00).withOpacity(0.2))),
          child: Row(children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: avg),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeOutCubic,
              builder: (ctx, val, _) => Text(val.toStringAsFixed(1),
                style: const TextStyle(color: Color(0xFFFFB300), fontSize: 48, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 16),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: List.generate(5, (i) =>
                Icon(i < avg.round() ? Icons.star_rounded : Icons.star_border_rounded,
                  color: const Color(0xFFFFB300), size: 22))),
              const SizedBox(height: 4),
              Text('Note moyenne', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
              Text('${_evals.length} évaluations', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 11)),
            ]),
          ]),
        ),
        const SizedBox(height: 16),
        // Liste évaluations
        ..._evals.asMap().entries.map((entry) {
          final i = entry.key;
          final e = entry.value;
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: Duration(milliseconds: 400 + (i * 100)),
            curve: Curves.easeOutCubic,
            builder: (ctx, val, _) => Opacity(
              opacity: val,
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: Colors.white.withOpacity(0.06),
                  border: Border.all(color: Colors.white.withOpacity(0.08))),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: const LinearGradient(colors: [Color(0xFFFF8F00), Color(0xFFFF6F00)])),
                    child: Center(child: Text('${e.note}',
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: List.generate(5, (j) =>
                      Icon(j < e.note ? Icons.star_rounded : Icons.star_border_rounded,
                        color: const Color(0xFFFFB300), size: 16))),
                    if (e.commentaire != null) ...[
                      const SizedBox(height: 6),
                      Text('"${e.commentaire}"',
                        style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13,
                          fontStyle: FontStyle.italic, height: 1.4)),
                    ],
                    const SizedBox(height: 4),
                    Text(e.dateEvaluation ?? '', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 10)),
                  ])),
                ]),
              ),
            ),
          );
        }),
      ]),
    );
  }

  // ═══════════════════════════════════════════
  // 👤 TAB 4: PROFIL (mini)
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
          child: Center(child: Text((u?.nom ?? 'F')[0].toUpperCase(),
            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold))),
        ),
        const SizedBox(height: 16),
        Text(u?.fullName ?? '', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        _profileRow(Icons.email_rounded, 'Email', u?.email ?? ''),
        _profileRow(Icons.badge_rounded, 'Rôle', u?.role ?? ''),
        _profileRow(Icons.calendar_today_rounded, 'Inscription', u?.dateInscription ?? ''),
        const SizedBox(height: 24),
        _profileAction('Modifier le profil', Icons.edit_rounded, () => Navigator.pushNamed(context, '/profile')),
        _profileAction('Mes spécialités', Icons.category_rounded, () => Navigator.pushNamed(context, '/specialites')),
        _profileAction('Se déconnecter', Icons.logout_rounded, () async {
          await auth.logout();
          if (mounted) Navigator.pushReplacementNamed(context, '/');
        }, danger: true),
      ]),
    );
  }

  Widget _profileRow(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white.withOpacity(0.06),
        border: Border.all(color: Colors.white.withOpacity(0.08))),
      child: Row(children: [
        Icon(icon, color: const Color(0xFF64B5F6), size: 18),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13)),
        const Spacer(),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  Widget _profileAction(String label, IconData icon, VoidCallback onTap, {bool danger = false}) {
    final color = danger ? const Color(0xFFEF5350) : const Color(0xFF64B5F6);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: color.withOpacity(0.06),
          border: Border.all(color: color.withOpacity(0.15))),
        child: Row(children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w600)),
          const Spacer(),
          Icon(Icons.chevron_right_rounded, color: color.withOpacity(0.5), size: 18),
        ]),
      ),
    );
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
        _navItem(1, Icons.search_rounded, 'Demandes'),
        _navItem(2, Icons.send_rounded, 'Propositions'),
        _navItem(3, Icons.star_rounded, 'Évaluations'),
        _navItem(4, Icons.person_rounded, 'Profil'),
      ]),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final active = _tab == index;
    return Expanded(
      child: GestureDetector(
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
            Text(label,
              style: TextStyle(
                color: active ? const Color(0xFF1E88E5) : Colors.white.withOpacity(0.3),
                fontSize: 9, fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
          ]),
        ),
      ),
    );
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