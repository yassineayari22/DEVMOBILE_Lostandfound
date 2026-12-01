import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'home_screen.dart';
import 'api_service.dart';
import 'user_session.dart';

class DetailsScreen extends StatelessWidget {
  final Item item;

  const DetailsScreen({super.key, required this.item});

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

  Future<void> _copyContact(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: item.contact));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Contact copié : ${item.contact}')),
    );
  }

  // Envoie un message à l'étudiant qui a publié l'annonce
  Future<void> _contact(BuildContext context) async {
    final controller = TextEditingController(
      text: item.isLost
          ? "Bonjour, j'ai trouvé votre objet « ${item.title} »."
          : "Bonjour, je pense que l'objet « ${item.title} » m'appartient.",
    );

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Message à ${item.authorName}'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Envoyer')),
        ],
      ),
    );
    if (ok != true || controller.text.trim().isEmpty) return;

    try {
      await ApiService.sendMessage(
        postId: item.id!,
        senderId: UserSession.userId!,
        receiverId: item.authorId,
        content: controller.text.trim(),
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Message envoyé à ${item.authorName}')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = item.isLost ? Colors.red.shade400 : Colors.green.shade600;

    return Scaffold(
      appBar: AppBar(title: const Text("Détails de l'objet")),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Photo ou icône
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: item.imageBytes != null
                        ? Image.memory(
                            item.imageBytes!,
                            height: 240,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            height: 240,
                            color: color.withValues(alpha: 0.12),
                            child: Icon(
                              _iconFor(item.category),
                              size: 90,
                              color: color,
                            ),
                          ),
                  ),

                  const SizedBox(height: 20),

                  // Badge Perdu / Trouvé
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item.isLost ? 'Objet perdu' : 'Objet trouvé',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  _InfoRow(
                    icon: Icons.category_outlined,
                    label: 'Catégorie',
                    value: item.category,
                  ),
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    label: 'Lieu',
                    value: item.location,
                  ),
                  _InfoRow(
                    icon: Icons.calendar_today,
                    label: 'Date',
                    value: item.date,
                  ),
                  _InfoRow(
                    icon: Icons.person_outline,
                    label: 'Publié par',
                    value: item.authorName,
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Description',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.description,
                    style: const TextStyle(fontSize: 15, height: 1.5),
                  ),

                  const SizedBox(height: 24),

                  // Carte de contact
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(item.authorName),
                      subtitle: Text(item.contact),
                      trailing: IconButton(
                        icon: const Icon(Icons.copy),
                        tooltip: 'Copier',
                        onPressed: () => _copyContact(context),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Bouton pour contacter l'étudiant par message
                  if (item.isMine)
                    Center(
                      child: Text(
                        "C'est votre annonce",
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    )
                  else
                    SizedBox(
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: () => _contact(context),
                        icon: const Icon(Icons.message_outlined),
                        label: Text(
                          item.isLost
                              ? "J'ai trouvé cet objet"
                              : 'Cet objet est à moi',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          Text('$label : ', style: TextStyle(color: Colors.grey.shade700)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
