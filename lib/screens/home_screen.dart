import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'publish_screen.dart';
import 'details_screen.dart';
import 'profile_screen.dart';

// Modèle d'une annonce (objet perdu ou trouvé)
class Item {
  final String title;
  final String category;
  final String location;
  final String date;
  final String description;
  final bool isLost; // true = perdu, false = trouvé
  final String contact; // email ou téléphone de l'étudiant
  final Uint8List? imageBytes; // photo (optionnelle)
  final bool isMine; // true = publiée par l'étudiant connecté

  const Item({
    required this.title,
    required this.category,
    required this.location,
    required this.date,
    required this.description,
    required this.isLost,
    required this.contact,
    this.imageBytes,
    this.isMine = false,
  });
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

  final List<String> _types = ['Tous', 'Perdu', 'Trouvé'];
  final List<String> _categories = [
    'Toutes',
    'Clés',
    'Portefeuille',
    'Écouteurs',
    'Téléphone',
    'Autres',
  ];

  // Données fictives (seront remplacées par Firestore plus tard)
  final List<Item> _items = [
    const Item(
      title: 'Clés de voiture',
      category: 'Clés',
      location: 'Bibliothèque',
      date: '20/11/2026',
      description: 'Porte-clés bleu avec une petite tour Eiffel.',
      isLost: true,
      contact: 'etudiant1@esen.tn',
    ),
    const Item(
      title: 'Portefeuille noir',
      category: 'Portefeuille',
      location: 'Bibliothèque',
      date: '21/11/2026',
      description: 'Trouvé sur une table, contient une carte étudiant.',
      isLost: false,
      contact: 'etudiant2@esen.tn',
    ),
    const Item(
      title: 'Écouteurs sans fil',
      category: 'Écouteurs',
      location: 'Salle B12',
      date: '22/11/2026',
      description: 'Boîtier blanc, perdus après le cours de 10h.',
      isLost: true,
      contact: 'etudiant3@esen.tn',
    ),
    const Item(
      title: 'Téléphone Samsung',
      category: 'Téléphone',
      location: 'Salle B12',
      date: '22/11/2026',
      description: 'Trouvé sous une chaise, coque grise.',
      isLost: false,
      contact: 'etudiant4@esen.tn',
    ),
    const Item(
      title: 'Carte de transport',
      category: 'Autres',
      location: 'Entrée principale',
      date: '19/11/2026',
      description: 'Carte avec le nom effacé.',
      isLost: false,
      contact: 'etudiant5@esen.tn',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
    final newItem = await Navigator.push<Item>(
      context,
      MaterialPageRoute(builder: (_) => const PublishScreen()),
    );
    if (newItem != null) {
      setState(() => _items.insert(0, newItem));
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

  @override
  Widget build(BuildContext context) {
    final items = _filtered;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('ESEN Lost & Found'),
        actions: [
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

          // Liste des annonces
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('Aucune annonce trouvée'))
                : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final color = item.isLost
                    ? Colors.red.shade400
                    : Colors.green.shade600;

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
                      backgroundImage:
                      MemoryImage(item.imageBytes!),
                    )
                        : CircleAvatar(
                      radius: 26,
                      backgroundColor:
                      color.withValues(alpha: 0.15),
                      child: Icon(_iconFor(item.category),
                          color: color),
                    ),
                    title: Text(
                      item.title,
                      style:
                      const TextStyle(fontWeight: FontWeight.bold),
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
                        style: const TextStyle(
                            color: Colors.white, fontSize: 12),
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
          ),
        ],
      ),
    );
  }
}