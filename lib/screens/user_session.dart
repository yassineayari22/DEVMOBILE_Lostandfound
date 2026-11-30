// Gère les comptes et l'étudiant connecté
// (Firebase Authentication remplacera cette partie plus tard)
class UserSession {
  static String name = '';
  static String email = '';

  // Comptes créés : email -> (nom, mot de passe)
  static final Map<String, _Account> _accounts = {};

  // Vrai seulement pour une adresse qui se termine par @esen.tn
  static bool isEsenEmail(String value) {
    return RegExp(r'^[a-z0-9._%+-]+@esen\.tn$')
        .hasMatch(value.trim().toLowerCase());
  }

  // Retourne null si le compte est créé, sinon le message d'erreur
  static String? register(String fullName, String emailInput, String password) {
    final key = emailInput.trim().toLowerCase();

    if (!isEsenEmail(key)) {
      return 'Seules les adresses @esen.tn sont acceptées';
    }
    if (_accounts.containsKey(key)) {
      return 'Un compte existe déjà avec cet email';
    }

    _accounts[key] = _Account(fullName.trim(), password);
    return null;
  }

  // Retourne null si la connexion réussit, sinon le message d'erreur
  static String? login(String emailInput, String password) {
    final key = emailInput.trim().toLowerCase();

    if (!isEsenEmail(key)) {
      return 'Seules les adresses @esen.tn sont acceptées';
    }

    final account = _accounts[key];
    if (account == null) {
      return "Aucun compte avec cet email. Créez d'abord un compte";
    }
    if (account.password != password) {
      return 'Mot de passe incorrect';
    }

    UserSession.name = account.name;
    UserSession.email = key;
    return null;
  }

  static void logout() {
    name = '';
    email = '';
  }
}

class _Account {
  final String name;
  final String password;

  const _Account(this.name, this.password);
}
