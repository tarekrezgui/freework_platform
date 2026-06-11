import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class AbonnementScreen extends StatefulWidget {
  const AbonnementScreen({super.key});
  @override
  State<AbonnementScreen> createState() => _AbonnementScreenState();
}

class _AbonnementScreenState extends State<AbonnementScreen>
    with SingleTickerProviderStateMixin {
  String? _plan;
  File? _recuImage;
  bool _isUploading = false;
  String? _resultMessage;
  bool _success = false;

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
  }

  @override
  void dispose() { _animCtrl.dispose(); super.dispose(); }

  // ═══ Choisir image du reçu ═══
  Future<void> _pickImage(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(source: source, imageQuality: 85);
    if (picked != null) {
      setState(() {
        _recuImage = File(picked.path);
        _resultMessage = null;
      });
    }
  }

  // ═══ Envoyer le reçu au backend (AI le lit) ═══
  Future<void> _payerAbonnement() async {
    if (_recuImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Veuillez d\'abord prendre/choisir une photo du reçu CCP'),
        backgroundColor: Colors.orange.shade700, behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
      return;
    }

    setState(() { _isUploading = true; _resultMessage = null; });

    try {
      // Envoyer l'image au backend → POST /api/abonnements/payer
      final response = await ApiService.uploadFile('/abonnements/payer', _recuImage!, 'recu');

      setState(() {
        _isUploading = false;
        _success = response['success'] == true;
        _resultMessage = response['message'] ?? 'Réponse inconnue';
      });

      if (_success && mounted) {
        // Attendre un peu pour montrer le succès
        await Future.delayed(const Duration(seconds: 2));
        if (!mounted) return;
        final auth = context.read<AuthProvider>();
        if (auth.isClient) Navigator.pushReplacementNamed(context, '/client-dashboard');
        else if (auth.isFreelancer) Navigator.pushReplacementNamed(context, '/freelancer-dashboard');
        else Navigator.pushReplacementNamed(context, '/');
      }
    } catch (e) {
      setState(() {
        _isUploading = false;
        _success = false;
        _resultMessage = e.toString();
      });
    }
  }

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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _buildTopBar(),
                const SizedBox(height: 24),

                // Icon
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.elasticOut,
                  builder: (ctx, val, _) => Transform.scale(scale: val,
                    child: Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(shape: BoxShape.circle,
                        gradient: const LinearGradient(colors: [Color(0xFFFF8F00), Color(0xFFFF6F00)]),
                        boxShadow: [BoxShadow(color: const Color(0xFFFF8F00).withOpacity(0.3), blurRadius: 25, spreadRadius: 3)]),
                      child: const Icon(Icons.workspace_premium_rounded, size: 48, color: Colors.white)))),
                const SizedBox(height: 20),

                const Text('Choisissez votre plan', textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 8),
                Text('Payez via CCP Algérie Poste\nL\'IA vérifie automatiquement votre reçu',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.5), height: 1.5)),
                const SizedBox(height: 32),

                // ═══ ÉTAPE 1: Choisir le plan ═══
                _sectionTitle('1', 'Choisir votre plan'),
                const SizedBox(height: 12),
                _buildPlanCard('Plus', '300', 'DA/mois', Icons.star_border_rounded,
                  const Color(0xFF42A5F5), 'plus', [
                    'Accès aux demandes', 'Publier propositions', 'Profil basique', 'Support standard']),
                const SizedBox(height: 12),
                _buildPlanCard('Premium', '500', 'DA/mois', Icons.workspace_premium_rounded,
                  const Color(0xFFFFB300), 'premium', [
                    'Tout du plan Basic', 'Mise en avant', 'Statistiques avancées', 'Support 24/7', 'Badge vérifié'],
                  popular: true),
                const SizedBox(height: 32),

                // ═══ ÉTAPE 2: Payer via CCP ═══
                _sectionTitle('2', 'Payer via CCP'),
                const SizedBox(height: 12),
                _buildPaymentInfo(),
                const SizedBox(height: 24),

                // ═══ ÉTAPE 3: Envoyer le reçu ═══
                _sectionTitle('3', 'Envoyer le reçu'),
                const SizedBox(height: 12),
                _buildRecuSection(),
                const SizedBox(height: 24),

                // ═══ Résultat ═══
                if (_resultMessage != null) _buildResultCard(),
                if (_resultMessage != null) const SizedBox(height: 24),

                // ═══ Bouton Confirmer ═══
                _buildConfirmButton(),
                const SizedBox(height: 16),

                // Garantie
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: const Color(0xFF4CAF50).withOpacity(0.08),
                    border: Border.all(color: const Color(0xFF4CAF50).withOpacity(0.15))),
                  child: Row(children: [
                    const Icon(Icons.verified_user_rounded, color: Color(0xFF81C784), size: 20),
                    const SizedBox(width: 10),
                    Expanded(child: Text('Vérification automatique par IA • Activation immédiate',
                      style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12))),
                  ])),
                const SizedBox(height: 30),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════
  // TOP BAR
  // ═══════════════════════════════════════════
  Widget _buildTopBar() {
    return Row(children: [
      GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.08))),
          child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20))),
      const SizedBox(width: 14),
      const Text('Abonnement', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
    ]);
  }

  // ═══════════════════════════════════════════
  // SECTION TITLE
  // ═══════════════════════════════════════════
  Widget _sectionTitle(String num, String title) {
    return Row(children: [
      Container(
        width: 28, height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(colors: [Color(0xFF1E88E5), Color(0xFF1565C0)])),
        child: Center(child: Text(num,
          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)))),
      const SizedBox(width: 10),
      Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
    ]);
  }

  // ═══════════════════════════════════════════
  // PLAN CARD
  // ═══════════════════════════════════════════
  Widget _buildPlanCard(String name, String price, String period, IconData icon,
      Color color, String value, List<String> features, {bool popular = false}) {
    final sel = _plan == value;
    return GestureDetector(
      onTap: () => setState(() => _plan = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: sel ? LinearGradient(colors: [color.withOpacity(0.18), color.withOpacity(0.06)]) : null,
          color: sel ? null : Colors.white.withOpacity(0.05),
          border: Border.all(color: sel ? color.withOpacity(0.5) : Colors.white.withOpacity(0.08), width: sel ? 2 : 1),
          boxShadow: sel ? [BoxShadow(color: color.withOpacity(0.15), blurRadius: 20)] : null),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(sel ? 0.2 : 0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 24)),
            const SizedBox(width: 14),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              if (popular) Container(margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
                child: const Text('POPULAIRE', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800))),
            ]),
            const Spacer(),
            AnimatedContainer(duration: const Duration(milliseconds: 250), width: 28, height: 28,
              decoration: BoxDecoration(shape: BoxShape.circle, color: sel ? color : Colors.transparent,
                border: Border.all(color: sel ? color : Colors.white.withOpacity(0.2), width: 2)),
              child: sel ? const Icon(Icons.check_rounded, color: Colors.white, size: 16) : null),
          ]),
          const SizedBox(height: 16),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(price, style: TextStyle(color: color, fontSize: 40, fontWeight: FontWeight.w900, height: 1)),
            const SizedBox(width: 6),
            Padding(padding: const EdgeInsets.only(bottom: 5),
              child: Text(period, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 14))),
          ]),
          const SizedBox(height: 16),
          Container(height: 1, color: Colors.white.withOpacity(0.06)),
          const SizedBox(height: 12),
          ...features.map((f) => Padding(padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              Icon(Icons.check_circle_rounded, color: color.withOpacity(0.6), size: 14),
              const SizedBox(width: 10),
              Text(f, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12)),
            ]))),
        ]),
      ),
    );
  }

  // ═══════════════════════════════════════════
  // PAYMENT INFO (CCP)
  // ═══════════════════════════════════════════
  Widget _buildPaymentInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withOpacity(0.06),
        border: Border.all(color: Colors.white.withOpacity(0.1))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50).withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.account_balance_rounded, color: Color(0xFF81C784), size: 22)),
          const SizedBox(width: 14),
          const Expanded(child: Text('Paiement CCP Algérie Poste',
            style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700))),
        ]),
        const SizedBox(height: 16),
        _paymentStep('1', 'Envoyez le montant choisi :'),
        Padding(padding: const EdgeInsets.only(left: 38),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _amountRow('Plan Plus', '300 DA', _plan == 'plus'),
            _amountRow('Plan Premium', '500 DA', _plan == 'premium'),
          ])),
        const SizedBox(height: 12),
        _paymentStep('2', 'Vers le compte CCP :'),
        Padding(padding: const EdgeInsets.only(left: 38),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: const Color(0xFF1E88E5).withOpacity(0.1),
              border: Border.all(color: const Color(0xFF1E88E5).withOpacity(0.2))),
            child: Row(children: [
              const Icon(Icons.copy_rounded, color: Color(0xFF64B5F6), size: 16),
              const SizedBox(width: 8),
              const Text('00799999 clé 99', style: TextStyle(color: Color(0xFF64B5F6),
                fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1)),
              const Spacer(),
              Text('CCP', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 11)),
            ]))),
        const SizedBox(height: 12),
        _paymentStep('3', 'Prenez une photo claire du reçu de paiement'),
      ]),
    );
  }

  Widget _paymentStep(String num, String text) {
    return Padding(padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 22, height: 22,
          decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.08)),
          child: Center(child: Text(num,
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.bold)))),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13))),
      ]));
  }

  Widget _amountRow(String plan, String amount, bool active) {
    return Padding(padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Icon(active ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
          color: active ? const Color(0xFF4CAF50) : Colors.white.withOpacity(0.2), size: 16),
        const SizedBox(width: 8),
        Text(plan, style: TextStyle(color: Colors.white.withOpacity(active ? 0.8 : 0.3), fontSize: 12)),
        const Spacer(),
        Text(amount, style: TextStyle(
          color: active ? const Color(0xFF4CAF50) : Colors.white.withOpacity(0.3),
          fontSize: 13, fontWeight: FontWeight.w700)),
      ]));
  }

  // ═══════════════════════════════════════════
  // REÇU SECTION (Camera / Gallery)
  // ═══════════════════════════════════════════
  Widget _buildRecuSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withOpacity(0.06),
        border: Border.all(color: _recuImage != null
            ? const Color(0xFF4CAF50).withOpacity(0.3)
            : Colors.white.withOpacity(0.1))),
      child: Column(children: [
        if (_recuImage != null) ...[
          // Image preview
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(_recuImage!, height: 200, width: double.infinity, fit: BoxFit.cover)),
          const SizedBox(height: 12),
          Row(children: [
            const Icon(Icons.check_circle_rounded, color: Color(0xFF4CAF50), size: 18),
            const SizedBox(width: 8),
            const Expanded(child: Text('Reçu sélectionné',
              style: TextStyle(color: Color(0xFF81C784), fontSize: 13, fontWeight: FontWeight.w600))),
            TextButton(
              onPressed: () => setState(() => _recuImage = null),
              child: const Text('Changer', style: TextStyle(color: Color(0xFF64B5F6), fontSize: 12))),
          ]),
        ] else ...[
          Icon(Icons.receipt_long_rounded, size: 48, color: Colors.white.withOpacity(0.15)),
          const SizedBox(height: 12),
          Text('Photo du reçu CCP', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14)),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _pickButton('Caméra', Icons.camera_alt_rounded,
              const Color(0xFF1E88E5), () => _pickImage(ImageSource.camera))),
            const SizedBox(width: 12),
            Expanded(child: _pickButton('Galerie', Icons.photo_library_rounded,
              const Color(0xFF7C4DFF), () => _pickImage(ImageSource.gallery))),
          ]),
        ],
      ]),
    );
  }

  Widget _pickButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: color.withOpacity(0.12),
          border: Border.all(color: color.withOpacity(0.25))),
        child: Column(children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        ])),
    );
  }

  // ═══════════════════════════════════════════
  // RESULT CARD
  // ═══════════════════════════════════════════
  Widget _buildResultCard() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: _success
            ? const Color(0xFF4CAF50).withOpacity(0.12)
            : const Color(0xFFEF5350).withOpacity(0.12),
        border: Border.all(color: _success
            ? const Color(0xFF4CAF50).withOpacity(0.3)
            : const Color(0xFFEF5350).withOpacity(0.3))),
      child: Row(children: [
        Icon(_success ? Icons.check_circle_rounded : Icons.error_rounded,
          color: _success ? const Color(0xFF81C784) : const Color(0xFFEF9A9A), size: 24),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_success ? 'Abonnement activé !' : 'Erreur',
            style: TextStyle(
              color: _success ? const Color(0xFF81C784) : const Color(0xFFEF9A9A),
              fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(_resultMessage ?? '',
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
        ])),
      ]),
    );
  }

  // ═══════════════════════════════════════════
  // CONFIRM BUTTON
  // ═══════════════════════════════════════════
  Widget _buildConfirmButton() {
    final ready = _plan != null && _recuImage != null;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutBack,
      builder: (ctx, val, _) => Transform.scale(scale: val,
        child: SizedBox(height: 54, child: ElevatedButton(
          onPressed: _isUploading ? null : (ready ? _payerAbonnement : null),
          style: ElevatedButton.styleFrom(
            backgroundColor: ready
                ? (_plan == 'premium' ? const Color(0xFFFF8F00) : const Color(0xFF1E88E5))
                : Colors.white.withOpacity(0.1),
            foregroundColor: Colors.white,
            elevation: ready ? 8 : 0,
            shadowColor: ready
                ? (_plan == 'premium' ? const Color(0xFFFF8F00) : const Color(0xFF1E88E5)).withOpacity(0.4)
                : Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
          child: _isUploading
              ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const SizedBox(height: 22, width: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)),
                  const SizedBox(width: 12),
                  const Text('L\'IA vérifie votre reçu...', style: TextStyle(fontSize: 14)),
                ])
              : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(ready ? Icons.send_rounded : Icons.info_outline_rounded, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    ready ? 'Envoyer le reçu et activer' : 'Choisissez un plan + photo du reçu',
                    style: TextStyle(fontSize: ready ? 15 : 13, fontWeight: FontWeight.w700)),
                ])))),
    );
  }
}