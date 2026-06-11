import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/utilisateur.dart';

class SpecialiteScreen extends StatefulWidget {
  const SpecialiteScreen({super.key});
  @override State<SpecialiteScreen> createState() => _SpecialiteScreenState();
}

class _SpecialiteScreenState extends State<SpecialiteScreen> {
  final _allSpecialites = [
    Specialite(id: 1, nom: 'Développement Web'),
    Specialite(id: 2, nom: 'Développement Mobile'),
    Specialite(id: 3, nom: 'Design Graphique'),
    Specialite(id: 4, nom: 'Marketing Digital'),
    Specialite(id: 5, nom: 'Rédaction'),
    Specialite(id: 6, nom: 'Traduction'),
    Specialite(id: 7, nom: 'Data Science'),
    Specialite(id: 8, nom: 'DevOps'),
  ];
  final Set<int> _selected = {};
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes Spécialités'),
        backgroundColor: const Color(0xFF2E7D32), foregroundColor: Colors.white),
      body: Column(children: [
        Expanded(child: ListView.builder(
          padding: const EdgeInsets.all(16), itemCount: _allSpecialites.length,
          itemBuilder: (ctx, i) {
            final s = _allSpecialites[i];
            final sel = _selected.contains(s.id);
            return Card(
              color: sel ? const Color(0xFFE8F5E9) : null,
              child: CheckboxListTile(
                title: Text(s.nom,
                  style: TextStyle(fontWeight: sel ? FontWeight.bold : FontWeight.normal)),
                value: sel, activeColor: const Color(0xFF2E7D32),
                onChanged: (v) => setState(() {
                  if (v == true) _selected.add(s.id); else _selected.remove(s.id);
                })));
          })),
        Padding(padding: const EdgeInsets.all(16),
          child: SizedBox(width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: _loading ? null : () async {
                if (_selected.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Sélectionnez au moins une spécialité')));
                  return;
                }
                setState(() => _loading = true);
                try {
                  await ApiService.post('/freelancers/specialites',
                    body: {'specialite_ids': _selected.toList()});
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Sauvegardé !'), backgroundColor: Colors.green));
                    Navigator.pop(context);
                  }
                } catch (e) {
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
                }
                if (mounted) setState(() => _loading = false);
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: _loading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('Sauvegarder', style: TextStyle(fontSize: 17))))),
      ]),
    );
  }
}