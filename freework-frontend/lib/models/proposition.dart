import 'package:flutter/material.dart';

class Proposition {
  final int id;
  final bool accepted;
  final String dateProposition;
  final Map<String, dynamic>? freelancer;
  final Map<String, dynamic>? demande;

  Proposition({
    required this.id,
    required this.accepted,
    required this.dateProposition,
    this.freelancer,
    this.demande,
  });

  factory Proposition.fromJson(Map<String, dynamic> json) {
    return Proposition(
      id: json['id'],
      accepted: json['accepted'] == true || json['accepted'] == 1,
      dateProposition: json['date_proposition'] ?? DateTime.now().toIso8601String(),
      freelancer: json['freelancer'],
      demande: json['demande'],
    );
  }

  String get freelancerNom {
    if (freelancer != null) {
      final utilisateur = freelancer!['utilisateur'];
      if (utilisateur != null) {
        return utilisateur['nom'] ?? 'Freelancer';
      }
    }
    return 'Freelancer';
  }

  String get demandeDescription {
    if (demande != null) {
      return demande!['description'] ?? 'Demande';
    }
    return 'Demande';
  }

  String get statusText {
    if (accepted) return 'Acceptée';
    return 'En attente';
  }

  Color get statusColor {
    if (accepted) return const Color(0xFF10B981);
    return const Color(0xFFF59E0B);
  }
}