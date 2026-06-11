import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';
import '../../models/proposition.dart';

class MyPropositionsScreen extends StatefulWidget {
  const MyPropositionsScreen({super.key});

  @override
  State<MyPropositionsScreen> createState() => _MyPropositionsScreenState();
}

class _MyPropositionsScreenState extends State<MyPropositionsScreen> {
  // Your exact aesthetic colors
  static const Color _navy = Color(0xFF1E3A8A);
  static const Color _orange = Color(0xFFFF6B35);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _ink = Color(0xFF0F172A);
  static const Color _muted = Color(0xFF64748B);
  static const Color _border = Color(0xFFE2E8F0);
  static const Color _bg = Color(0xFFF0F4FF);
  static const Color _success = Color(0xFF16A34A);
  static const Color _warning = Color(0xFFFFB74D);

  List<Proposition> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final result = await ApiService.getMyPropositions();
      
      if (!mounted) return;

      if (result['success']) {
        final propositions = result['propositions'] as List;
        setState(() {
          _items = propositions.map((json) => Proposition.fromJson(json)).toList();
          _loading = false;
        });
      } else {
        setState(() {
          _loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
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
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 20, 0),
              child: Text(
                'Mes candidatures',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: _ink,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Content
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: _navy),
                    )
                  : _items.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: _load,
                          color: _navy,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                            itemCount: _items.length,
                            itemBuilder: (context, i) {
                              final p = _items[i];
                              return _PropositionCard(
                                proposition: p,
                                formatDate: _formatDate,
                                navy: _navy,
                                orange: _orange,
                                white: _white,
                                ink: _ink,
                                muted: _muted,
                                border: _border,
                                bg: _bg,
                                success: _success,
                                warning: _warning,
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: _navy.withAlpha(18),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.send_outlined,
                size: 40,
                color: _navy.withAlpha(102),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Aucune candidature',
              style: GoogleFonts.cormorantGaramond(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: _ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Vous n\'avez pas encore postulé à des offres',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: _muted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _PropositionCard extends StatelessWidget {
  final Proposition proposition;
  final String Function(String?) formatDate;
  final Color navy, orange, white, ink, muted, border, bg, success, warning;

  const _PropositionCard({
    required this.proposition,
    required this.formatDate,
    required this.navy,
    required this.orange,
    required this.white,
    required this.ink,
    required this.muted,
    required this.border,
    required this.bg,
    required this.success,
    required this.warning,
  });

  Color get _statusColor => proposition.accepted ? success : warning;
  Color get _statusBg => proposition.accepted 
      ? const Color(0xFFDCFCE7) 
      : const Color(0xFFFFF3E0);
  String get _statusText => proposition.accepted ? 'Acceptée' : 'En attente';

  @override
  Widget build(BuildContext context) {
    final demande = proposition.demande;
    final description = demande?['description'] ?? 'Offre sans titre';
    
    // Get client name from demande
    final client = demande?['client'];
    final clientUtilisateur = client?['utilisateur'];
    final clientNom = clientUtilisateur?['nom'] ?? 'Client';
    final clientPrenom = clientUtilisateur?['prenom'] ?? '';
    final fullClientName = clientPrenom.isNotEmpty ? '$clientPrenom $clientNom' : clientNom;
    
    // Get budget from demande
    final budget = demande?['budget'];
    final date = proposition.dateProposition;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: navy.withAlpha(15),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with description and status
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    description,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: ink,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _statusBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _statusText,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: _statusColor,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Client row
            Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: navy.withAlpha(18),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    fullClientName.isNotEmpty ? fullClientName[0].toUpperCase() : '?',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: navy,
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    fullClientName,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: muted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  Icons.access_time_outlined,
                  size: 12,
                  color: muted,
                ),
                const SizedBox(width: 3),
                Text(
                  formatDate(date),
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: muted,
                  ),
                ),
              ],
            ),

            // Budget chip
            if (budget != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: navy.withAlpha(18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.payments_outlined,
                      size: 12,
                      color: navy,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatPrice(budget),
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: navy,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // View details button
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () {
                // Navigate to demande details
                final demandeId = demande?['id'];
                if (demandeId != null) {
                  Navigator.pushNamed(
                    context,
                    '/demande-detail',
                    arguments: demandeId,
                  );
                }
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: navy.withAlpha(10),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.remove_red_eye_outlined,
                      color: navy,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Voir l\'offre',
                      style: GoogleFonts.inter(
                        color: navy,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatPrice(dynamic price) {
    if (price == null) return '';
    double doublePrice;
    if (price is int) {
      doublePrice = price.toDouble();
    } else if (price is double) {
      doublePrice = price;
    } else {
      doublePrice = double.tryParse(price.toString()) ?? 0;
    }
    return '${doublePrice.toStringAsFixed(0)} DA';
  }
}