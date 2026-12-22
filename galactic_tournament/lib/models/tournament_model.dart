class Tournament {
  final String id;
  final String name;
  final String game;
  final String type;
  final String format;
  final int maxParticipants;
  final String description;
  final DateTime createdAt;

  Tournament({
    required this.id,
    required this.name,
    required this.game,
    required this.type,
    required this.format,
    required this.maxParticipants,
    required this.description,
    required this.createdAt,
  });

  factory Tournament.fromJson(Map<String, dynamic> json) {
    return Tournament(
      id: json['id'] as String,
      name: json['name'] as String,
      game: json['game'] as String,
      type: json['type'] as String,
      format: json['format'] as String,
      maxParticipants: json['maxParticipants'] as int,
      description: json['description'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}