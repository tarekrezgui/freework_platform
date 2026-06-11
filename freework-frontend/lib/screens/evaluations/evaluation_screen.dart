import 'package:flutter/material.dart';
import '../../services/api_service.dart';

// Define colors locally
const Color _navy = Color(0xFF1E3A8A);
const Color _orange = Color(0xFFFF6B35);
const Color _white = Color(0xFFFFFFFF);
const Color _ink = Color(0xFF0F172A);
const Color _muted = Color(0xFF64748B);
const Color _border = Color(0xFFE2E8F0);
const Color _error = Color(0xFFDC2626);
const Color _success = Color(0xFF16A34A);
const Color _amber = Color(0xFFFFB74D);

class EvaluationScreen extends StatefulWidget {
  final int freelancerId;
  final String freelancerNom;

  const EvaluationScreen({
    super.key,
    required this.freelancerId,
    required this.freelancerNom,
  });

  @override
  State<EvaluationScreen> createState() => _EvaluationScreenState();
}

class _EvaluationScreenState extends State<EvaluationScreen> {
  int _note = 0;
  final _comment = TextEditingController();
  bool _loading = false;

  // Custom SectionLabel widget
  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: _muted,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // Custom PrimaryButton widget
  Widget _buildPrimaryButton({
    required String label,
    required VoidCallback onPressed,
    bool isLoading = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _navy,
          foregroundColor: _white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: _white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_note == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Veuillez sélectionner une note'),
          backgroundColor: _error,
        ),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      await ApiService.createEvaluation(
        freelancerId: widget.freelancerId,
        note: _note,
        commentaire: _comment.text.trim().isEmpty ? null : _comment.text.trim(),
      );

      if (!mounted) return;

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Évaluation envoyée ✓'),
          backgroundColor: _success,
        ),
      );
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: _error),
      );
    }
  }

  String _getRatingText(int rating) {
    switch (rating) {
      case 1:
        return 'Très mauvais';
      case 2:
        return 'Mauvais';
      case 3:
        return 'Moyen';
      case 4:
        return 'Bien';
      case 5:
        return 'Excellent';
      default:
        return 'Appuyez sur une étoile';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Évaluer ${widget.freelancerNom}'),
        backgroundColor: _white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionLabel('NOTE GLOBALE'),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                return IconButton(
                  icon: Icon(
                    i < _note ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 44,
                    color: _amber,
                  ),
                  onPressed: () => setState(() => _note = i + 1),
                );
              }),
            ),
            Center(
              child: Text(
                _getRatingText(_note),
                style: TextStyle(color: _muted, fontSize: 14),
              ),
            ),
            _buildSectionLabel('COMMENTAIRE (optionnel)'),
            TextFormField(
              controller: _comment,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Partagez votre expérience...',
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: _border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: _border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _navy, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 32),
            _buildPrimaryButton(
              label: "Envoyer l'évaluation",
              onPressed: _submit,
              isLoading: _loading,
            ),
          ],
        ),
      ),
    );
  }
}