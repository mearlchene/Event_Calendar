/// MODEL: one task category (Personal, Work, ...).
class CategoryModel {
  final String id;
  final String owner; // id of the account that owns it
  final String name;
  final int order; // position in the list

  const CategoryModel({
    required this.id,
    required this.owner,
    required this.name,
    required this.order,
  });

  CategoryModel copyWith({String? name, int? order}) => CategoryModel(
        id: id,
        owner: owner,
        name: name ?? this.name,
        order: order ?? this.order,
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'owner': owner, 'name': name, 'order': order};

  factory CategoryModel.fromJson(Map<String, dynamic> j) => CategoryModel(
        id: j['id'] as String,
        owner: j['owner'] as String,
        name: j['name'] as String,
        order: (j['order'] as int?) ?? 0,
      );
}
