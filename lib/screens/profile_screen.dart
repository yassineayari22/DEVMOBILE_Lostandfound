import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'details_screen.dart';
import 'user_session.dart';

class ProfileScreen extends StatefulWidget {
  final List<Item> items; // toutes les annonces
  final VoidCallback onChanged; // prévient la page Home après un changement

  const ProfileScreen({
    super.key,
    required this.items,
    required this.onChanged,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Item> get _mine => widget.items.where((i) => i.isMine).toList();

  Future<void> _confirmDelete(Item item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Supprimer l'annonce ?"),
        content: Text('« ${item.title} » sera supprimée.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok == true) {
      setState(() => widget.items.remove(item));
      widget.onChanged();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Annonce supprimée')),
      );
    }
  }

  void _logout() {
    UserSession.logout();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final mine = _mine;
    final lostCount = mine.where((i) => i.isLost).length;
    final foundCount = mine.length - lostCount;
    final name = UserSession.name.isEmpty ? 'Étudiant' : UserSession.name;
    final initial = name[0].toUpperCase();

    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Informations de l'étudiant
                Center(
                  child: CircleAvatar(
                    radius: 44,
                    backgroundColor: const Color(0xFF2866A5),
                    child: Text(
                      initial,
                      style: const TextStyle(
                        fontSize: 36,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  UserSession.email,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Étudiant ESEN',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),

                const SizedBox(height: 20),

                // Statistiques
                Row(
                  children: [
                    _StatCard(
                      label: 'Annonces',
                      value: mine.length,
                      color: const Color(0xFF2866A5),
                    ),
                    const SizedBox(width: 10),
                    _StatCard(
                      label: 'Perdus',
                      value: lostCount,
                      color: Colors.red.shade400,
                    ),
                    const SizedBox(width: 10),
                    _StatCard(
                      label: 'Trouvés',
                      value: foundCount,
                      color: Colors.green.shade600,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                const Text(
                  'Mes annonces',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),

                if (mine.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      "Vous n'avez publié aucune annonce.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  )
                else
                  ...mine.map((item) {
                    final color = item.isLost
                        ? Colors.red.shade400
                        : Colors.green.shade600;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ListTile(
                        leading: item.imageBytes != null
                            ? CircleAvatar(
                          backgroundImage: MemoryImage(item.imageBytes!),
                        )
                            : CircleAvatar(
                          backgroundColor: color.withValues(alpha: 0.15),
                          child: Icon(Icons.inventory_2, color: color),
                        ),
                        title: Text(
                          item.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${item.isLost ? "Perdu" : "Trouvé"} • '
                              '${item.location} • ${item.date}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          color: Colors.red.shade400,
                          tooltip: 'Supprimer',
                          onPressed: () => _confirmDelete(item),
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
                  }),

                const SizedBox(height: 24),

                SizedBox(
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout),
                    label: const Text('Se déconnecter'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: color, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}