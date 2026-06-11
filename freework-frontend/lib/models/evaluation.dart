import 'package:flutter/material.dart';

class Evaluation {
  final int id;
  final int note;
  final String? commentaire;
  final String dateEvaluation;
  final Map<String, dynamic>? client;

  Evaluation({
    required this.id,
    required this.note,
    required this.dateEvaluation,
    this.commentaire,
    this.client,
  });

  factory Evaluation.fromJson(Map<String, dynamic> json) {
    return Evaluation(
      id: json['id'],
      note: json['note'] ?? 0,
      commentaire: json['commentaire'],
      dateEvaluation: json['date_evaluation'] ?? DateTime.now().toIso8601String(),
      client: json['client'],
    );
  }

  String get clientNom {
    if (client != null) {
      final utilisateur = client!['utilisateur'];
      if (utilisateur != null) {
        return utilisateur['nom'] ?? 'Client';
      }
    }
    return 'Client';
  }

  String get formattedRating {
    return '$note/5';
  }

  List<Icon> get stars {
    List<Icon> starsList = [];
    for (int i = 0; i < note; i++) {
      starsList.add(const Icon(Icons.star, size: 16, color: Color(0xFFFFB800)));
    }
    for (int i = note; i < 5; i++) {
      starsList.add(const Icon(Icons.star_border, size: 16, color: Color(0xFFCBD5E1)));
    }
    return starsList;
  }
}