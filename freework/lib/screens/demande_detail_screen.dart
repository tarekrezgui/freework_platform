import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/proposition_provider.dart';
import '../services/demande_service.dart';
import '../models/demande.dart';

class DemandeDetailScreen extends StatefulWidget {
  final int demandeId;
  const DemandeDetailScreen({super.key, required this.demandeId});
  @override State<DemandeDetailScreen> createState() => _DemandeDetailState();
}

class _DemandeDetailState extends State<DemandeDetailScreen> {
  Demande? _d;
  bool _loading = true;

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try { _d = await DemandeService.getById(widget.demandeId); } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Détail Demande'),
        backgroundColor: const Color(0xFF1565C0), foregroundColor: Colors.white),
      body: _loading ? const Center(child: CircularProgressIndicator())
        : _d == null ? const Center(child: Text('Introuvable'))
        : SingleChildScrollView(padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12), Text(_d!.description, style: const TextStyle(fontSize: 15)),
                ]))),
            const SizedBox(height: 16),
            Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(padding: const EdgeInsets.all(20),
                child: Column(children: [
                  _row('Statut', _d!.statut),
                  if (_d!.budget != null) _row('Budget', '${_d!.budget} DA'),
                  if (_d!.deadline != null) _row('Deadline', _d!.deadline!),
                  if (_d!.datePublication != null) _row('Publié', _d!.datePublication!),
                ]))),

            // Propositions (client voit)
            if (auth.isClient && _d!.propositions != null && _d!.propositions!.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Propositions reçues', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ..._d!.propositions!.map((p) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(backgroundColor: const Color(0xFF2E7D32),
                    child: Text((p.freelancer?.utilisateur?.nom ?? 'F')[0].toUpperCase(),
                      style: const TextStyle(color: Colors.white))),
                  title: Text(p.freelancer?.utilisateur?.fullName ?? 'Freelancer #${p.freelancerId}'),
                  subtitle: Text('Note: ${p.freelancer?.noteMoyenne ?? 0}/5'),
                  trailing: p.accepted
                    ? const Chip(label: Text('Acceptée', style: TextStyle(color: Colors.white)),
                        backgroundColor: Colors.green)
                    : Row(mainAxisSize: MainAxisSize.min, children: [
                        ElevatedButton(onPressed: () async {
                          await context.read<PropositionProvider>()
                            .acceptProposition(p.freelancerId, p.demandeId);
                          _load();
                        }, style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          child: const Text('Accepter', style: TextStyle(color: Colors.white))),
                      ]),
                ))),
            ],

            // Postuler (freelancer voit)
            if (auth.isFreelancer) ...[
              const SizedBox(height: 24),
              SizedBox(width: double.infinity, height: 52,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final ok = await context.read<PropositionProvider>().postuler(_d!.id);
                    if (ok && mounted) ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Proposition envoyée !'), backgroundColor: Colors.green));
                  },
                  icon: const Icon(Icons.send), label: const Text('Postuler'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32), foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))))),
            ],
          ])),
    );
  }

  Widget _row(String l, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(l, style: const TextStyle(color: Colors.grey)),
      Text(v, style: const TextStyle(fontWeight: FontWeight.w600))]));
}