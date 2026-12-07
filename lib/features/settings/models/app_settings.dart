import 'package:flutter/material.dart';

import '../../../core/api/json_fields.dart';
import '../../library/models/library_entry.dart';

class AppSettings {
  const AppSettings({
    this.theme = ThemeMode.system,
    this.displayName = 'Reader',
    this.defaultFilter,
    this.annualGoal = 12,
    this.photoPath,
  });

  final ThemeMode theme;
  final String displayName;
  final ReadingStatus? defaultFilter;
  final int annualGoal;
  final String? photoPath;

  factory AppSettings.fromJson(Json json) => AppSettings(
    theme:
        ThemeMode.values
            .where((item) => item.name == json['theme'])
            .firstOrNull ??
        ThemeMode.system,
    displayName: field<String>(json, 'displayName') ?? 'Reader',
    defaultFilter: ReadingStatus.values
        .where((item) => item.name == json['filter'])
        .firstOrNull,
    annualGoal: integer(json, 'goal') ?? 12,
    photoPath: field<String>(json, 'photo'),
  );

  Json toJson() => {
    'theme': theme.name,
    'displayName': displayName,
    'filter': defaultFilter?.name,
    'goal': annualGoal,
    'photo': photoPath,
  };

  AppSettings copyWith({
    ThemeMode? theme,
    String? displayName,
    ReadingStatus? defaultFilter,
    bool clearFilter = false,
    int? annualGoal,
    String? photoPath,
    bool clearPhoto = false,
  }) => AppSettings(
    theme: theme ?? this.theme,
    displayName: displayName ?? this.displayName,
    defaultFilter: clearFilter ? null : defaultFilter ?? this.defaultFilter,
    annualGoal: annualGoal ?? this.annualGoal,
    photoPath: clearPhoto ? null : photoPath ?? this.photoPath,
  );
}
