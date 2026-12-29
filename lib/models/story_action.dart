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
  close('يقفل الباب'),
  getIn('يركب'),
  getOut('ينزل'),
  drive('يسوق'),
  sit('يجلس'),
  sleep('ينوم'),
  wake('يصحى'),
  shower('يستحمى'),
  dress('يغير ملابسو'),
  greet('يسلم'),
  sing('يغني'),
  teach('يعلم'),
  learn('يتعلم'),
  swim('يسبح'),
  fly('يطير'),
  dance('يرقص'),
  eat('ياكل'),
  drink('يشرب'),
  read('يقرا'),
  write('يكتب'),
  phone('يتكلم تلفون'),
  hug('يحضن'),
  clap('يصفق'),
  laugh('يضحك'),
  cry('يبكي'),
  fall('يقع'),
  climb('يتسلق'),
  push('يدفع'),
  pull('يجر'),
  carry('يشيل'),
  throwBall('يرمي'),
  kick('يشوت'),
  fight('يتشاكل'),
  hide('يستخبى'),
  search('يفتش'),
  point('يشاور'),
  bow('ينحني');

  final String label;
  const ActionType(this.label);
}

class StoryAction {
  final String id;
  final String character;
  final List<String> others;
  final String crowd;
  final String focus;
  final ActionType type;
  final String text;
  final double duration;
  final String scene;
  final String prop;
  final String timeOfDay;
  final String weather;
  final String camera;
  final String emotion;
  final String effect;
  final String sound;

  const StoryAction({
    required this.id,
    required this.character,
    this.others = const [],
    this.crowd = 'بدون',
    this.focus = '',
    required this.type,
    this.text = '',
    this.duration = 2,
    this.scene = '',
    this.prop = 'بدون',
    this.timeOfDay = 'نهار',
    this.weather = 'صافي',
    this.camera = 'عادية',
    this.emotion = 'عادي',
    this.effect = 'بدون',
    this.sound = 'بدون',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'character': character,
        'others': others,
        'crowd': crowd,
        'focus': focus,
        'type': type.name,
        'text': text,
        'duration': duration,
        'scene': scene,
        'prop': prop,
        'timeOfDay': timeOfDay,
        'weather': weather,
        'camera': camera,
        'emotion': emotion,
        'effect': effect,
        'sound': sound,
      };

  factory StoryAction.fromJson(Map<String, dynamic> json) {
    return StoryAction(
      id: json['id'] as String,
      character: json['character'] as String,
      others: (json['others'] as List?)?.cast<String>() ?? const [],
      crowd: json['crowd'] as String? ?? 'بدون',
      focus: json['focus'] as String? ?? '',
      type: ActionType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => ActionType.stand,
      ),
      text: json['text'] as String? ?? '',
      duration: (json['duration'] as num?)?.toDouble() ?? 2,
      scene: json['scene'] as String? ?? '',
      prop: json['prop'] as String? ?? 'بدون',
      timeOfDay: json['timeOfDay'] as String? ?? 'نهار',
      weather: json['weather'] as String? ?? 'صافي',
      camera: json['camera'] as String? ?? 'عادية',
      emotion: json['emotion'] as String? ?? 'عادي',
      effect: json['effect'] as String? ?? 'بدون',
      sound: json['sound'] as String? ?? 'بدون',
    );
  }
}

class Catalog {
  static const scenes = <String>[
    'حوش', 'شارع', 'طريق', 'طريق سريع', 'مدينة', 'قرية', 'حي سكني',
    'بيت', 'مكتب', 'شركة', 'دكان', 'سوق', 'مول', 'مطعم', 'كافيه', 'فندق',
    'مدرسة', 'حوش المدرسة', 'فصل', 'جامعة', 'مكتبة', 'مستشفى', 'صيدلية', 'بنك', 'محكمة',
    'مطار', 'طيارة', 'محطة قطر', 'قطر', 'ميناء', 'سفينة',
    'بحر', 'شاطئ', 'جزيرة', 'نهر', 'بحيرة', 'شلال', 'تحت المية',
    'غابة', 'جبل', 'وادي', 'صحراء', 'واحة', 'مزرعة', 'حديقة', 'تلج',
    'قلعة', 'قصر', 'كهف', 'استاد', 'ملعب', 'حديقة حيوان', 'سيرك',
    'غرفة', 'صالة', 'مطبخ', 'حمام', 'سطح', 'بدروم',
    'فضاء', 'قمر', 'كوكب', 'محطة فضاء',
    'مسرح', 'سينما', 'معرض', 'ورشة', 'مصنع', 'مخزن',
  ];

  static const props = <String>[
    'بدون',
    'عربية', 'باص', 'شاحنة', 'قطر', 'طيارة', 'هليكوبتر',
    'سفينة', 'قارب', 'دراجة', 'موتر', 'صاروخ', 'منطاد',
    'حصان', 'جمل', 'كلب', 'قطة', 'طير', 'سمكة',
    'باب الحوش', 'باب', 'شباك', 'كرسي', 'طاولة', 'مكتب وكرسي',
    'سرير', 'كنبة', 'تلفزيون', 'كمبيوتر', 'تلفون',
    'شجرة', 'ورد', 'نار', 'خيمة', 'جسر', 'سلم',
    'كورة', 'شنطة', 'شنطة مدرسة', 'مظلة', 'كتاب', 'قلم', 'مفتاح', 'سبورة',
    'فلوس', 'هدية', 'كيكة', 'شاي', 'قهوة', 'أكل', 'فطور',
    'شمسية بحر', 'رجل تلج', 'فانوس', 'شمعة', 'علم',
  ];

  static const crowds = <String>[
    'بدون', 'طلاب وطالبات', 'أطفال بيلعبو', 'ناس في الشارع', 'ناس السوق',
    'جمهور استاد', 'ركاب', 'عيلة كبيرة', 'جنود', 'راقصين', 'حيوانات',
  ];

  static const times = <String>[
    'فجر', 'صباح', 'نهار', 'عصر', 'غروب', 'ليل', 'نص الليل',
  ];

  static const weathers = <String>[
    'صافي', 'غيوم', 'مطر', 'رعد وبرق', 'تلج', 'ضباب', 'رياح', 'عاصفة رملية', 'قوس قزح',
  ];

  static const cameras = <String>[
    'عادية', 'قريبة على الوش', 'بعيدة', 'من فوق', 'من تحت', 'بتتحرك معاهو', 'زوم للداخل', 'زوم للخارج',
  ];

  static const emotions = <String>[
    'عادي', 'فرحان', 'زعلان', 'غضبان', 'خايف', 'متفاجئ', 'نعسان', 'متحمس', 'خجلان', 'فخور',
  ];

  static const effects = <String>[
    'بدون', 'قلوب', 'نجوم', 'نار', 'دخان', 'انفجار', 'برق', 'فقاعات', 'ورق ملون', 'فراشات', 'غبار',
  ];

  static const sounds = <String>[
    'بدون', 'موسيقى هادية', 'موسيقى حماس', 'موسيقى حزينة', 'طبول', 'نشيد الصباح', 'جرس المدرسة',
    'صوت عربية', 'كلاكس', 'صوت طيارة', 'صوت قطر', 'صوت بحر',
    'صوت مطر', 'رعد', 'عصافير', 'ضحك', 'تصفيق', 'جرس باب', 'تلفون بيرن',
  ];
}
