enum ActionType {
  stand('وقوف'),
  walk('مشي'),
  run('جري'),
  talk('كلام'),
  wave('تلويح'),
  jump('قفز'),
  enter('دخول'),
  exit('خروج'),
  open('يفتح الباب'),
  getIn('يركب'),
  drive('يسوق'),
  sit('يجلس'),
  sleep('ينوم'),
  swim('يسبح'),
  fly('يطير'),
  dance('يرقص');

  final String label;
  const ActionType(this.label);
}

class StoryAction {
  final String id;
  final String character;
  final ActionType type;
  final String text;
  final double duration;
  final String scene;
  final String prop;

  const StoryAction({
    required this.id,
    required this.character,
    required this.type,
    this.text = '',
    this.duration = 2,
    this.scene = '',
    this.prop = 'بدون',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'character': character,
        'type': type.name,
        'text': text,
        'duration': duration,
        'scene': scene,
        'prop': prop,
      };

  factory StoryAction.fromJson(Map<String, dynamic> json) {
    return StoryAction(
      id: json['id'] as String,
      character: json['character'] as String,
      type: ActionType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => ActionType.stand,
      ),
      text: json['text'] as String? ?? '',
      duration: (json['duration'] as num?)?.toDouble() ?? 2,
      scene: json['scene'] as String? ?? '',
      prop: json['prop'] as String? ?? 'بدون',
    );
  }
}

class Catalog {
  static const scenes = <String>[
    'حوش',
    'شارع',
    'طريق',
    'مدينة',
    'قرية',
    'مكتب',
    'دكان',
    'سوق',
    'مطعم',
    'مدرسة',
    'جامعة',
    'مستشفى',
    'مطار',
    'طيارة',
    'محطة قطر',
    'ميناء',
    'بحر',
    'جزيرة',
    'نهر',
    'غابة',
    'جبل',
    'صحراء',
    'مزرعة',
    'حديقة',
    'تلج',
    'قلعة',
    'استاد',
    'حديقة حيوان',
    'غرفة',
    'مطبخ',
    'فضاء',
  ];

  static const props = <String>[
    'بدون',
    'عربية',
    'باص',
    'قطر',
    'طيارة',
    'هليكوبتر',
    'سفينة',
    'قارب',
    'دراجة',
    'موتر',
    'صاروخ',
    'حصان',
    'باب الحوش',
    'كرسي',
    'مكتب وكرسي',
    'سرير',
    'شجرة',
  ];
}
