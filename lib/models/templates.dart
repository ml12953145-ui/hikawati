import 'story_action.dart';

class StoryTemplate {
  final String title;
  final String genre;
  final String description;
  final List<StoryAction> Function() build;
  const StoryTemplate(this.title, this.genre, this.description, this.build);
}

int _n = 0;
StoryAction _a(
  String character,
  ActionType type, {
  List<String> others = const [],
  String crowd = 'بدون',
  String text = '',
  String scene = '',
  String prop = 'بدون',
  String outfit = 'عادية',
  String time = 'نهار',
  String weather = 'صافي',
  String camera = 'عادية',
  String emotion = 'عادي',
  String effect = 'بدون',
  String sound = 'بدون',
}) {
  _n++;
  return StoryAction(
    id: 'tpl$_n',
    character: character,
    others: others,
    crowd: crowd,
    type: type,
    text: text,
    duration: 3,
    scene: scene,
    prop: prop,
    outfit: outfit,
    timeOfDay: time,
    weather: weather,
    camera: camera,
    emotion: emotion,
    effect: effect,
    sound: sound,
  );
}

// خطوة: المشهد، الحركة، الكلام، الأداة
typedef _Step = (String, ActionType, String, String);

List<StoryAction> _seq(
  String hero,
  String outfit,
  List<_Step> steps, {
  List<String> others = const [],
  String crowd = 'بدون',
  String time = 'نهار',
  String weather = 'صافي',
  String sound = 'بدون',
}) {
  return steps
      .map((s) => _a(
            hero,
            s.$2,
            scene: s.$1,
            text: s.$3,
            prop: s.$4,
            outfit: outfit,
            others: others,
            crowd: crowd,
            time: time,
            weather: weather,
            sound: sound,
          ))
      .toList();
}

List<StoryAction> _hara() {
  _n = 0;
  return [
    _a('الحاج محمود', ActionType.wake, scene: 'غرفة نوم', prop: 'سرير', outfit: 'بيجامة نوم', time: 'فجر', sound: 'أذان', emotion: 'نعسان'),
    _a('الحاج محمود', ActionType.pray, scene: 'جامع', outfit: 'جلابية', time: 'فجر', crowd: 'مصلين', camera: 'بعيدة'),
    _a('الحاجة فاطمة', ActionType.cook, scene: 'مطبخ', time: 'صباح', text: 'الشاي جاهز يا حاج', sound: 'عصافير'),
    _a('الأم سارة', ActionType.wake, others: ['الطفل عمر'], scene: 'غرفة نوم', prop: 'سرير', time: 'صباح', text: 'قوم يا عمر، المدرسة', sound: 'منبه'),
    _a('الطفل عمر', ActionType.shower, scene: 'حمام', time: 'صباح', effect: 'فقاعات'),
    _a('الطفل عمر', ActionType.dress, scene: 'غرفة', outfit: 'زي مدرسة', time: 'صباح', prop: 'شنطة مدرسة'),
    _a('الطفل عمر', ActionType.eat, others: ['الأم سارة', 'الأب خالد'], scene: 'مطبخ', prop: 'شاي', time: 'صباح', text: 'الشاي مع الكيكة أحلى حاجة'),
    _a('الأب خالد', ActionType.dress, scene: 'غرفة', outfit: 'بدلة رسمية', time: 'صباح', text: 'أنا ماشي الشغل'),
    _a('الشاب يوسف', ActionType.run, scene: 'شارع', outfit: 'رياضية', time: 'صباح', crowd: 'ناس في الشارع', camera: 'بتتحرك معاهو'),
    _a('الجارة أم أحمد', ActionType.clean, scene: 'حوش', time: 'صباح', text: 'صباح الخير يا جيران'),
    _a('الطفل عمر', ActionType.hug, others: ['الأم سارة'], scene: 'بيت', time: 'صباح', text: 'مع السلامة يا أمي', effect: 'قلوب'),
    _a('الطفل عمر', ActionType.open, scene: 'حوش', prop: 'باب الحوش', time: 'صباح'),
    _a('الطفل عمر', ActionType.drive, scene: 'شارع', prop: 'دراجة', time: 'صباح', crowd: 'ناس في الشارع', camera: 'بتتحرك معاهو'),
    _a('الطفل عمر', ActionType.greet, others: ['الصديق علي', 'الصديقة نور'], scene: 'شارع', time: 'صباح', text: 'صباح الخير يا أصحاب', emotion: 'فرحان'),
    _a('الأب خالد', ActionType.drive, scene: 'طريق', prop: 'عربية', outfit: 'بدلة رسمية', time: 'صباح', sound: 'صوت عربية', camera: 'بعيدة'),
    _a('الحاج محمود', ActionType.shop, others: ['البائع حسن'], scene: 'سوق شعبي', outfit: 'جلابية', time: 'صباح', crowd: 'ناس السوق', sound: 'صوت سوق', text: 'عاوز خبز ولبن وخضار'),
    _a('الشاب يوسف', ActionType.work, scene: 'ورشة', outfit: 'زي شغل', time: 'نهار', text: 'الشغل ده محتاج تركيز'),
    _a('الأم سارة', ActionType.phone, scene: 'صالة', time: 'نهار', text: 'أيوه يا أمي، نحنا كويسين', sound: 'تلفون بيرن'),
    _a('الطفل عمر', ActionType.sing, others: ['الصديق علي', 'الصديقة نور'], scene: 'حوش المدرسة', crowd: 'طلاب وطالبات', time: 'صباح', sound: 'نشيد الصباح', prop: 'علم', camera: 'بعيدة'),
    _a('المعلمة هدى', ActionType.teach, scene: 'فصل', crowd: 'طلاب وطالبات', time: 'نهار', text: 'درس اليوم عن الحيوانات', prop: 'سبورة'),
    _a('الطفل عمر', ActionType.eat, others: ['الصديق علي', 'الصديقة نور'], scene: 'حوش المدرسة', prop: 'فطور', time: 'نهار', crowd: 'أطفال بيلعبو', emotion: 'فرحان'),
    _a('الأب خالد', ActionType.work, scene: 'مكتب', outfit: 'بدلة رسمية', prop: 'كمبيوتر', time: 'نهار', text: 'الاجتماع بعد ساعة'),
    _a('الحاجة فاطمة', ActionType.cook, scene: 'مطبخ', time: 'عصر', prop: 'غدا', text: 'الغدا قرب يجهز'),
    _a('الطفل عمر', ActionType.kick, others: ['الصديق علي', 'الشاب يوسف'], scene: 'ملعب', prop: 'كورة', outfit: 'زي كورة', time: 'عصر', crowd: 'أطفال بيلعبو', emotion: 'متحمس'),
    _a('الجارة أم أحمد', ActionType.talk, others: ['الأم سارة'], scene: 'حوش', time: 'عصر', text: 'سمعتي خبر العرس؟', sound: 'ضحك'),
    _a('الأب خالد', ActionType.drive, scene: 'طريق', prop: 'عربية', time: 'غروب', sound: 'كلاكس'),
    _a('العيلة', ActionType.eat, others: ['الأب خالد', 'الأم سارة', 'الطفل عمر', 'الحاج محمود', 'الحاجة فاطمة'], scene: 'صالة', prop: 'عشا', time: 'ليل', text: 'أحلى حاجة لمة العيلة', effect: 'قلوب', camera: 'بعيدة'),
    _a('الحاج محمود', ActionType.talk, others: ['الطفل عمر'], scene: 'صالة', time: 'ليل', text: 'كان يا ما كان، في قديم الزمان', emotion: 'مرتاح'),
    _a('الطفل عمر', ActionType.sleep, scene: 'غرفة نوم', prop: 'سرير', outfit: 'بيجامة نوم', time: 'ليل', sound: 'موسيقى هادية', effect: 'نجوم'),
    _a('الحارة', ActionType.stand, scene: 'حي سكني', time: 'نص الليل', camera: 'بعيدة شديد', sound: 'موسيقى هادية', text: 'وتصبح الحارة على خير'),
  ];
}

final templates = <StoryTemplate>[
  // حياة يومية
  StoryTemplate('يوم في الحارة', 'حياة يومية', 'طفل وأم وأب وشاب وعجوز وجيران من الفجر لنص الليل', _hara),
  StoryTemplate('يوم الطفل والمدرسة', 'حياة يومية', 'من الصحيان للطابور للفصل للرجوع', () => _seq('الطفل عمر', 'زي مدرسة', [
        ('غرفة نوم', ActionType.wake, 'صباح الخير', 'سرير'),
        ('حمام', ActionType.shower, '', 'بدون'),
        ('مطبخ', ActionType.eat, 'شاي وكيكة', 'شاي'),
        ('حوش', ActionType.open, '', 'باب الحوش'),
        ('شارع', ActionType.drive, '', 'دراجة'),
        ('حوش المدرسة', ActionType.sing, 'نشيد الصباح', 'علم'),
        ('فصل', ActionType.learn, '', 'كتاب'),
        ('حوش المدرسة', ActionType.eat, 'وقت الفطور', 'فطور'),
        ('شارع', ActionType.walk, 'راجع البيت', 'شنطة مدرسة'),
        ('بيت', ActionType.hug, 'رجعت يا أمي', 'بدون'),
      ], time: 'صباح', crowd: 'طلاب وطالبات')),
  StoryTemplate('يوم الأم', 'حياة يومية', 'أم تصحى قبل الكل وتنوم بعد الكل', () => _seq('الأم سارة', 'عادية', [
        ('مطبخ', ActionType.cook, 'الفطور جاهز', 'فطور'),
        ('غرفة نوم', ActionType.wake, 'قومو يا أولاد', 'سرير'),
        ('سوق', ActionType.shop, 'خضار اليوم', 'خضار'),
        ('صالة', ActionType.clean, '', 'بدون'),
        ('مطبخ', ActionType.cook, 'الغدا على النار', 'غدا'),
        ('حوش', ActionType.talk, 'ونسة مع الجارة', 'شاي'),
        ('صالة', ActionType.phone, 'أيوه يا أمي', 'تلفون'),
        ('غرفة نوم', ActionType.sleep, 'أخيراً راحة', 'سرير'),
      ], time: 'صباح')),
  StoryTemplate('يوم الأب والشغل', 'حياة يومية', 'من البيت للمكتب للرجوع', () => _seq('الأب خالد', 'بدلة رسمية', [
        ('بيت', ActionType.eat, '', 'قهوة'),
        ('حوش', ActionType.getIn, '', 'عربية'),
        ('طريق', ActionType.drive, '', 'عربية'),
        ('مكتب', ActionType.work, 'اجتماع مهم', 'كمبيوتر'),
        ('قاعة اجتماعات', ActionType.talk, 'خطتنا كده', 'بدون'),
        ('مطعم', ActionType.eat, 'غدا مع الزملاء', 'غدا'),
        ('طريق', ActionType.drive, '', 'عربية'),
        ('بيت', ActionType.hug, 'رجعت يا أولاد', 'بدون'),
      ])),
  StoryTemplate('يوم الشاب', 'حياة يومية', 'جري وشغل وأصحاب وكورة', () => _seq('الشاب يوسف', 'كاجوال جينز وتيشيرت', [
        ('شارع', ActionType.run, '', 'بدون'),
        ('محطة باص', ActionType.wait, 'الباص اتأخر', 'بدون'),
        ('باص', ActionType.sit, '', 'باص'),
        ('ورشة', ActionType.work, '', 'بدون'),
        ('كافيه', ActionType.drink, 'قهوة مع الأصحاب', 'قهوة'),
        ('ملعب', ActionType.kick, 'قووول', 'كورة'),
        ('شارع', ActionType.walk, '', 'تلفون'),
        ('غرفة', ActionType.sleep, '', 'سرير'),
      ], crowd: 'ناس في الشارع')),
  StoryTemplate('يوم الحاج', 'حياة يومية', 'صلاة وسوق وحكايات زمان', () => _seq('الحاج محمود', 'جلابية', [
        ('جامع', ActionType.pray, '', 'بدون'),
        ('سوق شعبي', ActionType.shop, 'السلام عليكم', 'شنطة'),
        ('حلاق', ActionType.sit, 'قص لي شعري', 'كرسي'),
        ('حديقة', ActionType.sit, 'هوا نضيف', 'شجرة'),
        ('صالة', ActionType.talk, 'زمان كنا...', 'شاي'),
        ('غرفة نوم', ActionType.sleep, '', 'سرير'),
      ], time: 'صباح', crowd: 'ناس السوق')),
  StoryTemplate('يوم الجيران', 'حياة يومية', 'ونسة ومساعدة ولمة حوش', () => _seq('الجارة أم أحمد', 'توب', [
        ('حوش', ActionType.clean, 'صباح الخير', 'بدون'),
        ('دكان', ActionType.shop, '', 'خبز'),
        ('حوش', ActionType.talk, 'سمعتي الخبر؟', 'شاي'),
        ('مطبخ', ActionType.carry, 'ودي الأكل للجارة', 'غدا'),
        ('شارع', ActionType.greet, 'أهلاً وسهلاً', 'بدون'),
        ('حوش', ActionType.laugh, '', 'قهوة'),
      ], others: ['الأم سارة'], time: 'عصر')),
  StoryTemplate('يوم السوق', 'حياة يومية', 'بائع وزبائن ومساومة', () => _seq('البائع حسن', 'جلابية', [
        ('سوق شعبي', ActionType.open, 'فتحنا الدكان', 'باب'),
        ('سوق شعبي', ActionType.talk, 'اتفضل يا زبون', 'خضار'),
        ('بقالة', ActionType.pay, 'الباقي عندك', 'فلوس'),
        ('سوق', ActionType.carry, 'بضاعة جديدة', 'شنطة'),
        ('مطعم', ActionType.eat, 'استراحة غدا', 'غدا'),
        ('سوق شعبي', ActionType.close, 'قفلنا، بكرة نكمل', 'باب'),
      ], crowd: 'ناس السوق', sound: 'صوت سوق')),
  StoryTemplate('يوم المزارع', 'حياة يومية', 'حقل وموية وحصاد', () => _seq('المزارع علي', 'زي مزارع', [
        ('مزرعة', ActionType.walk, 'بسم الله', 'بدون'),
        ('حقل', ActionType.work, 'نسقي الزرع', 'بدون'),
        ('حقل', ActionType.carry, 'حصاد اليوم', 'خضار'),
        ('سوق', ActionType.shop, 'أبيع المحصول', 'فواكه'),
        ('بيت', ActionType.eat, '', 'عشا'),
        ('حوش', ActionType.sit, 'يوم تعب لكن حلو', 'شاي'),
      ], time: 'صباح', sound: 'عصافير')),
  StoryTemplate('ليلة العرس', 'حياة يومية', 'عريس وعروسة وزغاريد ورقص', () => _seq('العريس كريم', 'زي عريس', [
        ('غرفة', ActionType.dress, '', 'بدون'),
        ('عرس', ActionType.enter, '', 'بالونات'),
        ('عرس', ActionType.hug, 'مبروك علينا', 'بدون'),
        ('عرس', ActionType.dance, '', 'بدون'),
        ('عرس', ActionType.eat, '', 'كيكة'),
        ('شارع', ActionType.drive, '', 'عربية'),
      ], others: ['العروسة ليلى'], crowd: 'ضيوف عرس', time: 'ليل', sound: 'زغاريد')),
  StoryTemplate('رحلة العيلة', 'حياة يومية', 'عربية وطريق وبحر', () => _seq('الأب خالد', 'عادية', [
        ('حوش', ActionType.carry, 'جاهزين؟', 'شنطة'),
        ('طريق سريع', ActionType.drive, '', 'عربية'),
        ('حديقة', ActionType.eat, '', 'فطور'),
        ('شاطئ', ActionType.swim, '', 'بدون'),
        ('شاطئ', ActionType.sit, 'غروب جميل', 'شمسية بحر'),
        ('طريق', ActionType.drive, 'راجعين', 'عربية'),
      ], others: ['الأم سارة', 'الطفل عمر'], time: 'نهار')),

  // أكشن
  StoryTemplate('مطاردة في المدينة', 'أكشن', 'شرطي يطارد لص في الشوارع', () => _seq('الشرطي سامر', 'زي شرطي', [
        ('شارع', ActionType.run, 'وقف مكانك', 'بدون'),
        ('زقاق', ActionType.jump, '', 'بدون'),
        ('سوق', ActionType.push, 'وسعو الطريق', 'بدون'),
        ('سطح', ActionType.climb, '', 'سلم'),
        ('شارع', ActionType.drive, '', 'عربية'),
        ('ميدان', ActionType.fight, 'انتهت اللعبة', 'بدون'),
        ('قسم شرطة', ActionType.walk, 'اتقبض عليك', 'بدون'),
      ], crowd: 'ناس في الشارع', sound: 'موسيقى حماس')),
  StoryTemplate('مهمة إنقاذ', 'أكشن', 'مطافي تنقذ عيلة من حريق', () => _seq('رجل المطافي', 'زي شغل', [
        ('مطافي', ActionType.run, 'بلاغ حريق', 'بدون'),
        ('شارع', ActionType.drive, '', 'عربية'),
        ('بيت', ActionType.climb, '', 'سلم'),
        ('بيت', ActionType.carry, 'ما تخاف، أنا معاك', 'بدون'),
        ('شارع', ActionType.walk, 'نجونا', 'بدون'),
        ('مستشفى', ActionType.sit, 'الحمد لله', 'بدون'),
      ], sound: 'موسيقى حماس')),
  StoryTemplate('سباق العربيات', 'أكشن', 'سباق سريع لحد خط النهاية', () => _seq('السواق فارس', 'رياضية', [
        ('طريق سريع', ActionType.drive, 'انطلقنا', 'عربية'),
        ('طريق', ActionType.drive, 'أسرع أسرع', 'عربية'),
        ('كبري', ActionType.drive, '', 'عربية'),
        ('نفق', ActionType.drive, '', 'عربية'),
        ('ميدان', ActionType.celebrate, 'فزت', 'بدون'),
      ], crowd: 'جمهور استاد', sound: 'صوت عربية')),
  StoryTemplate('البطل الخارق', 'أكشن', 'بطل ينقذ المدينة', () => _seq('البطل الخارق', 'زي بطل خارق', [
        ('مدينة', ActionType.fly, 'المدينة محتاجاني', 'بدون'),
        ('شارع', ActionType.fight, '', 'بدون'),
        ('كبري', ActionType.carry, 'أمسكت بيك', 'بدون'),
        ('ميدان', ActionType.stand, 'المدينة في أمان', 'بدون'),
        ('سطح', ActionType.sit, 'يوم طويل', 'بدون'),
      ], time: 'ليل', crowd: 'ناس في الشارع')),
  StoryTemplate('كنز القراصنة', 'أكشن', 'سفينة وجزيرة وكنز', () => _seq('القبطان', 'زي قرصان', [
        ('ميناء', ActionType.enter, 'ارفعو الشراع', 'سفينة'),
        ('بحر', ActionType.drive, '', 'سفينة'),
        ('جزيرة', ActionType.search, 'الخريطة بتقول هنا', 'خريطة'),
        ('كهف', ActionType.search, 'لقيتو', 'كنز'),
        ('شاطئ', ActionType.celebrate, 'الكنز بقى لينا', 'كنز'),
      ], sound: 'صوت بحر')),
  StoryTemplate('هروب من السجن', 'أكشن', 'خطة هروب ذكية', () => _seq('السجين', 'عادية', [
        ('سجن', ActionType.think, 'لازم أطلع', 'بدون'),
        ('سجن', ActionType.hide, '', 'بدون'),
        ('بدروم', ActionType.climb, '', 'سلم'),
        ('شارع', ActionType.run, '', 'بدون'),
        ('غابة', ActionType.hide, 'نجوت', 'شجرة'),
      ], time: 'نص الليل')),

  // وثائقي
  StoryTemplate('وثائقي: حياة الأسد', 'وثائقي', 'ملك الغابة من الصباح للصيد', () => _seq('الأسد', 'عادية', [
        ('غابة', ActionType.wake, '', 'شجرة'),
        ('وادي', ActionType.walk, '', 'بدون'),
        ('نهر', ActionType.drink, '', 'بدون'),
        ('غابة', ActionType.hide, '', 'بدون'),
        ('وادي', ActionType.run, '', 'بدون'),
        ('غابة', ActionType.sleep, '', 'شجرة'),
      ], crowd: 'حيوانات', time: 'صباح', sound: 'عصافير')),
  StoryTemplate('وثائقي: أعماق البحر', 'وثائقي', 'سمك وشعاب وغواص', () => _seq('الغواص', 'زي غوص', [
        ('قارب', ActionType.getIn, '', 'قارب'),
        ('بحر', ActionType.swim, '', 'بدون'),
        ('تحت المية', ActionType.swim, 'شوفو السمك', 'سمكة'),
        ('تحت المية', ActionType.point, 'سلحفاة كبيرة', 'بدون'),
        ('شاطئ', ActionType.sit, 'رحلة ما بتتنسي', 'بدون'),
      ], crowd: 'سمك كتير', sound: 'صوت بحر')),
  StoryTemplate('وثائقي: الفضاء', 'وثائقي', 'من الأرض للقمر', () => _seq('رائد الفضاء', 'بدلة فضاء', [
        ('مطار', ActionType.enter, 'العد التنازلي بدأ', 'صاروخ'),
        ('فضاء', ActionType.fly, 'طلعنا من الأرض', 'صاروخ'),
        ('محطة فضاء', ActionType.fly, 'بدون جاذبية', 'بدون'),
        ('قمر', ActionType.walk, 'أول خطوة على القمر', 'علم'),
        ('كوكب', ActionType.point, 'الأرض من بعيد', 'بدون'),
      ], time: 'ليل')),
  StoryTemplate('وثائقي: النيل', 'وثائقي', 'رحلة النهر من المنبع للمصب', () => _seq('المركبي', 'عادية', [
        ('شلال', ActionType.stand, 'هنا البداية', 'بدون'),
        ('نهر', ActionType.drive, '', 'قارب'),
        ('مزرعة', ActionType.point, 'النيل بيروي الزرع', 'بدون'),
        ('قرية', ActionType.greet, '', 'بدون'),
        ('مدينة', ActionType.drive, '', 'قارب'),
        ('بحر', ActionType.stand, 'وهنا النهاية', 'بدون'),
      ], sound: 'صوت بحر')),
  StoryTemplate('وثائقي: الصحراء', 'وثائقي', 'جمل وواحة ونجوم', () => _seq('البدوي', 'جلابية', [
        ('صحراء', ActionType.walk, '', 'جمل'),
        ('واحة', ActionType.drink, 'موية أخيراً', 'نخلة'),
        ('خيمة بدو', ActionType.cook, '', 'نار'),
        ('صحراء', ActionType.sit, 'نجوم الصحراء', 'بدون'),
        ('صحراء', ActionType.sleep, '', 'خيمة'),
      ], weather: 'حر شديد', time: 'نهار')),
  StoryTemplate('وثائقي: القطب والتلج', 'وثائقي', 'بطريق ودب ورجل تلج', () => _seq('المستكشف', 'معطف شتاء', [
        ('تلج', ActionType.walk, 'برد شديد', 'بدون'),
        ('تلج', ActionType.point, 'بطاريق', 'بدون'),
        ('بحيرة', ActionType.stand, 'المية متجمدة', 'بدون'),
        ('تلج', ActionType.celebrate, 'عملنا رجل تلج', 'رجل تلج'),
        ('خيمة', ActionType.drink, 'شاي سخن', 'شاي'),
      ], weather: 'تلج')),

  // كوميديا ودراما
  StoryTemplate('يوم منحوس', 'كوميديا', 'كل حاجة بتقع غلط', () => _seq('الشاب يوسف', 'كاجوال جينز وتيشيرت', [
        ('غرفة نوم', ActionType.fall, 'آي', 'سرير'),
        ('حمام', ActionType.shower, 'الموية قطعت', 'بدون'),
        ('شارع', ActionType.run, 'الباص مشى', 'بدون'),
        ('مكتب', ActionType.sit, 'المدير زعلان', 'كمبيوتر'),
        ('مطعم', ActionType.eat, 'الأكل وقع', 'غدا'),
        ('بيت', ActionType.laugh, 'يوم يضحك', 'بدون'),
      ], sound: 'ضحك')),
  StoryTemplate('الجار المزعج', 'كوميديا', 'جار صوتو عالي وجيران تعبانين', () => _seq('الجار سعيد', 'عادية', [
        ('حوش', ActionType.sing, 'لالالا', 'جيتار'),
        ('شارع', ActionType.dance, '', 'طبلة'),
        ('بيت', ActionType.phone, 'ألووو', 'تلفون'),
        ('حوش', ActionType.cook, 'ريحة الأكل وصلت الحارة', 'غدا'),
        ('حوش', ActionType.laugh, 'أنا بحبكم يا جيران', 'شاي'),
      ], others: ['الجارة أم أحمد'], sound: 'ضحك')),
  StoryTemplate('قصة حب', 'رومانسي', 'لقاء صدفة في الكافيه', () => _seq('الشاب يوسف', 'كاجوال جينز وتيشيرت', [
        ('كافيه', ActionType.sit, '', 'قهوة'),
        ('كافيه', ActionType.surprise, 'هي دي', 'ورد'),
        ('حديقة', ActionType.walk, 'نتكلم شوية؟', 'ورد'),
        ('شاطئ', ActionType.sit, 'الغروب حلو معاك', 'بدون'),
        ('عرس', ActionType.dance, 'أخيراً مع بعض', 'بدون'),
      ], others: ['الشابة مريم'], time: 'غروب')),
  StoryTemplate('الغربة والرجوع', 'دراما', 'مسافر يرجع بعد سنين', () => _seq('المسافر أحمد', 'بدلة رسمية', [
        ('مطار', ActionType.enter, 'راجع بلدي', 'شنطة'),
        ('طيارة', ActionType.sit, '', 'طيارة'),
        ('مطار', ActionType.search, 'وين أهلي', 'شنطة'),
        ('بيت', ActionType.hug, 'أمييي', 'بدون'),
        ('حوش', ActionType.eat, 'أكل البيت', 'غدا'),
        ('صالة', ActionType.laugh, 'رجعت خلاص', 'شاي'),
      ], others: ['الحاجة فاطمة'], sound: 'موسيقى حزينة')),
  StoryTemplate('البيت المسكون', 'رعب', 'أصوات غريبة في الليل', () => _seq('الشاب يوسف', 'بيجامة نوم', [
        ('غرفة نوم', ActionType.wake, 'الصوت ده شنو', 'سرير'),
        ('صالة', ActionType.search, 'في زول هنا؟', 'فانوس'),
        ('بدروم', ActionType.walk, '', 'شمعة'),
        ('بدروم', ActionType.surprise, 'آآآه', 'بدون'),
        ('شارع', ActionType.run, 'اجرييي', 'بدون'),
        ('بيت', ActionType.laugh, 'كانت القطة بس', 'قطة'),
      ], time: 'نص الليل', weather: 'رعد وبرق')),
  StoryTemplate('روبوت في الحارة', 'خيال علمي', 'روبوت يتعلم يعيش مع الناس', () => _seq('الروبوت', 'عادية', [
        ('ورشة', ActionType.wake, 'تم التشغيل', 'كمبيوتر'),
        ('شارع', ActionType.walk, 'مرحباً بالبشر', 'بدون'),
        ('سوق', ActionType.shop, 'أريد زيت محركات', 'فلوس'),
        ('ملعب', ActionType.kick, 'هدف محسوب', 'كورة'),
        ('بيت', ActionType.dance, 'تعلمت الفرح', 'بدون'),
      ], crowd: 'ناس في الشارع')),

  // أطفال ورياضة ومهن
  StoryTemplate('الأرنب والسلحفاة', 'أطفال', 'سباق الحكاية المشهورة', () => _seq('الأرنب', 'عادية', [
        ('غابة', ActionType.run, 'أنا الأسرع', 'بدون'),
        ('حديقة', ActionType.sleep, 'أنوم شوية', 'شجرة'),
        ('طريق', ActionType.surprise, 'السلحفاة فاتتني', 'بدون'),
        ('غابة', ActionType.run, 'استنوني', 'بدون'),
        ('حديقة', ActionType.sit, 'اتعلمت الدرس', 'بدون'),
      ], others: ['السلحفاة'], crowd: 'حيوانات')),
  StoryTemplate('يوم في حديقة الحيوان', 'أطفال', 'أسد وفيل وزرافة وقرد', () => _seq('الطفل عمر', 'كاجوال جينز وتيشيرت', [
        ('حديقة حيوان', ActionType.enter, 'وصلنا', 'بدون'),
        ('حديقة حيوان', ActionType.point, 'ده الأسد', 'أسد'),
        ('حديقة حيوان', ActionType.laugh, 'القرد بيقلدني', 'قرد'),
        ('حديقة حيوان', ActionType.eat, '', 'آيس كريم'),
        ('حديقة حيوان', ActionType.wave, 'مع السلامة يا فيل', 'فيل'),
      ], others: ['الأم سارة'], crowd: 'حيوانات')),
  StoryTemplate('مباراة الكورة', 'رياضة', 'من التدريب لهدف الفوز', () => _seq('اللاعب نجم', 'زي كورة', [
        ('ملعب', ActionType.run, 'تدريب الصباح', 'كورة'),
        ('استاد', ActionType.enter, '', 'كورة'),
        ('استاد', ActionType.kick, '', 'كورة'),
        ('استاد', ActionType.fall, 'فاول', 'بدون'),
        ('استاد', ActionType.kick, 'قوووول', 'كورة'),
        ('استاد', ActionType.celebrate, 'كسبنا الكاس', 'بدون'),
      ], crowd: 'جمهور استاد', sound: 'تصفيق')),
  StoryTemplate('يوم الدكتور', 'مهن', 'عيادة ومرضى وشفاء', () => _seq('الدكتورة ندى', 'زي دكتور', [
        ('مستشفى', ActionType.enter, 'صباح الخير', 'بدون'),
        ('عيادة', ActionType.talk, 'بتشتكي من شنو؟', 'بدون'),
        ('عيادة', ActionType.write, 'دي الروشتة', 'قلم'),
        ('صيدلية', ActionType.point, 'الدوا من هنا', 'بدون'),
        ('مستشفى', ActionType.laugh, 'بقيت كويس', 'بدون'),
      ], crowd: 'ركاب')),
  StoryTemplate('يوم الطباخ', 'طبخ', 'من السوق لطبق الشيف', () => _seq('الشيف حسن', 'زي طباخ', [
        ('سوق', ActionType.shop, 'خضار طازة', 'خضار'),
        ('مطبخ', ActionType.cook, 'النار هادية', 'بدون'),
        ('مطبخ', ActionType.carry, 'الطبق جاهز', 'غدا'),
        ('مطعم', ActionType.sit, 'بالهنا', 'غدا'),
        ('مطعم', ActionType.clap, 'أحلى أكل', 'بدون'),
      ], crowd: 'ناس السوق')),
  StoryTemplate('رحلة حول العالم', 'سفر', 'طيارة ومدن وبحار', () => _seq('المسافر أحمد', 'كاجوال جينز وتيشيرت', [
        ('مطار', ActionType.enter, '', 'شنطة'),
        ('طيارة', ActionType.sit, 'فوق السحاب', 'طيارة'),
        ('مدينة', ActionType.walk, 'مدينة جديدة', 'كاميرا'),
        ('شاطئ', ActionType.swim, '', 'بدون'),
        ('جبل', ActionType.climb, 'وصلنا القمة', 'بدون'),
        ('بيت', ActionType.hug, 'رجعت بالحكايات', 'هدية'),
      ], sound: 'صوت طيارة')),
  StoryTemplate('يوم في المزرعة مع الحيوانات', 'أطفال', 'ديك وبقرة وخروف وحصان', () => _seq('الطفلة نور', 'فستان', [
        ('مزرعة', ActionType.wake, '', 'بدون'),
        ('مزرعة', ActionType.carry, 'أكل الفراخ', 'بدون'),
        ('حقل', ActionType.walk, '', 'حصان'),
        ('مزرعة', ActionType.drink, 'لبن طازة', 'لبن'),
        ('حديقة', ActionType.laugh, 'الخروف بيجري وراي', 'خروف'),
      ], crowd: 'حيوانات', time: 'صباح', sound: 'ديك بيصيح')),
  StoryTemplate('حكاية الملك والكنز', 'تاريخي', 'قصر وقلعة وكنز مخفي', () => _seq('الأمير', 'زي ملكي', [
        ('قصر', ActionType.sit, 'أين الكنز؟', 'تاج'),
        ('قلعة', ActionType.search, '', 'خريطة'),
        ('كهف', ActionType.walk, '', 'فانوس'),
        ('كهف', ActionType.surprise, 'وجدته', 'كنز'),
        ('قصر', ActionType.celebrate, 'عم الخير المملكة', 'كنز'),
      ], crowd: 'جنود')),
];
