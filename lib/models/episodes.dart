import 'story_action.dart';

class Episode {
  final String title;
  final String description;
  final List<StoryAction> actions;
  const Episode(this.title, this.description, this.actions);

  double get totalSeconds =>
      actions.fold(0, (sum, a) => sum + a.duration);

  String get totalLabel {
    final m = totalSeconds ~/ 60;
    final s = (totalSeconds % 60).round();
    return '$m دقيقة و $s ثانية';
  }
}

int _n = 0;
StoryAction _a(
  String character,
  ActionType type,
  double seconds, {
  List<String> others = const [],
  String crowd = 'بدون',
  String focus = '',
  String text = '',
  String scene = '',
  String prop = 'بدون',
  String outfit = 'عادية',
  String time = 'صباح',
  String camera = 'عادية',
  String emotion = 'عادي',
  String effect = 'بدون',
  String sound = 'بدون',
}) {
  _n++;
  return StoryAction(
    id: 'ep$_n',
    character: character,
    others: others,
    crowd: crowd,
    focus: focus,
    type: type,
    text: text,
    duration: seconds,
    scene: scene,
    prop: prop,
    outfit: outfit,
    timeOfDay: time,
    camera: camera,
    emotion: emotion,
    effect: effect,
    sound: sound,
  );
}

Episode sickSonEpisode() {
  _n = 0;
  final actions = <StoryAction>[
    _a('الرجل خالد', ActionType.wake, 6, scene: 'غرفة نوم', prop: 'سرير', outfit: 'بيجامة نوم', sound: 'منبه', emotion: 'نعسان', camera: 'قريبة على الوش'),
    _a('الرجل خالد', ActionType.stand, 4, scene: 'غرفة نوم', outfit: 'بيجامة نوم', text: 'صباح جديد'),
    _a('الرجل خالد', ActionType.carry, 5, scene: 'حمام', text: 'شال فرشة الأسنان', camera: 'قريبة شديد'),
    _a('الرجل خالد', ActionType.stand, 8, scene: 'حمام', text: 'بيتسوك وبيغسل وشو', effect: 'فقاعات'),
    _a('الرجل خالد', ActionType.open, 5, scene: 'غرفة نوم', prop: 'دولاب', text: 'فتح الدولاب'),
    _a('الرجل خالد', ActionType.search, 6, scene: 'غرفة نوم', prop: 'دولاب', text: 'بيعزل ملابسو'),
    _a('الرجل خالد', ActionType.dress, 8, scene: 'غرفة نوم', outfit: 'بدلة رسمية', text: 'لبس ملابس الشغل'),
    _a('الرجل خالد', ActionType.sit, 5, scene: 'صالة', prop: 'كنبة', outfit: 'بدلة رسمية'),
    _a('الزوجة سارة', ActionType.carry, 6, others: ['الرجل خالد'], scene: 'صالة', prop: 'شاي', text: 'اتفضل الشاي يا خالد', focus: 'الزوجة سارة'),
    _a('الرجل خالد', ActionType.drink, 7, others: ['الزوجة سارة'], scene: 'صالة', prop: 'شاي', text: 'تسلم يدك', emotion: 'مرتاح'),
    _a('الرجل خالد', ActionType.carry, 5, scene: 'صالة', prop: 'شنطة', text: 'شال شنطة المكتب ومفتاح العربية', camera: 'قريبة شديد'),
    _a('الرجل خالد', ActionType.hug, 5, others: ['الزوجة سارة'], scene: 'بيت', text: 'مع السلامة', effect: 'قلوب'),
    _a('الرجل خالد', ActionType.open, 4, scene: 'بيت', prop: 'باب', text: 'فتح باب المنزل'),
    _a('الرجل خالد', ActionType.walk, 6, scene: 'حوش', text: 'ماشي للعربية'),
    _a('الرجل خالد', ActionType.getIn, 5, scene: 'حوش', prop: 'عربية', text: 'ركب العربية'),
    _a('الرجل خالد', ActionType.sit, 6, scene: 'حوش', prop: 'عربية', text: 'دور العربية', sound: 'صوت عربية', camera: 'قريبة على الوش'),
    _a('الرجل خالد', ActionType.getOut, 4, scene: 'حوش', prop: 'عربية'),
    _a('الرجل خالد', ActionType.open, 6, scene: 'حوش', prop: 'باب الحوش', text: 'فتح باب الحوش'),
    _a('الرجل خالد', ActionType.drive, 8, scene: 'حوش', prop: 'عربية', text: 'طلع بالعربية'),
    _a('الرجل خالد', ActionType.drive, 12, scene: 'شارع', prop: 'عربية', crowd: 'ناس في الشارع', text: 'الشارع زحمة، عربات قدامو ووراهو وماشية عكسو', sound: 'كلاكس', camera: 'كاميرا طايرة'),
    _a('الرجل خالد', ActionType.drive, 10, scene: 'مدينة', prop: 'عربية', crowd: 'ناس في الشارع', text: 'دخل المدينة', camera: 'بعيدة'),
    _a('الرجل خالد', ActionType.drive, 8, scene: 'طريق سريع', prop: 'عربية', sound: 'صوت عربية', camera: 'بتتحرك معاهو'),
    _a('الرجل خالد', ActionType.getOut, 5, scene: 'موقف عربيات', prop: 'عربية', text: 'وصل المكتب'),
    _a('الرجل خالد', ActionType.enter, 5, scene: 'شركة', crowd: 'عمال', text: 'صباح الخير يا جماعة'),
    _a('الرجل خالد', ActionType.sit, 6, scene: 'مكتب', prop: 'مكتب وكرسي', outfit: 'بدلة رسمية'),
    _a('الرجل خالد', ActionType.work, 8, scene: 'مكتب', prop: 'كمبيوتر', text: 'فتح الكمبيوتر وبدأ الشغل', camera: 'قريبة على الوش'),
    _a('الرجل خالد', ActionType.phone, 6, scene: 'مكتب', prop: 'تلفون', sound: 'تلفون بيرن', emotion: 'متفاجئ'),
    _a('الزوجة سارة', ActionType.phone, 8, scene: 'بيت', prop: 'تلفون', text: 'خالد، ابنك عيان وسخن شديد', emotion: 'قلقان', focus: 'الزوجة سارة', camera: 'قريبة على الوش'),
    _a('الرجل خالد', ActionType.stand, 4, scene: 'مكتب', text: 'أنا جاي هسي', emotion: 'خايف'),
    _a('الرجل خالد', ActionType.run, 6, scene: 'شركة', text: 'طلع مسرع', camera: 'بتتحرك معاهو'),
    _a('الرجل خالد', ActionType.drive, 10, scene: 'شارع', prop: 'عربية', crowd: 'ناس في الشارع', text: 'سايق مسرع للبيت', sound: 'كلاكس', emotion: 'قلقان'),
    _a('الرجل خالد', ActionType.enter, 5, scene: 'بيت', text: 'وين عمر؟'),
    _a('الطفل عمر', ActionType.sleep, 7, others: ['الزوجة سارة'], scene: 'غرفة نوم', prop: 'سرير', outfit: 'بيجامة نوم', text: 'مسطح في السرير وسخن', emotion: 'تعبان', focus: 'الطفل عمر', camera: 'قريبة على الوش'),
    _a('الرجل خالد', ActionType.carry, 6, others: ['الطفل عمر'], scene: 'غرفة نوم', text: 'شال ابنو في حضنو', effect: 'قلوب'),
    _a('الرجل خالد', ActionType.drive, 8, others: ['الزوجة سارة', 'الطفل عمر'], scene: 'طريق', prop: 'عربية', text: 'ماشين للدكتور'),
    _a('الدكتورة ندى', ActionType.talk, 8, others: ['الطفل عمر', 'الرجل خالد', 'الزوجة سارة'], scene: 'عيادة', outfit: 'زي دكتور', text: 'خليني أفحصو، ما تخافو', focus: 'الدكتورة ندى'),
    _a('الدكتورة ندى', ActionType.stand, 8, others: ['الطفل عمر'], scene: 'عيادة', outfit: 'زي دكتور', text: 'بيفحص الحرارة والصدر', camera: 'قريبة شديد'),
    _a('الدكتورة ندى', ActionType.write, 6, others: ['الرجل خالد'], scene: 'عيادة', outfit: 'زي دكتور', prop: 'قلم', text: 'دي الروشتة، حيكون كويس إن شاء الله', emotion: 'مرتاح'),
    _a('الطفل عمر', ActionType.laugh, 6, others: ['الرجل خالد', 'الزوجة سارة'], scene: 'عيادة', outfit: 'بيجامة نوم', text: 'أنا بقيت أحسن يا بابا', emotion: 'فرحان', effect: 'قلوب'),
    _a('العيلة', ActionType.drive, 8, others: ['الرجل خالد', 'الزوجة سارة', 'الطفل عمر'], scene: 'شارع', prop: 'عربية', time: 'غروب', text: 'راجعين البيت مطمنين', sound: 'موسيقى هادية', camera: 'بعيدة'),
  ];
  return Episode(
    'ابني عيان',
    'حلقة كاملة: صحيان، شغل، مكالمة، ابن عيان، دكتور',
    actions,
  );
}

List<Episode> allEpisodes() => [sickSonEpisode()];
