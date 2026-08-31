class Department {
  final int? id; // Primary key from Django
  final String name;
  final String description;

  Department({
    this.id,
    required this.name,
    this.description = '',
  });

  /// Factory constructor to create a Department instance from Django JSON response
  factory Department.fromJson(Map<String, dynamic> json) {
    return Department(
      id: json['id'] as int?,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
    );
  }

  /// Converts Department instance into a JSON Map to send to Django API (POST / PUT)
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
    };
  }
}