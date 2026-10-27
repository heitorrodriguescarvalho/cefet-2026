import 'dart:convert';

class AccountProfile {
  final String id;
  final String name;
  final String colorValue;

  const AccountProfile({
    required this.id,
    required this.name,
    required this.colorValue,
  });

  AccountProfile copyWith({String? id, String? name, String? colorValue}) {
    return AccountProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'colorValue': colorValue};
  }

  factory AccountProfile.fromMap(Map<String, dynamic> map) {
    return AccountProfile(
      id: map['id'] as String,
      name: map['name'] as String,
      colorValue: map['colorValue'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory AccountProfile.fromJson(String source) =>
      AccountProfile.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() =>
      'AccountProfile(id: $id, name: $name, colorValue: $colorValue)';

  @override
  bool operator ==(covariant AccountProfile other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.name == name &&
        other.colorValue == colorValue;
  }

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ colorValue.hashCode;
}
