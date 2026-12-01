import 'package:flutter/material.dart';
import 'api_service.dart';
import 'user_session.dart';

/// Messagerie : messages reçus et envoyés, avec possibilité de répondre.
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  List<dynamic> _msgs = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ApiService.getMessages(UserSession.userId!);
      if (!mounted) return;
      setState(() => _msgs = data);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _reply(Map<String, dynamic> m) async {
    final sent = m['senderId'] == UserSession.userId;
    final otherId = (sent ? m['receiverId'] : m['senderId']) as int;
    final otherName = '${(sent ? m['receiverName'] : m['senderName']) ?? ''}';
    final controller = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Répondre à $otherName'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Votre message...',
            border: OutlineInputBorder(),
          ),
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
        postId: m['postId'] as int,
        senderId: UserSession.userId!,
        receiverId: otherId,
        content: controller.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Message envoyé')));
      _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes messages')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!),
                      const SizedBox(height: 12),
                      FilledButton(onPressed: _load, child: const Text('Réessayer')),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: _msgs.isEmpty
                      ? ListView(children: const [
                          SizedBox(height: 200),
                          Center(child: Text('Aucun message')),
                        ])
                      : ListView.separated(
                          itemCount: _msgs.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, i) {
                            final m = Map<String, dynamic>.from(_msgs[i]);
                            final sent = m['senderId'] == UserSession.userId;
                            return ListTile(
                              leading: CircleAvatar(
                                child: Icon(sent ? Icons.call_made : Icons.call_received),
                              ),
                              title: Text(
                                sent
                                    ? 'À ${m['receiverName']} • ${m['postTitle']}'
                                    : 'De ${m['senderName']} • ${m['postTitle']}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text('${m['content']}'),
                              trailing: const Icon(Icons.reply),
                              onTap: () => _reply(m),
                            );
                          },
                        ),
                ),
    );
  }
}
