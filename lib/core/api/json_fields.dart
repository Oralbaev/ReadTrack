typedef Json = Map<String, dynamic>;

T? field<T>(Json json, String name) {
  final value = json[name];
  if (value == null || value is T) return value as T?;
  throw FormatException(name);
}

T requiredField<T>(Json json, String name) =>
    field<T>(json, name) ?? (throw FormatException(name));

int? integer(Json json, String name) {
  final value = field<num>(json, name);
  if (value == null) return null;
  if (!value.isFinite || value != value.truncate()) {
    throw FormatException(name);
  }
  return value.toInt();
}

List<T> array<T>(Json json, String name) {
  final values = field<List<dynamic>>(json, name) ?? [];
  return values.map((value) {
    if (value is T) return value;
    throw FormatException(name);
  }).toList();
}

DateTime? date(Json json, String name) {
  final value = field<String>(json, name);
  return value == null
      ? null
      : DateTime.tryParse(value) ?? (throw FormatException(name));
}
