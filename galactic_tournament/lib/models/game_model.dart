class Game {
  final String id;
  final String name;
  final String? description;
  final String? imageUrl;
  final String? category;

  Game({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
    this.category,
  });

  factory Game.fromJson(Map<String, dynamic> json) {
    return Game(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      imageUrl: json['imageUrl'] as String?,
      category: json['category'] as String?,
    );
  }
}