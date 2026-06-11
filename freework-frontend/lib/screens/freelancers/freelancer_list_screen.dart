import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'freelancer_profile_screen.dart';

// Your aesthetic colors - ONLY THIS CHANGED
const Color _navy = Color(0xFF1E3A8A);
const Color _white = Color(0xFFFFFFFF);
const Color _ink = Color(0xFF0F172A);
const Color _muted = Color(0xFF64748B);
const Color _bg = Color(0xFFF0F4FF);
const Color _amber = Color(0xFFFFB74D);
const Color _orange = Color(0xFFFF6B35);
const Color _border = Color(0xFFE2E8F0);
const Color _success = Color(0xFF16A34A);

class FreelancerListScreen extends StatefulWidget {
  const FreelancerListScreen({super.key});

  @override
  State<FreelancerListScreen> createState() => _FreelancerListScreenState();
}

class _FreelancerListScreenState extends State<FreelancerListScreen> {
  List<dynamic> _items = [];
  bool _loading = true;
  int _page = 1;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final r = await ApiService.getFreelancers(page: _page);
      setState(() {
        _items = r['data'] ?? [];
        _total = r['total'] ?? 0;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: _navy));
    }

    if (_items.isEmpty) {
      return const Center(child: Text('Aucun freelancer trouvé'));
    }

    return RefreshIndicator(
      onRefresh: _load,
      color: _navy,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _items.length,
        itemBuilder: (_, i) => _FreelancerCard(data: _items[i]),
      ),
    );
  }
}

class _FreelancerCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const _FreelancerCard({required this.data});

  Widget _buildStarRating(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        if (index < rating.floor()) {
          return const Icon(Icons.star, size: 14, color: _amber);
        } else if (index < rating) {
          return const Icon(Icons.star_half, size: 14, color: _amber);
        } else {
          return const Icon(Icons.star_border, size: 14, color: _amber);
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nom = data['utilisateur']?['nom'] ?? '';
    final note = (data['note_moyenne'] ?? 0).toDouble();
    final photo = data['photo_url'];
    final bio = data['bio'] ?? '';
    final specs = (data['specialites'] as List?) ?? [];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FreelancerProfileScreen(id: data['id']),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 30,
                backgroundColor: _navy.withAlpha(26),
                backgroundImage: photo != null ? NetworkImage(photo) : null,
                child: photo == null
                    ? Text(
                        nom.isNotEmpty ? nom[0].toUpperCase() : '?',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: _navy,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nom,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _buildStarRating(note),
                    if (bio.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        bio,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: _muted, fontSize: 13),
                      ),
                    ],
                    if (specs.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: specs.take(3).map((s) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _navy.withAlpha(20),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              s['nom_specialite'] ?? '',
                              style: const TextStyle(
                                fontSize: 11,
                                color: _navy,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: _muted),
            ],
          ),
        ),
      ),
    );
  }
}