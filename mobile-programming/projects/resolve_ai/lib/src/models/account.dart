import 'dart:convert';

enum UserRole {
  technician(
    value: 'technician',
    label: 'Técnico de manutenção',
    description: 'Recebe chamados, atualiza estágios e conclui reparos.',
  ),
  requester(
    value: 'requester',
    label: 'Solicitante',
    description: 'Abre pedidos de manutenção e acompanha o andamento.',
  );

  const UserRole({
    required this.value,
    required this.label,
    required this.description,
  });

  final String value;
  final String label;
  final String description;

  static UserRole fromValue(String value) {
    for (final role in UserRole.values) {
      if (role.value == value || role.label == value) {
        return role;
      }
    }
    return UserRole.requester;
  }
}

class Account {
  const Account({
    required this.id,
    required this.name,
    required this.emailOrRegistration,
    required this.password,
    required this.role,
  });

  final String id;
  final String name;
  final String emailOrRegistration;
  final String password;
  final UserRole role;

  bool get isTechnician => role == UserRole.technician;

  Account copyWith({
    String? id,
    String? name,
    String? emailOrRegistration,
    String? password,
    UserRole? role,
  }) {
    return Account(
      id: id ?? this.id,
      name: name ?? this.name,
      emailOrRegistration: emailOrRegistration ?? this.emailOrRegistration,
      password: password ?? this.password,
      role: role ?? this.role,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'emailOrRegistration': emailOrRegistration,
      'password': password,
      'role': role.value,
    };
  }

  factory Account.fromMap(Map<String, dynamic> map) {
    return Account(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      emailOrRegistration: (map['emailOrRegistration'] ?? '').toString(),
      password: (map['password'] ?? '').toString(),
      role: UserRole.fromValue((map['role'] ?? '').toString()),
    );
  }

  String toJson() => jsonEncode(toMap());

  factory Account.fromJson(String source) =>
      Account.fromMap(jsonDecode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'Account(id: $id, name: $name, emailOrRegistration: $emailOrRegistration, role: ${role.value})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Account &&
        other.id == id &&
        other.name == name &&
        other.emailOrRegistration == emailOrRegistration &&
        other.password == password &&
        other.role == role;
  }

  @override
  int get hashCode =>
      Object.hash(id, name, emailOrRegistration, password, role);
}
