import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/freelancer_provider.dart';

class FreelancerListScreen extends StatefulWidget {
  const FreelancerListScreen({super.key});
  @override
  State<FreelancerListScreen> createState() => _FreelancerListScreenState();
}

class _FreelancerListScreenState extends State<FreelancerListScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  String _search = '';
  String _filterSpec = 'Tout';
  final _specs = ['Tout', 'Dev Web', 'Mobile', 'Design', 'Marketing', 'Rédaction', 'Data'];

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
    Future.microtask(() => context.read<FreelancerProvider>().loadFreelancers());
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
            colors: [Color(0xFF0A1128), Color(0xFF1B2845), Color(0xFF1A237E)])),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: Column(children: [
              _buildTopBar(),
              const SizedBox(height: 12),
              _buildSearchBar(),
              const SizedBox(height: 8),
              _buildFilterChips(),
              const SizedBox(height: 8),
              Expanded(child: _buildList()),
            ]),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════
  // TOP BAR
  // ═══════════════════════════════════════════
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(children: [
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
        const Text('Freelancers', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
        const Spacer(),
        Consumer<FreelancerProvider>(builder: (ctx, fp, _) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF1E88E5).withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF1E88E5).withOpacity(0.2))),
          child: Text('${fp.freelancers.length} profils',
            style: const TextStyle(color: Color(0xFF64B5F6), fontSize: 12, fontWeight: FontWeight.w600)))),
      ]),
    );
  }

  // ═══════════════════════════════════════════
  // SEARCH BAR
  // ═══════════════════════════════════════════
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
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
            onChanged: (v) => setState(() => _search = v),
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Rechercher un freelancer...',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 14)))),
          if (_search.isNotEmpty)
            GestureDetector(
              onTap: () => setState(() => _search = ''),
              child: Icon(Icons.close_rounded, color: Colors.white.withOpacity(0.3), size: 18)),
        ]),
      ),
    );
  }

  // ═══════════════════════════════════════════
  // FILTER CHIPS
  // ═══════════════════════════════════════════
  Widget _buildFilterChips() {
    return SizedBox(
      height: 36,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _specs.length,
        itemBuilder: (ctx, i) {
          final spec = _specs[i];
          final sel = _filterSpec == spec;
          return GestureDetector(
            onTap: () => setState(() => _filterSpec = spec),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: sel ? const Color(0xFF1E88E5) : Colors.white.withOpacity(0.06),
                border: Border.all(
                  color: sel ? const Color(0xFF1E88E5) : Colors.white.withOpacity(0.1))),
              child: Center(child: Text(spec,
                style: TextStyle(
                  color: sel ? Colors.white : Colors.white.withOpacity(0.5),
                  fontSize: 12, fontWeight: sel ? FontWeight.w700 : FontWeight.w500)))),
          );
        },
      ),
    );
  }

  // ═══════════════════════════════════════════
  // FREELANCER LIST
  // ═══════════════════════════════════════════
  Widget _buildList() {
    return Consumer<FreelancerProvider>(builder: (ctx, fp, _) {
      if (fp.isLoading) {
        return const Center(child: CircularProgressIndicator(color: Color(0xFF1E88E5)));
      }

      final filtered = fp.freelancers.where((f) {
        final name = f.utilisateur?.fullName?.toLowerCase() ?? '';
        return name.contains(_search.toLowerCase());
      }).toList();

      if (filtered.isEmpty) {
        return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.person_search_rounded, size: 56, color: Colors.white.withOpacity(0.15)),
          const SizedBox(height: 16),
          Text('Aucun freelancer trouvé',
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text('Essayez une autre recherche',
            style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 13)),
        ]));
      }

      return RefreshIndicator(
        color: const Color(0xFF1E88E5),
        onRefresh: () => fp.loadFreelancers(),
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          itemCount: filtered.length,
          itemBuilder: (ctx, i) => _freelancerCard(filtered[i], i)),
      );
    });
  }

  Widget _freelancerCard(dynamic f, int index) {
    final name = f.utilisateur?.fullName ?? 'Freelancer';
    final note = f.noteMoyenne;
    final hasSpecs = f.specialites != null && f.specialites!.isNotEmpty;

    // Couleurs par index
    final colors = [
      const Color(0xFF1E88E5), const Color(0xFF4CAF50), const Color(0xFFE91E63),
      const Color(0xFF7C4DFF), const Color(0xFFFF8F00), const Color(0xFF00ACC1),
    ];
    final color = colors[index % colors.length];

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
            child: Row(children: [
              // Avatar
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [color, color.withOpacity(0.6)]),
                  boxShadow: [BoxShadow(color: color.withOpacity(0.25), blurRadius: 10)]),
                child: Center(child: Text(
                  name[0].toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)))),
              const SizedBox(width: 14),

              // Infos
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),

                // Stars
                Row(children: [
                  ...List.generate(5, (j) => Icon(
                    j < note.round() ? Icons.star_rounded : Icons.star_border_rounded,
                    color: const Color(0xFFFFB300), size: 16)),
                  const SizedBox(width: 6),
                  Text('${note.toStringAsFixed(1)}',
                    style: const TextStyle(color: Color(0xFFFFB300), fontSize: 12, fontWeight: FontWeight.w600)),
                ]),
                const SizedBox(height: 6),

                // Spécialités
                if (hasSpecs)
                  Wrap(spacing: 6, runSpacing: 4, children: f.specialites!.take(3).map<Widget>((s) =>
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: color.withOpacity(0.1),
                        border: Border.all(color: color.withOpacity(0.2))),
                      child: Text(s.nom,
                        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)))).toList()),

                if (f.bio != null && f.bio!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(f.bio!, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
                ],
              ])),

              // Bouton voir
              GestureDetector(
                onTap: () {
                  // Navigate to freelancer detail or evaluate
                  _showFreelancerDetail(f, color);
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: color.withOpacity(0.2))),
                  child: Icon(Icons.arrow_forward_rounded, color: color, size: 18)),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════
  // FREELANCER DETAIL POPUP
  // ═══════════════════════════════════════════
  void _showFreelancerDetail(dynamic f, Color color) {
    final name = f.utilisateur?.fullName ?? 'Freelancer';
    final note = f.noteMoyenne;
    final hasSpecs = f.specialites != null && f.specialites!.isNotEmpty;

    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: const Color(0xFF1B2845),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 24),

          // Avatar
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [color, color.withOpacity(0.6)]),
              boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 20)]),
            child: Center(child: Text(name[0].toUpperCase(),
              style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)))),
          const SizedBox(height: 16),

          // Nom
          Text(name, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),

          // Stars
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            ...List.generate(5, (j) => Icon(
              j < note.round() ? Icons.star_rounded : Icons.star_border_rounded,
              color: const Color(0xFFFFB300), size: 22)),
            const SizedBox(width: 8),
            Text('${note.toStringAsFixed(1)} / 5',
              style: const TextStyle(color: Color(0xFFFFB300), fontSize: 14, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 16),

          // Spécialités
          if (hasSpecs) ...[
            Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center,
              children: f.specialites!.map<Widget>((s) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: color.withOpacity(0.12),
                  border: Border.all(color: color.withOpacity(0.25))),
                child: Text(s.nom, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)))).toList()),
            const SizedBox(height: 16),
          ],

          // Bio
          if (f.bio != null && f.bio!.isNotEmpty) ...[
            Container(
              width: double.infinity, padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white.withOpacity(0.04)),
              child: Text(f.bio!, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13, height: 1.5))),
            const SizedBox(height: 16),
          ],

          
          // Bouton évaluer
          SizedBox(width: double.infinity, height: 48, child: ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamed(context, '/evaluation', arguments: f.id);
            },
            icon: const Icon(Icons.star_rounded, size: 18),
            label: const Text('Évaluer ce freelancer', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF8F00), foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))))),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.white.withOpacity(0.04)),
      child: Row(children: [
        Icon(icon, color: const Color(0xFF64B5F6), size: 18),
        const SizedBox(width: 10),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
        const Spacer(),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
      ]));
  }
}