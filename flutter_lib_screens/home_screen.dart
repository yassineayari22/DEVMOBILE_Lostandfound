import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'publish_screen.dart';
import 'details_screen.dart';
import 'profile_screen.dart';
import 'messages_screen.dart';
import 'api_service.dart';
import 'user_session.dart';

// Modèle d'une annonce (objet perdu ou trouvé)
class Item {
  final int? id;
  final int authorId;
  final String authorName;
  final String title;
  final String category;
  final String location;
  final String date;
  final String description;
  final bool isLost; // true = perdu, false = trouvé
  final String contact; // email ou téléphone de l'étudiant
  final Uint8List? imageBytes; // photo (optionnelle)

  const Item({
    this.id,
    required this.authorId,
    required this.authorName,
    required this.title,
    required this.category,
    required this.location,
    required this.date,
    required this.description,
    required this.isLost,
    required this.contact,
    this.imageBytes,
  });

  // true = publiée par l'étudiant connecté
  bool get isMine => authorId == UserSession.userId;

  factory Item.fromJson(Map<String, dynamic> j) {
    Uint8List? bytes;
    final img = j['image'];
    if (img is String && img.isNotEmpty) {
      try {
        bytes = base64Decode(img);
      } catch (_) {}
    }
    return Item(
      id: j['id'] as int?,
      authorId: (j['authorId'] ?? 0) as int,
      authorName: '${j['authorName'] ?? ''}',
      title: '${j['title'] ?? ''}',
      category: '${j['category'] ?? 'Autres'}',
      location: '${j['location'] ?? ''}',
      date: '${j['date'] ?? ''}',
      description: '${j['description'] ?? ''}',
      isLost: j['type'] == 'LOST',
      contact: '${j['contact'] ?? ''}',
      imageBytes: bytes,
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _type = 'Tous';
  String _category = 'Toutes';

  List<Item> _items = [];
  bool _loading = true;
  String? _error;

  final List<String> _types = ['Tous', 'Perdu', 'Trouvé'];
  final List<String> _categories = [
    'Toutes',
    'Clés',
    'Portefeuille',
    'Écouteurs',
    'Téléphone',
    'Autres',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Charge les annonces de TOUS les étudiants depuis le serveur
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ApiService.getPosts();
      if (!mounted) return;
      setState(() {
        _items = data
            .map((e) => Item.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Item> get _filtered {
    return _items.where((item) {
      final q = _query.toLowerCase();
      final matchQuery = item.title.toLowerCase().contains(q) ||
          item.location.toLowerCase().contains(q);
      final matchType = _type == 'Tous' ||
          (_type == 'Perdu' && item.isLost) ||
          (_type == 'Trouvé' && !item.isLost);
      final matchCategory =
          _category == 'Toutes' || item.category == _category;
      return matchQuery && matchType && matchCategory;
    }).toList();
  }

  IconData _iconFor(String category) {
    switch (category) {
      case 'Clés':
        return Icons.vpn_key;
      case 'Portefeuille':
        return Icons.account_balance_wallet;
      case 'Écouteurs':
        return Icons.headphones;
      case 'Téléphone':
        return Icons.smartphone;
      default:
        return Icons.inventory_2;
    }
  }

  Future<void> _openPublish() async {
    final published = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const PublishScreen()),
    );
    if (published == true) {
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Annonce publiée !')),
      );
    }
  }

  Future<void> _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(
          items: _items,
          onChanged: () => setState(() {}),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  void _openMessages() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MessagesScreen()),
    );
  }

  Widget _buildList(List<Item> items) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(_error!, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _load, child: const Text('Réessayer')),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: items.isEmpty
          ? ListView(children: const [
              SizedBox(height: 200),
              Center(child: Text('Aucune annonce trouvée')),
            ])
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final color =
                    item.isLost ? Colors.red.shade400 : Colors.green.shade600;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: item.imageBytes != null
                        ? CircleAvatar(
                            radius: 26,
                            backgroundImage: MemoryImage(item.imageBytes!),
                          )
                        : CircleAvatar(
                            radius: 26,
                            backgroundColor: color.withValues(alpha: 0.15),
                            child: Icon(_iconFor(item.category), color: color),
                          ),
                    title: Text(
                      item.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                          '${item.location} • ${item.date}\n${item.description}'),
                    ),
                    isThreeLine: true,
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item.isLost ? 'Perdu' : 'Trouvé',
                        style:
                            const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailsScreen(item: item),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('ESEN Lost & Found'),
        actions: [
          IconButton(
            icon: const Icon(Icons.mail_outline),
            tooltip: 'Mes messages',
            onPressed: _openMessages,
          ),
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Mon profil',
            onPressed: _openProfile,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openPublish,
        icon: const Icon(Icons.add),
        label: const Text('Publier'),
      ),
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Rechercher un objet ou un lieu...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

          // Filtre Perdu / Trouvé
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: _types.map((type) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(type),
                    selected: _type == type,
                    onSelected: (_) => setState(() => _type = type),
                  ),
                );
              }).toList(),
            ),
          ),

          // Filtre par catégorie
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: _categories.map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(cat),
                    selected: _category == cat,
                    onSelected: (_) => setState(() => _category = cat),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 8),

          Expanded(child: _buildList(items)),
        ],
      ),
    );
  }
}
