class Specialty {
  final int id;
  final String name;
  final String? slug;

  Specialty({required this.id, required this.name, this.slug});

  factory Specialty.fromJson(Map<String, dynamic> json) => Specialty(
        id: json['id'] as int,
        name: json['name']?.toString() ?? '',
        slug: json['slug'] as String?,
      );
}
