import '../models/story_action.dart';

class CommandParser {
  static const _characters = ['رجل', 'سيدة', 'شاب', 'بنت', 'طفل', 'كبير سن'];

  static const _verbs = <String, ActionType>{
    'يمشي': ActionType.walk,
    'امشي': ActionType.walk,
    'مشي': ActionType.walk,
    'يروح': ActionType.walk,
    'روح': ActionType.walk,
    'يجي': ActionType.enter,
    'تعال': ActionType.enter,
    'يدخل': ActionType.enter,
    'ادخل': ActionType.enter,
    'يطلع': ActionType.exit,
    'اطلع': ActionType.exit,
    'يخرج': ActionType.exit,
    'يقعد': ActionType.sit,
    'اقعد': ActionType.sit,
    'يجلس': ActionType.sit,
    'اجلس': ActionType.sit,
    'يقيف': ActionType.stand,
    'اقيف': ActionType.stand,
    'يقف': ActionType.stand,
    'يشرب': ActionType.drink,
    'اشرب': ActionType.drink,
    'ياكل': ActionType.drink,
    'يأكل': ActionType.drink,
    'يلوح': ActionType.wave,
    'سلم': ActionType.wave,
    'يشاور': ActionType.point,
    'شاور': ActionType.point,
    'يضحك': ActionType.laugh,
    'اضحك': ActionType.laugh,
    'ينوم': ActionType.sleep,
    'نوم': ActionType.sleep,
    'يقول': ActionType.talk,
    'قول': ActionType.talk,
    'يتكلم': ActionType.talk,
    'اتكلم': ActionType.talk,
  };

  static List<StoryAction> parse(String input, List<String> available) {
    final actions = <StoryAction>[];
    var currentCharacter =
        available.isNotEmpty ? available.first : 'رجل';

    final parts = input
        .split(RegExp(r'ثم|وبعدها|بعدها|،|,|\.'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty);

    for (final part in parts) {
      for (final c in _characters) {
        if (part.contains(c) && available.contains(c)) {
          currentCharacter = c;
        }
      }

      String speech = '';
      final quote = RegExp(r'["«](.+?)["»]').firstMatch(part);
      if (quote != null) speech = quote.group(1) ?? '';

      var found = false;
      for (final entry in _verbs.entries) {
        if (part.contains(entry.key)) {
          var text = speech;
          if (entry.value == ActionType.talk && text.isEmpty) {
            final after = part.split(entry.key).last.trim();
            if (after.isNotEmpty) text = after;
          }
          actions.add(StoryAction(
            id: '${DateTime.now().microsecondsSinceEpoch}_${actions.length}',
            character: currentCharacter,
            type: entry.value,
            text: text,
            duration: entry.value == ActionType.talk ? 3 : 2,
          ));
          found = true;
        }
      }

      if (!found && speech.isNotEmpty) {
        actions.add(StoryAction(
          id: '${DateTime.now().microsecondsSinceEpoch}_${actions.length}',
          character: currentCharacter,
          type: ActionType.talk,
          text: speech,
          duration: 3,
        ));
      }
    }
    return actions;
  }
}
