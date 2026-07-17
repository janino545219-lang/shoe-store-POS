class AuthCredentials {
  static const _accounts = [
    _Account(email: 'admin@brewco.ph', password: 'admin123', role: 'admin'),
    _Account(email: 'cashier@brewco.ph', password: 'cashier123', role: 'cashier'),
  ];

  // Returns the role string on success, null on invalid credentials.
  static String? authenticate(String email, String password) {
    for (final a in _accounts) {
      if (a.email == email.trim().toLowerCase() && a.password == password) {
        return a.role;
      }
    }
    return null;
  }
}

class _Account {
  final String email, password, role;
  const _Account(
      {required this.email, required this.password, required this.role});
}
