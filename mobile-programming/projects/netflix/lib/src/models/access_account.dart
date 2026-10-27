import 'dart:convert';

class AccessAccount {
  final String email;
  final String password;

  const AccessAccount({required this.email, required this.password});

  AccessAccount copyWith({String? email, String? password}) {
    return AccessAccount(
      email: email ?? this.email,
      password: password ?? this.password,
    );
  }

  Map<String, dynamic> toMap() {
    return {'email': email, 'password': password};
  }

  factory AccessAccount.fromMap(Map<String, dynamic> map) {
    return AccessAccount(
      email: map['email'] as String,
      password: map['password'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory AccessAccount.fromJson(String source) =>
      AccessAccount.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() => 'AccessAccount(email: $email, password: $password)';

  @override
  bool operator ==(covariant AccessAccount other) {
    if (identical(this, other)) return true;

    return other.email == email && other.password == password;
  }

  @override
  int get hashCode => email.hashCode ^ password.hashCode;
}
