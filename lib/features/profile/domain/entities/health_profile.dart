enum Gender {
  female('Perempuan'),
  male('Laki-laki'),
  unspecified('Tidak disebutkan');

  const Gender(this.label);
  final String label;
}

enum HealthCondition {
  none('Tidak ada kondisi khusus'),
  diabetes('Diabetes'),
  hypertension('Hipertensi'),
  highCholesterol('Kolesterol tinggi'),
  obesity('Obesitas'),
  other('Lainnya');

  const HealthCondition(this.label);
  final String label;
}

class HealthProfile {
  const HealthProfile({
    required this.fullName,
    required this.age,
    required this.conditions,
    required this.updatedAt,
    this.gender,
    this.otherConditionNote = '',
    this.medicalHistory = '',
  });

  final String fullName;
  final int age;
  final Gender? gender;
  final Set<HealthCondition> conditions;
  final String otherConditionNote;
  final String medicalHistory;
  final DateTime updatedAt;

  bool get hasDiabetes => conditions.contains(HealthCondition.diabetes);

  /// Conditions that NutriScan has condition-specific analysis for.
  bool get hasSupportedCondition =>
      conditions.contains(HealthCondition.diabetes) ||
      conditions.contains(HealthCondition.hypertension) ||
      conditions.contains(HealthCondition.highCholesterol) ||
      conditions.contains(HealthCondition.obesity);

  String get firstName {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get conditionSummary {
    final ordered = HealthCondition.values.where(conditions.contains);
    return ordered.map((condition) {
      if (condition == HealthCondition.other &&
          otherConditionNote.trim().isNotEmpty) {
        return 'Lainnya (${otherConditionNote.trim()})';
      }
      return condition.label;
    }).join(', ');
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'age': age,
        'gender': gender?.name,
        'conditions': conditions.map((c) => c.name).toList(),
        'otherConditionNote': otherConditionNote,
        'medicalHistory': medicalHistory,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory HealthProfile.fromJson(Map<String, dynamic> json) {
    final genderName = json['gender'] as String?;
    Gender? gender;
    for (final g in Gender.values) {
      if (g.name == genderName) gender = g;
    }

    final conditions = <HealthCondition>{};
    final rawConditions = json['conditions'] as List<dynamic>? ?? const [];
    for (final raw in rawConditions) {
      for (final c in HealthCondition.values) {
        if (c.name == raw) conditions.add(c);
      }
    }

    return HealthProfile(
      fullName: json['fullName'] as String? ?? '',
      age: (json['age'] as num?)?.toInt() ?? 0,
      gender: gender,
      conditions: conditions,
      otherConditionNote: json['otherConditionNote'] as String? ?? '',
      medicalHistory: json['medicalHistory'] as String? ?? '',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
