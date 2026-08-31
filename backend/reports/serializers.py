from rest_framework import serializers
from .models import Department, Doctor, VisitType, MedicalReport

class DepartmentSerializer(serializers.ModelSerializer):
    class Meta:
        model = Department
        fields = '__all__'


class DoctorSerializer(serializers.ModelSerializer):
    department_name = serializers.ReadOnlyField(source='department.name')

    class Meta:
        model = Doctor
        fields = '__all__'
        read_only_fields = ['doctor_code']  # Added: Prevents 400 Bad Request on creation


class VisitTypeSerializer(serializers.ModelSerializer):
    class Meta:
        model = VisitType
        fields = '__all__'


class MedicalReportSerializer(serializers.ModelSerializer):
    patient_name = serializers.ReadOnlyField(source='patient.__str__')
    doctor_name = serializers.ReadOnlyField(source='doctor.__str__')
    visit_type_name = serializers.ReadOnlyField(source='visit_type.name')

    class Meta:
        model = MedicalReport
        fields = '__all__'
        read_only_fields = ['report_number', 'created_at', 'updated_at']