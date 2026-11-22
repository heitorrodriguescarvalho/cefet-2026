import 'dart:convert';

enum TicketStatus {
  open(
    value: 'open',
    label: 'Aberto',
    shortLabel: 'Aberto',
    stepIndex: 0,
  ),
  inProgress(
    value: 'in_progress',
    label: 'Em andamento',
    shortLabel: 'Em andamento',
    stepIndex: 1,
  ),
  done(
    value: 'done',
    label: 'Concluído',
    shortLabel: 'Concluído',
    stepIndex: 2,
  );

  const TicketStatus({
    required this.value,
    required this.label,
    required this.shortLabel,
    required this.stepIndex,
  });

  final String value;
  final String label;
  final String shortLabel;
  final int stepIndex;

  static TicketStatus fromValue(String value) {
    if (value == 'waiting_part' || value == 'Aguardando peça') {
      return TicketStatus.inProgress;
    }
    for (final status in TicketStatus.values) {
      if (status.value == value || status.label == value) {
        return status;
      }
    }
    return TicketStatus.open;
  }
}

enum TicketPriority {
  low(value: 'low', label: 'Baixa'),
  medium(value: 'medium', label: 'Média'),
  high(value: 'high', label: 'Alta'),
  critical(value: 'critical', label: 'Crítica');

  const TicketPriority({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  static TicketPriority fromValue(String value) {
    for (final priority in TicketPriority.values) {
      if (priority.value == value || priority.label == value) {
        return priority;
      }
    }
    return TicketPriority.medium;
  }
}

class Ticket {
  const Ticket({
    required this.id,
    required this.title,
    required this.category,
    required this.location,
    required this.priority,
    required this.status,
    required this.description,
    required this.requesterName,
    required this.assigneeName,
    required this.createdAt,
    this.photoPaths = const [],
  });

  final String id;
  final String title;
  final String category;
  final String location;
  final TicketPriority priority;
  final TicketStatus status;
  final String description;
  final String requesterName;
  final String assigneeName;
  final DateTime createdAt;
  final List<String> photoPaths;

  String get formattedCreatedAt {
    final day = createdAt.day.toString().padLeft(2, '0');
    final month = createdAt.month.toString().padLeft(2, '0');
    final hour = createdAt.hour.toString().padLeft(2, '0');
    final minute = createdAt.minute.toString().padLeft(2, '0');
    return '$day/$month às $hour:$minute';
  }

  String get relativeCreatedAt {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) {
      return 'agora';
    }
    if (diff.inHours < 1) {
      return 'há ${diff.inMinutes} min';
    }
    if (diff.inHours < 24) {
      return 'há ${diff.inHours} h';
    }
    if (diff.inDays == 1) {
      return 'ontem';
    }
    return 'há ${diff.inDays} d';
  }

  Ticket copyWith({
    String? id,
    String? title,
    String? category,
    String? location,
    TicketPriority? priority,
    TicketStatus? status,
    String? description,
    String? requesterName,
    String? assigneeName,
    DateTime? createdAt,
    List<String>? photoPaths,
  }) {
    return Ticket(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      location: location ?? this.location,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      description: description ?? this.description,
      requesterName: requesterName ?? this.requesterName,
      assigneeName: assigneeName ?? this.assigneeName,
      createdAt: createdAt ?? this.createdAt,
      photoPaths: photoPaths ?? this.photoPaths,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'location': location,
      'priority': priority.value,
      'status': status.value,
      'description': description,
      'requesterName': requesterName,
      'assigneeName': assigneeName,
      'createdAt': createdAt.toIso8601String(),
      'photoPaths': photoPaths,
    };
  }

  factory Ticket.fromMap(Map<String, dynamic> map) {
    final rawPhotos = map['photoPaths'];
    final photos = rawPhotos is List
        ? rawPhotos.map((item) => item.toString()).toList()
        : <String>[];

    return Ticket(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      category: _normalizeCategory((map['category'] ?? '').toString()),
      location: (map['location'] ?? '').toString(),
      priority: TicketPriority.fromValue((map['priority'] ?? '').toString()),
      status: TicketStatus.fromValue((map['status'] ?? '').toString()),
      description: (map['description'] ?? '').toString(),
      requesterName: (map['requesterName'] ?? '').toString(),
      assigneeName: (map['assigneeName'] ?? '').toString(),
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.now(),
      photoPaths: photos,
    );
  }

  String toJson() => jsonEncode(toMap());

  factory Ticket.fromJson(String source) =>
      Ticket.fromMap(jsonDecode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'Ticket(id: $id, title: $title, status: ${status.value}, priority: ${priority.value})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Ticket &&
        other.id == id &&
        other.title == title &&
        other.category == category &&
        other.location == location &&
        other.priority == priority &&
        other.status == status &&
        other.description == description &&
        other.requesterName == requesterName &&
        other.assigneeName == assigneeName &&
        other.createdAt == createdAt &&
        _listEquals(other.photoPaths, photoPaths);
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    category,
    location,
    priority,
    status,
    description,
    requesterName,
    assigneeName,
    createdAt,
    Object.hashAll(photoPaths),
  );

  static String _normalizeCategory(String raw) {
    return switch (raw) {
      'plumbing' => 'Hidráulica',
      'electrical' => 'Elétrica',
      'hvac' => 'Climatização',
      'infrastructure' => 'Infraestrutura',
      'it' => 'TI',
      _ => raw,
    };
  }

  static bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
