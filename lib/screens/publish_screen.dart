import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'home_screen.dart';
import 'user_session.dart';

class PublishScreen extends StatefulWidget {
  const PublishScreen({super.key});

  @override
  State<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends State<PublishScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _contactController = TextEditingController();
  final _picker = ImagePicker();

  bool _isLost = true;
  String _category = 'Clés';
  DateTime _date = DateTime.now();
  Uint8List? _imageBytes;

  final List<String> _categories = [
    'Clés',
    'Portefeuille',
    'Écouteurs',
    'Téléphone',
    'Autres',
  ];

  @override
  void initState() {
    super.initState();
    // Le contact est rempli avec l'email de l'étudiant connecté
    _contactController.text = UserSession.email;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day/$month/${d.year}';
  }

  Future<void> _pickImage(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1024,
      imageQuality: 80,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() => _imageBytes = bytes);
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choisir depuis la galerie'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Prendre une photo'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final item = Item(
        title: _titleController.text.trim(),
        category: _category,
        location: _locationController.text.trim(),
        date: _formatDate(_date),
        description: _descriptionController.text.trim(),
        isLost: _isLost,
        contact: _contactController.text.trim(),
        imageBytes: _imageBytes,
        isMine: true,
      );
      // Firestore sera utilisé ici plus tard
      Navigator.pop(context, item);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Publier une annonce')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Type : perdu ou trouvé
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: true,
                          label: Text("J'ai perdu"),
                          icon: Icon(Icons.search_off),
                        ),
                        ButtonSegment(
                          value: false,
                          label: Text("J'ai trouvé"),
                          icon: Icon(Icons.check_circle_outline),
                        ),
                      ],
                      selected: {_isLost},
                      onSelectionChanged: (s) =>
                          setState(() => _isLost = s.first),
                    ),

                    const SizedBox(height: 20),

                    // Photo
                    GestureDetector(
                      onTap: _showImageOptions,
                      child: Container(
                        height: 180,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade400),
                        ),
                        child: _imageBytes == null
                            ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo,
                                size: 40, color: Colors.grey),
                            SizedBox(height: 8),
                            Text('Ajouter une photo',
                                style: TextStyle(color: Colors.grey)),
                          ],
                        )
                            : ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.memory(
                            _imageBytes!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Nom de l'objet
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: "Nom de l'objet",
                        prefixIcon: Icon(Icons.label_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                      (value == null || value.trim().isEmpty)
                          ? "Entrez le nom de l'objet"
                          : null,
                    ),

                    const SizedBox(height: 16),

                    // Catégorie
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      decoration: const InputDecoration(
                        labelText: 'Catégorie',
                        prefixIcon: Icon(Icons.category_outlined),
                        border: OutlineInputBorder(),
                      ),
                      items: _categories
                          .map((c) =>
                          DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _category = value);
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    // Date
                    InkWell(
                      onTap: _pickDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          prefixIcon: Icon(Icons.calendar_today),
                          border: OutlineInputBorder(),
                        ),
                        child: Text(_formatDate(_date)),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Lieu
                    TextFormField(
                      controller: _locationController,
                      decoration: const InputDecoration(
                        labelText: 'Lieu',
                        hintText: 'Ex : Bibliothèque, Salle B12...',
                        prefixIcon: Icon(Icons.location_on_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                      (value == null || value.trim().isEmpty)
                          ? 'Entrez le lieu'
                          : null,
                    ),

                    const SizedBox(height: 16),

                    // Description
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        alignLabelWithHint: true,
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(bottom: 60),
                          child: Icon(Icons.notes),
                        ),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                      (value == null || value.trim().isEmpty)
                          ? 'Entrez une description'
                          : null,
                    ),

                    const SizedBox(height: 16),

                    // Contact
                    TextFormField(
                      controller: _contactController,
                      decoration: const InputDecoration(
                        labelText: 'Contact (email ou téléphone)',
                        prefixIcon: Icon(Icons.contact_mail_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                      (value == null || value.trim().isEmpty)
                          ? 'Entrez un moyen de vous contacter'
                          : null,
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: _submit,
                        child: const Text(
                          "Publier l'annonce",
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}