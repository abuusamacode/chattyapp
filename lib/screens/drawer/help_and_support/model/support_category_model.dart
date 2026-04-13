class SupportCategoryModel {
  final String name;
  final DateTime createdAt;
  final List<SupportSubcategoryModel> subcategories;

  SupportCategoryModel({
    required this.name,
    required this.createdAt,
    required this.subcategories,
  });

  factory SupportCategoryModel.fromMap(Map<String, dynamic> map) {
    return SupportCategoryModel(
      name: map['name'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      subcategories: (map['subcategories'] as List<dynamic>)
          .map(
              (e) => SupportSubcategoryModel.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class SupportSubcategoryModel {
  final String id;
  final String name;
  final String? description;

  SupportSubcategoryModel({
    required this.id,
    required this.name,
    this.description,
  });

  factory SupportSubcategoryModel.fromMap(Map<String, dynamic> map) {
    return SupportSubcategoryModel(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
    );
  }
}
