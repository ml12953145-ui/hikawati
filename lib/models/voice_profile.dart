class VoiceProfile {
  final String dialect;
  final String tone;

  const VoiceProfile({
    this.dialect = 'سوداني',
    this.tone = 'رجل',
  });

  Map<String, dynamic> toJson() => {
        'dialect': dialect,
        'tone': tone,
      };

  factory VoiceProfile.fromJson(Map<String, dynamic> json) {
    return VoiceProfile(
      dialect: json['dialect'] as String? ?? 'سوداني',
      tone: json['tone'] as String? ?? 'رجل',
    );
  }
}

class DialectOption {
  final String name;
  final String locale;
  const DialectOption(this.name, this.locale);
  String get code => locale;
}

class ToneOption {
  final String name;
  final double pitch;
  final double rate;
  const ToneOption(this.name, this.pitch, this.rate);
}

class VoiceCatalog {
  static const dialects = <DialectOption>[
    DialectOption('سوداني', 'ar-SD'),
    DialectOption('مصري', 'ar-EG'),
    DialectOption('سعودي', 'ar-SA'),
    DialectOption('شامي', 'ar-LB'),
    DialectOption('عراقي', 'ar-IQ'),
    DialectOption('مغربي', 'ar-MA'),
    DialectOption('فصحى', 'ar'),
  ];

  static const tones = <ToneOption>[
    ToneOption('رجل', 0.9, 0.5),
    ToneOption('امرأة', 1.3, 0.52),
    ToneOption('طفل', 1.8, 0.55),
    ToneOption('شيخ كبير', 0.6, 0.4),
    ToneOption('راوي', 0.8, 0.44),
  ];

  static DialectOption dialectByName(String name) {
    return dialects.firstWhere(
      (d) => d.name == name,
      orElse: () => dialects.first,
    );
  }

  static ToneOption toneByName(String name) {
    return tones.firstWhere(
      (t) => t.name == name,
      orElse: () => tones.first,
    );
  }
}
