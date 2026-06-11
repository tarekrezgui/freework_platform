import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/api_service.dart';

// ── THEME CONSTANTS ───────────────────────────────────────────────────
const kIndigoDark  = Color(0xFF1E1B4B);
const kIndigo      = Color(0xFF3730A3);
const kIndigoMed   = Color(0xFF4F46E5);
const kIndigoLight = Color(0xFF818CF8);
const kIndigoSoft  = Color(0xFFEEF2FF);
const kBg          = Color(0xFFF8F9FF);
const kSurface     = Color(0xFFFFFFFF);
const kText1       = Color(0xFF111827);
const kText2       = Color(0xFF374151);
const kSuccess     = Color(0xFF059669);

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _showFreelancers = true;
  List<dynamic> _freelancers = [];
  List<dynamic> _demandes    = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final fRes = await ApiService.getFreelancers();
      final dRes = await ApiService.getDemandes();
      if (mounted) {
        setState(() {
          _freelancers = fRes['data'] ?? [];
          _demandes    = dRes['data'] ?? [];
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF2D2A6E), kIndigoDark, Color(0xFF1a1840)],
          ),
        ),
        child: Stack(
          children: [
            // ── BLOB 1 top right ──
            Positioned(
              top: -80, right: -70,
              child: _Blob(size: 260, color: kIndigoMed.withValues(alpha: 0.45)),
            ),
            // ── BLOB 2 bottom left ──
            Positioned(
              bottom: 100, left: -60,
              child: _Blob(size: 200, color: kIndigo.withValues(alpha: 0.4)),
            ),
            // ── BLOB 3 middle right ──
            Positioned(
              top: 240, right: -30,
              child: _Blob(size: 130, color: kIndigoLight.withValues(alpha: 0.3)),
            ),
            // ── CONTENT ──
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Logo + brand
                  FadeInDown(
                    duration: const Duration(milliseconds: 600),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: Row(
                        children: [
                          Container(
                            width: 42, height: 42,
                            decoration: BoxDecoration(
                              color: kIndigo,
                              shape: BoxShape.circle,
                              border: Border.all(color: kIndigoLight, width: 1.5),
                            ),
                            child: Center(
                              child: Text('FW',
                                style: GoogleFonts.inter(
                                  fontSize: 13, fontWeight: FontWeight.w800,
                                  color: Colors.white, letterSpacing: -0.5,
                                )),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('FreeWork DZ',
                                style: GoogleFonts.inter(
                                  fontSize: 15, fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                )),
                              Text('Algerian Freelance Marketplace',
                                style: GoogleFonts.inter(
                                  fontSize: 9, color: kIndigoLight,
                                )),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Hero text
                  FadeInLeft(
                    duration: const Duration(milliseconds: 700),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Find Talent.\nLand Projects.',
                            style: GoogleFonts.inter(
                              fontSize: 28, fontWeight: FontWeight.w800,
                              color: Colors.white, height: 1.15,
                            )),
                          const SizedBox(height: 8),
                          Text("Algeria's #1 platform connecting\nfreelancers and clients.",
                            style: GoogleFonts.inter(
                              fontSize: 12, color: kIndigoLight, height: 1.5,
                            )),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Toggle
                  FadeInUp(
                    duration: const Duration(milliseconds: 700),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            _ToggleBtn(
                              label: 'Find Freelancers',
                              active: _showFreelancers,
                              onTap: () => setState(() => _showFreelancers = true),
                            ),
                            _ToggleBtn(
                              label: 'Browse Jobs',
                              active: !_showFreelancers,
                              onTap: () => setState(() => _showFreelancers = false),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Cards
                  Expanded(
                    child: _loading
                        ? const Center(child: CircularProgressIndicator(color: kIndigoLight))
                        : AnimatedSwitcher(
                            duration: const Duration(milliseconds: 350),
                            transitionBuilder: (child, animation) => SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0.3, 0),
                                end: Offset.zero,
                              ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
                              child: FadeTransition(opacity: animation, child: child),
                            ),
                            child: _showFreelancers
                                ? _FreelancerCards(
                                    key: const ValueKey('freelancers'),
                                    freelancers: _freelancers,
                                  )
                                : _JobCards(
                                    key: const ValueKey('jobs'),
                                    demandes: _demandes,
                                  ),
                          ),
                  ),

                  // Bottom buttons
                  FadeInUp(
                    duration: const Duration(milliseconds: 800),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      child: Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => Navigator.pushNamed(context, '/register'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kIndigoMed,
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                elevation: 0,
                              ),
                              child: Text('Get Started — Register',
                                style: GoogleFonts.inter(
                                  fontSize: 14, fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                )),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () => Navigator.pushNamed(context, '/login'),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.2),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text('Sign In',
                                style: GoogleFonts.inter(
                                  fontSize: 14, fontWeight: FontWeight.w600,
                                  color: kIndigoLight,
                                )),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── TOGGLE BUTTON ─────────────────────────────────────────────────────
class _ToggleBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ToggleBtn({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(label,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: active ? kIndigoDark : Colors.white.withValues(alpha: 0.5),
              )),
          ),
        ),
      ),
    );
  }
}

// ── BLOB WIDGET ───────────────────────────────────────────────────────
class _Blob extends StatelessWidget {
  final double size;
  final Color color;
  const _Blob({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

// ── FREELANCER CARDS ──────────────────────────────────────────────────
class _FreelancerCards extends StatelessWidget {
  final List<dynamic> freelancers;
  const _FreelancerCards({super.key, required this.freelancers});

  @override
  Widget build(BuildContext context) {
    if (freelancers.isEmpty) {
      return Center(
        child: Text('No freelancers yet',
          style: GoogleFonts.inter(color: kIndigoLight, fontSize: 13)),
      );
    }
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: 20, right: 8),
      itemCount: freelancers.length,
      itemBuilder: (context, i) {
        final f = freelancers[i];
        final isLast = i == freelancers.length - 1;
        return GestureDetector(
          onTap: () => _showFreelancerSheet(context, f['id']),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: i == 0 ? 1.0 : 0.6,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.72,
              margin: EdgeInsets.only(right: isLast ? 0 : 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.07),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: _FreelancerCardContent(freelancer: f),
            ),
          ),
        );
      },
    );
  }

  void _showFreelancerSheet(BuildContext context, int id) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FreelancerDetailSheet(freelancerId: id),
    );
  }
}

// ── FREELANCER CARD CONTENT ───────────────────────────────────────────
class _FreelancerCardContent extends StatelessWidget {
  final Map<String, dynamic> freelancer;
  const _FreelancerCardContent({required this.freelancer});

  String _initials(String? nom) {
    if (nom == null || nom.isEmpty) return '?';
    final parts = nom.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return nom[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final utilisateur = freelancer['utilisateur'] as Map<String, dynamic>?;
    final nom = utilisateur?['nom'] ?? 'Freelancer';
    final prenom = utilisateur?['prenom'] ?? '';
    final fullName = prenom.isNotEmpty ? '$prenom $nom' : nom;
    final note = (freelancer['note_moyenne'] ?? 0).toDouble();
    final photo = freelancer['photo_profil'];
    final specialites = (freelancer['specialites'] as List<dynamic>?) ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Avatar
            Container(
              width: 46, height: 46,
              decoration: BoxDecoration(
                color: kIndigo,
                shape: BoxShape.circle,
                border: Border.all(color: kIndigoLight, width: 2),
              ),
              child: photo != null
                  ? ClipOval(child: CachedNetworkImage(
                      imageUrl: 'http://127.0.0.1:8000/storage/$photo',
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Center(
                        child: Text(_initials(fullName),
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ))
                  : Center(
                      child: Text(_initials(fullName),
                        style: GoogleFonts.inter(
                          color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700,
                        )),
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(fullName,
                    style: GoogleFonts.inter(
                      fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(utilisateur?['role'] ?? 'Freelancer',
                    style: GoogleFonts.inter(fontSize: 10, color: kIndigoLight)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Verified badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: kSuccess.withValues(alpha: 0.15),
            border: Border.all(color: kSuccess.withValues(alpha: 0.4)),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.verified, size: 10, color: Color(0xFF34D399)),
              const SizedBox(width: 3),
              Text('VERIFIED',
                style: GoogleFonts.inter(
                  fontSize: 8, fontWeight: FontWeight.w700, color: const Color(0xFF34D399),
                )),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Rating
        Row(
          children: [
            ...List.generate(5, (i) => Icon(
              i < note.round() ? Icons.star : Icons.star_border,
              size: 12, color: const Color(0xFFFCD34D),
            )),
            const SizedBox(width: 4),
            Text(note.toStringAsFixed(1),
              style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFFFCD34D))),
          ],
        ),
        const SizedBox(height: 8),
        // Speciality tags
        if (specialites.isNotEmpty)
          Wrap(
            spacing: 4, runSpacing: 4,
            children: specialites.take(3).map((s) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(s['nom'] ?? '',
                style: GoogleFonts.inter(fontSize: 8, color: const Color(0xFFC7D2FE))),
            )).toList(),
          ),
        const Spacer(),
        // CTA
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: kIndigo,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text('View Profile',
              style: GoogleFonts.inter(
                fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white,
              )),
          ),
        ),
      ],
    );
  }
}

// ── JOB CARDS ─────────────────────────────────────────────────────────
class _JobCards extends StatelessWidget {
  final List<dynamic> demandes;
  const _JobCards({super.key, required this.demandes});

  @override
  Widget build(BuildContext context) {
    if (demandes.isEmpty) {
      return Center(
        child: Text('No jobs posted yet',
          style: GoogleFonts.inter(color: kIndigoLight, fontSize: 13)),
      );
    }
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: 20, right: 8),
      itemCount: demandes.length,
      itemBuilder: (context, i) {
        final d = demandes[i];
        final isLast = i == demandes.length - 1;
        return GestureDetector(
          onTap: () => _showJobSheet(context, d),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: i == 0 ? 1.0 : 0.6,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.72,
              margin: EdgeInsets.only(right: isLast ? 0 : 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.07),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: _JobCardContent(demande: d),
            ),
          ),
        );
      },
    );
  }

  void _showJobSheet(BuildContext context, Map<String, dynamic> demande) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _JobDetailSheet(demande: demande),
    );
  }
}

// ── JOB CARD CONTENT ──────────────────────────────────────────────────
class _JobCardContent extends StatelessWidget {
  final Map<String, dynamic> demande;
  const _JobCardContent({required this.demande});

  @override
  Widget build(BuildContext context) {
    final client = demande['client'] as Map<String, dynamic>?;
    final utilisateur = client?['utilisateur'] as Map<String, dynamic>?;
    final clientName = utilisateur?['nom'] ?? 'Client';
    final budget = demande['budget'];
    final deadline = demande['deadline'];
    final description = demande['description'] ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Status badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: kSuccess.withValues(alpha: 0.15),
            border: Border.all(color: kSuccess.withValues(alpha: 0.4)),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 5, height: 5,
                decoration: const BoxDecoration(
                  color: Color(0xFF34D399), shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text('OPEN',
                style: GoogleFonts.inter(
                  fontSize: 8, fontWeight: FontWeight.w700,
                  color: const Color(0xFF34D399),
                )),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Title / description
        Text(
          description.length > 60 ? '${description.substring(0, 60)}...' : description,
          style: GoogleFonts.inter(
            fontSize: 13, fontWeight: FontWeight.w700,
            color: Colors.white, height: 1.3,
          ),
        ),
        const SizedBox(height: 10),
        // Budget + deadline row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              budget != null ? '${budget.toString()} DZD' : 'Budget TBD',
              style: GoogleFonts.inter(
                fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white,
              ),
            ),
            Text(
              deadline != null ? deadline.toString().substring(0, 10) : '',
              style: GoogleFonts.inter(fontSize: 9, color: kIndigoLight),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Client row
        Row(
          children: [
            Container(
              width: 20, height: 20,
              decoration: const BoxDecoration(
                color: kIndigoMed, shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  clientName.isNotEmpty ? clientName[0].toUpperCase() : 'C',
                  style: GoogleFonts.inter(
                    color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text('Posted by $clientName',
              style: GoogleFonts.inter(fontSize: 9, color: kIndigoLight)),
          ],
        ),
        const Spacer(),
        // CTA
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: kIndigo,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text('View Details',
              style: GoogleFonts.inter(
                fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white,
              )),
          ),
        ),
      ],
    );
  }
}

// ── FREELANCER DETAIL BOTTOM SHEET ────────────────────────────────────
class _FreelancerDetailSheet extends StatefulWidget {
  final int freelancerId;
  const _FreelancerDetailSheet({required this.freelancerId});

  @override
  State<_FreelancerDetailSheet> createState() => _FreelancerDetailSheetState();
}

class _FreelancerDetailSheetState extends State<_FreelancerDetailSheet> {
  Map<String, dynamic>? _freelancer;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await ApiService.getFreelancer(widget.freelancerId);
      if (mounted) setState(() { _freelancer = data; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _initials(String? nom) {
    if (nom == null || nom.isEmpty) return '?';
    final parts = nom.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return nom[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: kBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: kIndigo))
            : _freelancer == null
                ? Center(
                    child: Text('Could not load profile',
                      style: GoogleFonts.inter(color: kText2)))
                : _buildContent(controller),
      ),
    );
  }

  Widget _buildContent(ScrollController controller) {
    final f = _freelancer!;
    final utilisateur = f['utilisateur'] as Map<String, dynamic>?;
    final nom = utilisateur?['nom'] ?? '';
    final prenom = utilisateur?['prenom'] ?? '';
    final fullName = prenom.isNotEmpty ? '$prenom $nom' : nom;
    final bio = f['bio'] ?? '';
    final note = (f['note_moyenne'] ?? 0).toDouble();
    final photo = f['photo_profil'];
    final specialites = (f['specialites'] as List<dynamic>?) ?? [];
    final evaluations = (f['evaluations'] as List<dynamic>?) ?? [];

    return ListView(
      controller: controller,
      children: [
        // Handle bar
        Center(
          child: Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        // Header
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [kIndigoDark, kIndigo],
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Avatar
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  color: kIndigoMed,
                  shape: BoxShape.circle,
                  border: Border.all(color: kIndigoLight, width: 2.5),
                ),
                child: photo != null
                    ? ClipOval(child: CachedNetworkImage(
                        imageUrl: 'http://127.0.0.1:8000/storage/$photo',
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Center(
                          child: Text(_initials(fullName),
                            style: const TextStyle(
                              color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold,
                            )),
                        ),
                      ))
                    : Center(
                        child: Text(_initials(fullName),
                          style: GoogleFonts.inter(
                            color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700,
                          )),
                      ),
              ),
              const SizedBox(height: 12),
              Text(fullName,
                style: GoogleFonts.inter(
                  fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white,
                )),
              const SizedBox(height: 4),
              // Rating row
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ...List.generate(5, (i) => Icon(
                    i < note.round() ? Icons.star : Icons.star_border,
                    size: 14, color: const Color(0xFFFCD34D),
                  )),
                  const SizedBox(width: 6),
                  Text('${note.toStringAsFixed(1)} · ${evaluations.length} reviews',
                    style: GoogleFonts.inter(fontSize: 11, color: kIndigoLight)),
                ],
              ),
              const SizedBox(height: 12),
              // Stats row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _StatChip(label: 'Reviews', value: '${evaluations.length}'),
                  _StatChip(label: 'Rating', value: note.toStringAsFixed(1)),
                  _StatChip(label: 'Skills', value: '${specialites.length}'),
                ],
              ),
            ],
          ),
        ),
        // Body
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Bio
              if (bio.isNotEmpty) ...[
                Text('About',
                  style: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.w700, color: kText1,
                  )),
                const SizedBox(height: 8),
                Text(bio,
                  style: GoogleFonts.inter(
                    fontSize: 13, color: kText2, height: 1.5,
                  )),
                const SizedBox(height: 20),
              ],
              // Specialities
              if (specialites.isNotEmpty) ...[
                Text('Specialities',
                  style: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.w700, color: kText1,
                  )),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6, runSpacing: 6,
                  children: specialites.map((s) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: kIndigoSoft,
                      border: Border.all(color: const Color(0xFFE0E7FF)),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(s['nom'] ?? '',
                      style: GoogleFonts.inter(
                        fontSize: 11, fontWeight: FontWeight.w600, color: kIndigo,
                      )),
                  )).toList(),
                ),
                const SizedBox(height: 20),
              ],
              // Evaluations
              if (evaluations.isNotEmpty) ...[
                Text('Reviews',
                  style: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.w700, color: kText1,
                  )),
                const SizedBox(height: 10),
                ...evaluations.take(3).map((e) => _EvaluationTile(evaluation: e)),
              ],
              const SizedBox(height: 16),
              // CTA
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/login');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kIndigo,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: Text('Sign in to Contact',
                    style: GoogleFonts.inter(
                      fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white,
                    )),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── JOB DETAIL BOTTOM SHEET ───────────────────────────────────────────
class _JobDetailSheet extends StatelessWidget {
  final Map<String, dynamic> demande;
  const _JobDetailSheet({required this.demande});

  @override
  Widget build(BuildContext context) {
    final client = demande['client'] as Map<String, dynamic>?;
    final utilisateur = client?['utilisateur'] as Map<String, dynamic>?;
    final clientName = utilisateur?['nom'] ?? 'Client';
    final budget = demande['budget'];
    final deadline = demande['deadline'];
    final description = demande['description'] ?? '';
    final statut = demande['statut'] ?? 'ouverte';

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: kBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: ListView(
          controller: controller,
          children: [
            // Handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [kIndigoDark, kIndigo],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: kSuccess.withValues(alpha: 0.2),
                      border: Border.all(color: kSuccess.withValues(alpha: 0.5)),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(statut.toUpperCase(),
                      style: GoogleFonts.inter(
                        fontSize: 9, fontWeight: FontWeight.w700,
                        color: const Color(0xFF34D399),
                      )),
                  ),
                  const SizedBox(height: 12),
                  Text(description,
                    style: GoogleFonts.inter(
                      fontSize: 16, fontWeight: FontWeight.w700,
                      color: Colors.white, height: 1.3,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _InfoChip(
                        icon: Icons.attach_money,
                        label: budget != null ? '${budget.toString()} DZD' : 'TBD',
                      ),
                      const SizedBox(width: 10),
                      if (deadline != null)
                        _InfoChip(
                          icon: Icons.calendar_today,
                          label: deadline.toString().substring(0, 10),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            // Client info
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Posted by',
                    style: GoogleFonts.inter(
                      fontSize: 14, fontWeight: FontWeight.w700, color: kText1,
                    )),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: const BoxDecoration(
                          color: kIndigoMed, shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            clientName.isNotEmpty ? clientName[0].toUpperCase() : 'C',
                            style: GoogleFonts.inter(
                              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(clientName,
                            style: GoogleFonts.inter(
                              fontSize: 14, fontWeight: FontWeight.w700, color: kText1,
                            )),
                          Text('Client',
                            style: GoogleFonts.inter(fontSize: 11, color: kText2)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/login');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kIndigo,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: Text('Sign in to Apply',
                        style: GoogleFonts.inter(
                          fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white,
                        )),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── HELPER WIDGETS ────────────────────────────────────────────────────
class _StatChip extends StatelessWidget {
  final String label, value;
  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
          style: GoogleFonts.inter(
            fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white,
          )),
        Text(label,
          style: GoogleFonts.inter(fontSize: 9, color: kIndigoLight)),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: kIndigoLight),
          const SizedBox(width: 5),
          Text(label,
            style: GoogleFonts.inter(fontSize: 10, color: Colors.white)),
        ],
      ),
    );
  }
}

class _EvaluationTile extends StatelessWidget {
  final Map<String, dynamic> evaluation;
  const _EvaluationTile({required this.evaluation});

  @override
  Widget build(BuildContext context) {
    final client = evaluation['client'] as Map<String, dynamic>?;
    final utilisateur = client?['utilisateur'] as Map<String, dynamic>?;
    final nom = utilisateur?['nom'] ?? 'Client';
    final note = evaluation['note'] ?? 0;
    final commentaire = evaluation['commentaire'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kSurface,
        border: Border.all(color: const Color(0xFFE0E7FF)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(nom,
                style: GoogleFonts.inter(
                  fontSize: 12, fontWeight: FontWeight.w700, color: kText1,
                )),
              Row(
                children: List.generate(5, (i) => Icon(
                  i < note ? Icons.star : Icons.star_border,
                  size: 12, color: const Color(0xFFFCD34D),
                )),
              ),
            ],
          ),
          if (commentaire.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(commentaire,
              style: GoogleFonts.inter(fontSize: 11, color: kText2, height: 1.4)),
          ],
        ],
      ),
    );
  }
}