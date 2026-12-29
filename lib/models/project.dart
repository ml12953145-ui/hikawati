class Project {
  final String id;
  final String title;
  final String scene;
  final List<String> characters;
  final DateTime createdAt;

  const Project({
    required this.id,
    required this.title,
    required this.scene,
    required this.characters,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'scene': scene,
        'characters': characters,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Project.fromJson(Map<String, dynamic> json) => Project(
        id: json['id'] as String,
        title: json['title'] as String,
        scene: json['scene'] as String,
        characters: List<String>.from(json['characters'] as List),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
