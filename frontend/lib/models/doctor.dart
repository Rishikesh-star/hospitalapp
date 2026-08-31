class Doctor {
  final int? id; // Primary key from Django
  final String doctorCode;
  final String firstName;
  final String lastName;
  final String specialization;
  final int departmentId;
  final String? departmentName; // Useful if nested/serialized from backend
  final String phone;
  final String email;
  final bool isActive;

  Doctor({
    this.id,
    required this.doctorCode,
    required this.firstName,
    required this.lastName,
    required this.specialization,
    required this.departmentId,
    this.departmentName,
    this.phone = '',
    this.email = '',
    this.isActive = true,
  });

  /// Helper getter to mimic Django's __str__()
  String get fullName => 'Dr. $firstName $lastName'.trim();

  /// Helper method to extract integer ID safely from int, Map, or String
  static int _parseId(dynamic val) {
    if (val is int) return val;
    if (val is Map && val.containsKey('id')) return val['id'] as int;
    if (val is String) return int.tryParse(val) ?? 0;
    return 0;
  }

  /// Factory constructor to create a Doctor instance from Django JSON response
  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['id'] as int?,
      doctorCode: json['doctor_code'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      specialization: json['specialization'] ?? '',
      departmentId: _parseId(json['department']),
      departmentName: json['department_name'] ??
          (json['department'] is Map ? json['department']['name'] : null),
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      isActive: json['is_active'] ?? json['is_available'] ?? true,
    );
  }

  /// Converts Doctor instance into a JSON Map to send to Django API (POST / PUT)
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'first_name': firstName,
      'last_name': lastName,
      'specialization': specialization,
      'department': departmentId,
      'phone': phone,
      'email': email,
      'is_active': isActive,
    };

    if (id != null) {
      data['id'] = id;
    }

    // Only include doctor_code when editing an existing doctor (when NOT empty)
    if (doctorCode.isNotEmpty) {
      data['doctor_code'] = doctorCode;
    }

    return data;
  }
}