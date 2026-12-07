import '../../../core/api/json_fields.dart';

class Author {
  const Author(this.id, [this.name]);
  final String id;
  final String? name;

  factory Author.fromJson(Json json) =>
      Author(requiredField<String>(json, 'id'), field<String>(json, 'name'));

  factory Author.fromWork(Json json) {
    final reference = requiredField<Json>(json, 'author');
    return Author(requiredField<String>(reference, 'key').split('/').last);
  }

  Json toJson() => {'id': id, 'name': name};
}
