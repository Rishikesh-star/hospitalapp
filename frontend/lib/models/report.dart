class MedicalReport {
  final int? id;
  final String reportNumber;
  final int patientId;
  final int doctorId;
  final int visitTypeId;
  final String visitDate;
  final String chiefComplaint;
  final String? symptoms;
  final String diagnosis;
  final String? treatment;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  MedicalReport({
    this.id,
    required this.reportNumber,
    required this.patientId,
    required this.doctorId,
    required this.visitTypeId,
    required this.visitDate,
    required this.chiefComplaint,
    this.symptoms,
    required this.diagnosis,
    this.treatment,
    this.createdAt,
    this.updatedAt,
  });

  // Helper method to safely handle integer IDs or nested map objects from DRF
  static int _parseId(dynamic value) {
    if (value is int) return value;
    if (value is Map && value.containsKey('id')) return value['id'] as int;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  factory MedicalReport.fromJson(Map<String, dynamic> json) {
    return MedicalReport(
      id: json['id'],
      reportNumber: json['report_number'] ?? '',
      patientId: _parseId(json['patient']),
      doctorId: _parseId(json['doctor']),
      visitTypeId: _parseId(json['visit_type']),
      visitDate: json['visit_date'] ?? '',
      chiefComplaint: json['chief_complaint'] ?? '',
      symptoms: json['symptoms'],
      diagnosis: json['diagnosis'] ?? '',
      treatment: json['treatment'],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])?.toLocal()
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])?.toLocal()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (reportNumber.isNotEmpty) 'report_number': reportNumber,
      'patient': patientId,
      'doctor': doctorId,
      'visit_type': visitTypeId,
      'visit_date': visitDate,
      'chief_complaint': chiefComplaint, // <-- Fixed: Added missing chief_complaint
      'symptoms': symptoms,
      'diagnosis': diagnosis,
      'treatment': treatment,
    };
  }
}