import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import '../../providers/auth_provider.dart';
import 'demande_detail_screen.dart';

class DemandeListScreen extends StatefulWidget {
  const DemandeListScreen({super.key});

  @override
  State<DemandeListScreen> createState() => _DemandeListScreenState();
}

class _DemandeListScreenState extends State<DemandeListScreen> {
  List<dynamic> _items = [];
  bool _loading = true;
  int _page = 1;
  int _total = 0;
  final ScrollController _scrollController = ScrollController();
  
  // Filter state
  String _selectedFilter = 'toutes';
  final List<String> _filterOptions = ['toutes', 'ouvertes', 'en_cours', 'termine'];
  
  // Colors
  final Color _primaryBlue = const Color(0xFF1E88E5);
  final Color _secondaryBlue = const Color(0xFF0D47A1);
  final Color _softBlue = const Color(0xFFE3F2FD);
  final Color _lightBlue = const Color(0xFFBBDEFB);

  @override
  void initState() {
    super.initState();
    _load();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (_items.length < _total) {
        _page++;
        _loadMore();
      }
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _page = 1;
      _items = [];
    });
    
    try {
      final r = await ApiService.getDemandes(page: _page);
      setState(() {
        _items = r['data'] ?? [];
        _total = r['total'] ?? 0;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _loadMore() async {
    try {
      final r = await ApiService.getDemandes(page: _page);
      setState(() {
        _items.addAll(r['data'] ?? []);
        _total = r['total'] ?? 0;
      });
    } catch (e) {
      // Handle error silently
    }
  }

  List<dynamic> get _filteredItems {
    if (_selectedFilter == 'toutes') return _items;
    return _items.where((item) {
      final statut = item['statut']?.toString().toLowerCase() ?? '';
      return statut == _selectedFilter.toLowerCase();
    }).toList();
  }

  Color _getStatusColor(String statut) {
    switch (statut.toLowerCase()) {
      case 'ouverte':
        return Colors.green;
      case 'en_cours':
        return Colors.orange;
      case 'termine':
        return Colors.grey;
      default:
        return _primaryBlue;
    }
  }

  IconData _getStatusIcon(String statut) {
    switch (statut.toLowerCase()) {
      case 'ouverte':
        return Icons.lock_open_outlined;
      case 'en_cours':
        return Icons.pending_outlined;
      case 'termine':
        return Icons.check_circle_outline;
      default:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final filteredItems = _filteredItems;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Demandes',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          if (auth.isClient)
            IconButton(
              icon: Icon(Icons.add_circle_outline, color: _primaryBlue),
              onPressed: () {
                Navigator.pushNamed(context, '/create-demande');
              },
            ),
          IconButton(
            icon: Icon(Icons.filter_list, color: _primaryBlue),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_selectedFilter != 'toutes')
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Chip(
                    label: Text('Filtre: $_selectedFilter'),
                    backgroundColor: _softBlue,
                    labelStyle: TextStyle(color: _primaryBlue),
                    deleteIcon: Icon(Icons.close, size: 18, color: _primaryBlue),
                    onDeleted: () {
                      setState(() {
                        _selectedFilter = 'toutes';
                      });
                    },
                  ),
                ],
              ),
            ),
          
          Expanded(
            child: _loading && _items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(_primaryBlue),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Chargement des demandes...',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  )
                : filteredItems.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.description_outlined,
                              size: 80,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Aucune demande disponible',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _selectedFilter != 'toutes'
                                  ? 'Aucune demande avec le filtre "$_selectedFilter"'
                                  : 'Soyez le premier à créer une demande',
                              style: TextStyle(color: Colors.grey.shade500),
                            ),
                            if (auth.isClient && _selectedFilter == 'toutes') ...[
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pushNamed(context, '/create-demande');
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Créer une demande'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _primaryBlue,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        color: _primaryBlue,
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredItems.length + (_items.length < _total ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == filteredItems.length) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            return _DemandeCard(
                              data: filteredItems[index],
                              primaryBlue: _primaryBlue,
                              softBlue: _softBlue,
                              onStatusColor: _getStatusColor,
                              onStatusIcon: _getStatusIcon,
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filtrer par statut',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ..._filterOptions.map((option) {
                return ListTile(
                  title: Text(
                    option[0].toUpperCase() + option.substring(1),
                    style: TextStyle(
                      fontWeight: _selectedFilter == option ? FontWeight.bold : FontWeight.normal,
                      color: _selectedFilter == option ? _primaryBlue : Colors.black,
                    ),
                  ),
                  leading: Radio<String>(
                    value: option,
                    groupValue: _selectedFilter,
                    onChanged: (value) {
                      setState(() {
                        _selectedFilter = value!;
                      });
                      Navigator.pop(context);
                    },
                    activeColor: _primaryBlue,
                  ),
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }
}

class _DemandeCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final Color primaryBlue;
  final Color softBlue;
  final Color Function(String) onStatusColor;
  final IconData Function(String) onStatusIcon;

  const _DemandeCard({
    required this.data,
    required this.primaryBlue,
    required this.softBlue,
    required this.onStatusColor,
    required this.onStatusIcon,
  });

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) {
        return 'Aujourd\'hui';
      } else if (difference.inDays == 1) {
        return 'Hier';
      } else if (difference.inDays < 7) {
        return 'Il y a ${difference.inDays} jours';
      } else {
        return '${date.day}/${date.month}/${date.year}';
      }
    } catch (e) {
      return dateStr;
    }
  }

  String _formatBudget(dynamic budget) {
    if (budget == null) return 'Non spécifié';
    try {
      final num value = budget is num ? budget : double.parse(budget.toString());
      return '${value.toStringAsFixed(0)} DZD';
    } catch (e) {
      return budget.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final desc = data['description'] ?? '';
    final budget = data['budget'];
    final deadline = data['deadline'];
    final statut = data['statut'] ?? 'ouverte';
    final clientNom = data['client']?['utilisateur']?['nom'] ?? 'Client';
    final clientPrenom = data['client']?['utilisateur']?['prenom'] ?? '';
    final datePub = data['date_publication'];
    final propositionsCount = (data['propositions'] as List?)?.length ?? 0;
    final auth = context.read<AuthProvider>();

    final statusColor = onStatusColor(statut);
    final statusIcon = onStatusIcon(statut);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(26),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DemandeDetailScreen(id: data['id']),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with description and status
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      desc,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0D47A1),
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withAlpha(26),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: statusColor.withAlpha(77),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          statusIcon,
                          size: 14,
                          color: statusColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          statut.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Client info
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: softBlue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.person_outline,
                      size: 14,
                      color: primaryBlue,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$clientNom ${clientPrenom.isNotEmpty ? clientPrenom : ''}'.trim(),
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Info chips in a wrap
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  if (budget != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: softBlue.withAlpha(51),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.attach_money,
                            size: 14,
                            color: primaryBlue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatBudget(budget),
                            style: TextStyle(
                              fontSize: 12,
                              color: primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  
                  if (deadline != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: softBlue.withAlpha(51),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: primaryBlue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            deadline.toString(),
                            style: TextStyle(
                              fontSize: 12,
                              color: primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  
                  if (propositionsCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber.withAlpha(26),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.chat_outlined,
                            size: 14,
                            color: Colors.amber.shade800,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$propositionsCount proposition${propositionsCount > 1 ? 's' : ''}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.amber.shade800,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Date
              Row(
                children: [
                  Icon(
                    Icons.access_time_outlined,
                    size: 14,
                    color: Colors.grey.shade500,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Publié ${_formatDate(datePub)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
              
              // Action button for freelancers
              if (auth.isFreelancer) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  height: 45,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      colors: [primaryBlue, primaryBlue.withAlpha(179)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: primaryBlue.withAlpha(51),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DemandeDetailScreen(id: data['id']),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.remove_red_eye_outlined, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Voir détails et postuler',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}