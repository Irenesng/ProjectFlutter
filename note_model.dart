// ../model/note_model.dart
class Note {
  final int? id;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Note({
    this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
  });

  Note copyWith({
    int? id,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Kalau kolom tanggal di DB disimpan sebagai ISO8601 (TEXT)
  /// atau epoch millis (INTEGER), dua-duanya aman di-handle di sini.
  factory Note.fromMap(Map<String, dynamic> map) {
    DateTime _parseDate(dynamic v) {
      if (v == null) return DateTime.now();
      if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
      if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
      return DateTime.now();
    }

    return Note(
      id: map['id'] is int
          ? map['id'] as int
          : (map['id'] == null ? null : int.tryParse('${map['id']}')),
      title: (map['title'] ?? '').toString(),
      content: (map['content'] ?? '').toString(),
      createdAt: _parseDate(map['createdAt'] ?? map['created_at']),
      updatedAt: _parseDate(map['updatedAt'] ?? map['updated_at']),
    );
  }

  /// Sesuaikan dengan skema tabel (snake_case / camelCase).
  /// Di sini aku kirim tanggal sebagai ISO8601 agar universal.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'Note(id: $id, title: $title, updatedAt: $updatedAt)';
  }
}
