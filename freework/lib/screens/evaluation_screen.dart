import 'package:flutter/material.dart';
import '../services/evaluation_service.dart';

class EvaluationScreen extends StatefulWidget {
  final int freelancerId;
  const EvaluationScreen({super.key, required this.freelancerId});
  @override State<EvaluationScreen> createState() => _EvaluationScreenState();
}

class _EvaluationScreenState extends State<EvaluationScreen> {
  int _note = 3;
  final _commentCtrl = TextEditingController();
  bool _loading = false;

  @override void dispose() { _commentCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Évaluer le Freelancer'),
        backgroundColor: const Color(0xFFFF8F00), foregroundColor: Colors.white),
      body: SingleChildScrollView(padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Icon(Icons.star, size: 64, color: Color(0xFFFF8F00)),
          const SizedBox(height: 16),
          const Text('Donnez votre note', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          Row(mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) => IconButton(
              icon: Icon(i < _note ? Icons.star : Icons.star_border,
                color: const Color(0xFFFF8F00), size: 40),
              onPressed: () => setState(() => _note = i + 1)))),
          Text('$_note / 5', textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          TextField(controller: _commentCtrl, maxLines: 4,
            decoration: InputDecoration(labelText: 'Commentaire (optionnel)',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          const SizedBox(height: 24),
          SizedBox(height: 52, child: ElevatedButton(
            onPressed: _loading ? null : () async {
              setState(() => _loading = true);
              try {
                await EvaluationService.create(
                  freelancerId: widget.freelancerId, note: _note,
                  commentaire: _commentCtrl.text.isNotEmpty ? _commentCtrl.text : null);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Évaluation envoyée !'), backgroundColor: Colors.green));
                  Navigator.pop(context);
                }
              } catch (e) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
              }
              if (mounted) setState(() => _loading = false);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF8F00),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: _loading
              ? const SizedBox(height: 24, width: 24,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Text('Valider', style: TextStyle(fontSize: 17)))),
        ])),
    );
  }
}