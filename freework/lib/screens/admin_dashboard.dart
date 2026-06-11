import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _tab = 0;
  Map<String, dynamic>? _stats;
  List<dynamic> _users = [];
  bool _loading = true;

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final s = await ApiService.get('/admin/statistiques');
      final u = await ApiService.get('/admin/utilisateurs');
      if (mounted) setState(() { _stats = s['stats']; _users = u['data'] ?? []; _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard'),
        backgroundColor: const Color(0xFFD32F2F), foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
          IconButton(icon: const Icon(Icons.logout), onPressed: () async {
            await auth.logout();
            if (mounted) Navigator.pushReplacementNamed(context, '/');
          }),
        ]),
      body: _loading ? const Center(child: CircularProgressIndicator())
        : IndexedStack(index: _tab, children: [_statsTab(), _usersTab()]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab, onTap: (i) => setState(() => _tab = i),
        selectedItemColor: const Color(0xFFD32F2F),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Statistiques'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Utilisateurs'),
        ]),
    );
  }

  Widget _statsTab() {
    if (_stats == null) return const Center(child: Text('Aucune statistique'));
    return SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [
      Row(children: [
        _statCard('Utilisateurs', '${_stats!['total_utilisateurs']}', Icons.people, Colors.blue),
        _statCard('Clients', '${_stats!['total_clients']}', Icons.person, Colors.green),
      ]),
      Row(children: [
        _statCard('Freelancers', '${_stats!['total_freelancers']}', Icons.work, Colors.orange),
        _statCard('Demandes', '${_stats!['total_demandes']}', Icons.list_alt, Colors.purple),
      ]),
      Row(children: [
        _statCard('Ouvertes', '${_stats!['demandes_ouvertes']}', Icons.lock_open, Colors.teal),
        _statCard('En cours', '${_stats!['demandes_en_cours']}', Icons.pending, Colors.amber),
      ]),
      const SizedBox(height: 16),
      Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(padding: const EdgeInsets.all(16),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Revenus Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('${_stats!['revenus_total']} DA',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32))),
          ]))),
    ]));
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Expanded(child: Card(margin: const EdgeInsets.all(6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ]))));
  }

  Widget _usersTab() {
    return ListView.builder(padding: const EdgeInsets.all(16), itemCount: _users.length,
      itemBuilder: (ctx, i) {
        final u = _users[i];
        return Card(child: ListTile(
          leading: CircleAvatar(
            backgroundColor: u['role'] == 'client' ? Colors.blue : Colors.green,
            child: Text((u['nom'] ?? 'U')[0].toUpperCase(),
              style: const TextStyle(color: Colors.white))),
          title: Text('${u['nom'] ?? ""} ${u['prenom'] ?? ""}'),
          subtitle: Text('${u['email']} • ${u['role']}'),
          trailing: IconButton(
            icon: const Icon(Icons.check_circle_outline, color: Colors.green),
            onPressed: () async {
              try {
                await ApiService.put('/admin/utilisateurs/${u['id']}/valider');
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Validé !'), backgroundColor: Colors.green));
              } catch (_) {}
            }),
        ));
      });
  }
}