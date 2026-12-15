enum AppRole {
  driver('driver'),
  director('director'),
  admin('admin');

  const AppRole(this.value);

  final String value;

  static AppRole? tryParse(String? value) {
    for (final role in AppRole.values) {
      if (role.value == value) {
        return role;
      }
    }
    return null;
  }
}
