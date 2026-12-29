enum ActionType {
  walk,
  talk,
  sit,
  stand,
  drink,
  wave,
  point,
  laugh,
  sleep,
  enter,
  exit,
}

extension ActionTypeLabel on ActionType {
  String get label {
    switch (this) {
      case ActionType.walk:
        return 'يمشي';
      case ActionType.talk:
        return 'يتكلم';
      case ActionType.sit:
        return 'يقعد';
      case ActionType.stand:
        return 'يقيف';
      case ActionType.drink:
        return 'يشرب';
      case ActionType.wave:
        return 'يلوح';
      case ActionType.point:
        return 'يشاور';
      case ActionType.laugh:
        return 'يضحك';
      case ActionType.sleep:
        return 'ينوم';
      case ActionType.enter:
        return 'يدخل';
      case ActionType.exit:
        return 'يطلع';
    }
  }
}

class StoryAction {
  final String id;
  final String character;
  final ActionType type;
  final String text;
  final double duration;

  const StoryAction({
    required this.id,
    required this.character,
    required this.type,
    this.text = '',
    this.duration = 2,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'character': character,
        'type': type.name,
        'text': text,
        'duration': duration,
      };

  factory StoryAction.fromJson(Map<String, dynamic> json) => StoryAction(
        id: json['id'] as String,
        character: json['character'] as String,
        type: ActionType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => ActionType.stand,
        ),
        text: (json['text'] ?? '') as String,
        duration: ((json['duration'] ?? 2) as num).toDouble(),
      );
}
