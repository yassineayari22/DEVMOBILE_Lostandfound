import 'api_service.dart';

// Gère l'étudiant connecté (les comptes sont maintenant sur le serveur Java)
class UserSession {
  static int? userId;
  static String name = '';
  static String email = '';

  // Vrai seulement pour une adresse qui se termine par @esen.tn
  static bool isEsenEmail(String value) {
    return RegExp(r'^[a-z0-9._%+-]+@esen\.tn$')
        .hasMatch(value.trim().toLowerCase());
  }

  // Retourne null si le compte est créé, sinon le message d'erreur
  static Future<String?> register(
      String fullName, String emailInput, String password) async {
    final key = emailInput.trim().toLowerCase();
    if (!isEsenEmail(key)) {
      return 'Seules les adresses @esen.tn sont acceptées';
    }
    try {
      await ApiService.register(fullName.trim(), key, password);
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  // Retourne null si la connexion réussit, sinon le message d'erreur
  static Future<String?> login(String emailInput, String password) async {
    final key = emailInput.trim().toLowerCase();
    if (!isEsenEmail(key)) {
      return 'Seules les adresses @esen.tn sont acceptées';
    }
    try {
      final u = await ApiService.login(key, password);
      userId = u['id'] as int;
      name = '${u['name']}';
      email = '${u['email']}';
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  static void logout() {
    userId = null;
    name = '';
    email = '';
  }
}
