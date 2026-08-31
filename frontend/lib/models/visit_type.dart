class VisitType {
  final int? id; // Primary key from Django
  final String name;

  VisitType({
    this.id,
    required this.name,
  });

  /// Factory constructor to create a VisitType instance from Django JSON response
  factory VisitType.fromJson(Map<String, dynamic> json) {
    return VisitType(
      id: json['id'] as int?,
      name: json['name'] ?? '',
    );
  }

  /// Converts VisitType instance into a JSON Map to send to Django API (POST / PUT)
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
    };
  }
}