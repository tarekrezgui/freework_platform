import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import '../../providers/auth_provider.dart';

// Define colors locally
const Color _navy = Color(0xFF1E3A8A);
const Color _orange = Color(0xFFFF6B35);
const Color _white = Color(0xFFFFFFFF);
const Color _ink = Color(0xFF0F172A);
const Color _muted = Color(0xFF64748B);
const Color _border = Color(0xFFE2E8F0);
const Color _bg = Color(0xFFF0F4FF);
const Color _error = Color(0xFFDC2626);
const Color _success = Color(0xFF16A34A);

class DemandeDetailScreen extends StatefulWidget {
  final int id;

  const DemandeDetailScreen({super.key, required this.id});

  @override
  State<DemandeDetailScreen> createState() => _DemandeDetailScreenState();
}

class _DemandeDetailScreenState extends State<DemandeDetailScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  bool _applying = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final result = await ApiService.getDemande(widget.id);
      if (result['success']) {
        setState(() {
          _data = result['demande'];
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
      }
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _apply() async {
    setState(() => _applying = true);

    try {
      final result = await ApiService.createProposition(widget.id);

      if (!mounted) return;

      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Candidature envoyée ✓'),
            backgroundColor: _success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Erreur lors de la candidature'),
            backgroundColor: _error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: _error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _applying = false);
      }
    }
  }

  Future<void> _acceptProposition(int propositionId) async {
    try {
      final result = await ApiService.acceptProposition(propositionId);
      
      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Proposition acceptée !'),
            backgroundColor: _success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        _load(); // Reload to update status
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Erreur lors de l\'acceptation'),
            backgroundColor: _error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: _error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showApplyDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Postuler à cette offre'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.info_outline,
              size: 48,
              color: _navy,
            ),
            const SizedBox(height: 16),
            const Text(
              'Vous êtes sur le point de postuler à cette offre.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Votre candidature sera envoyée au client.',
              style: TextStyle(
                color: _muted,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _apply();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _navy,
              foregroundColor: _white,
            ),
            child: _applying
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Confirmer'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    Color bgColor;
    String label;

    switch (status.toLowerCase()) {
      case 'ouverte':
        color = _success;
        bgColor = const Color(0xFFDCFCE7);
        label = 'Ouverte';
        break;
      case 'en_cours':
        color = _orange;
        bgColor = const Color(0xFFFFEDD5);
        label = 'En cours';
        break;
      case 'fermee':
        color = _muted;
        bgColor = const Color(0xFFF1F5F9);
        label = 'Fermée';
        break;
      default:
        color = _navy;
        bgColor = const Color(0xFFEFF6FF);
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(77)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: _navy)),
      );
    }

    if (_data == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Détail de la demande'),
          backgroundColor: _white,
          elevation: 0,
        ),
        body: const Center(
          child: Text('Demande introuvable'),
        ),
      );
    }

    final d = _data!;
    final auth = context.read<AuthProvider>();
    final props = (d['propositions'] as List?) ?? [];
    final isOpen = d['statut'] == 'ouverte';
    final isClient = auth.isClient;
    final isFreelancer = auth.isFreelancer;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail de la demande'),
        backgroundColor: _white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _navy),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status and Date
            Row(
              children: [
                _buildStatusBadge(d['statut'] ?? 'ouverte'),
                const Spacer(),
                Text(
                  d['date_publication'] ?? '',
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Description
            Text(
              d['description'] ?? '',
              style: const TextStyle(fontSize: 16, color: _ink, height: 1.6),
            ),
            const SizedBox(height: 20),

            // Info cards
            Row(
              children: [
                if (d['budget'] != null)
                  Expanded(
                    child: _InfoCard(
                      icon: Icons.attach_money,
                      label: 'Budget',
                      value: '${double.parse(d['budget'].toString()).toStringAsFixed(0)} DA',
                    ),
                  ),
                if (d['deadline'] != null) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: _InfoCard(
                      icon: Icons.calendar_today_outlined,
                      label: 'Deadline',
                      value: d['deadline'].toString(),
                    ),
                  ),
                ],
              ],
            ),
            if (d['date_expiration'] != null) ...[
              const SizedBox(height: 12),
              _InfoCard(
                icon: Icons.timer_outlined,
                label: "Expiration de l'offre",
                value: d['date_expiration'].toString(),
              ),
            ],

            const SizedBox(height: 20),
            
            // Client info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.person_outline, size: 20, color: _navy),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Client',
                          style: TextStyle(fontSize: 11, color: _muted),
                        ),
                        Text(
                          d['client']?['utilisateur']?['nom'] ?? 'Client inconnu',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Propositions (client sees them, can accept)
            if (isClient && props.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Candidatures (${props.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 12),
              ...props.map((p) => _PropositionCard(
                    p: p,
                    onAccept: () => _acceptProposition(p['id']),
                    isAccepted: p['accepted'] == true,
                  )),
            ],
          ],
        ),
      ),
      bottomNavigationBar: isFreelancer && isOpen
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _applying ? null : _showApplyDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _navy,
                    foregroundColor: _white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _applying
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Postuler à cette offre'),
                ),
              ),
            )
          : null,
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label, value;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: _navy),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: _muted)),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _ink,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PropositionCard extends StatelessWidget {
  final Map<String, dynamic> p;
  final VoidCallback onAccept;
  final bool isAccepted;

  const _PropositionCard({
    required this.p,
    required this.onAccept,
    required this.isAccepted,
  });

  @override
  Widget build(BuildContext context) {
    final freelancer = p['freelancer'];
    final utilisateur = freelancer?['utilisateur'];
    final nom = utilisateur?['nom'] ?? 'Freelancer';
    final prenom = utilisateur?['prenom'] ?? '';
    final fullName = prenom.isNotEmpty ? '$prenom $nom' : nom;
    final note = freelancer?['note_moyenne'] ?? 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: _navy.withAlpha(10),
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
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _navy.withAlpha(18),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  fullName.isNotEmpty ? fullName[0].toUpperCase() : '?',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _navy,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fullName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: _ink,
                      ),
                    ),
                    if (note > 0) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: _orange,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            note.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 12,
                              color: _muted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          
          if (isAccepted) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle, size: 16, color: _success),
                  SizedBox(width: 8),
                  Text(
                    'Candidature acceptée',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _success,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onAccept,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _navy,
                  foregroundColor: _white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Accepter ce freelancer'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}