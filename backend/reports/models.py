import random
import string
from django.db import models
from patients.models import Patient


# ----------------------
# Department
# ----------------------
class Department(models.Model):
    name = models.CharField(max_length=100, unique=True)
    description = models.TextField(blank=True)

    class Meta:
        ordering = ['name']

    def __str__(self):
        return self.name

# ----------------------
# Doctor
# ----------------------
class Doctor(models.Model):
    # Added blank=True so forms/serializers don't require it during creation
    doctor_code = models.CharField(max_length=20, unique=True, blank=True)
    first_name = models.CharField(max_length=50)
    last_name = models.CharField(max_length=50)
    specialization = models.CharField(max_length=100)
    department = models.ForeignKey(
        Department,
        on_delete=models.PROTECT,
        related_name="doctors"
    )
    phone = models.CharField(max_length=20, blank=True)
    email = models.EmailField(blank=True)
    is_active = models.BooleanField(default=True)

    class Meta:
        ordering = ['last_name', 'first_name']

    def _generate_unique_doctor_code(self):
        """Generates a unique doctor code like DOC-48201"""
        while True:
            random_digits = ''.join(random.choices(string.digits, k=5))
            code = f"DOC-{random_digits}"
            if not Doctor.objects.filter(doctor_code=code).exists():
                return code

    def save(self, *args, **kwargs):
        # Clean white space if present
        if isinstance(self.doctor_code, str):
            self.doctor_code = self.doctor_code.strip()

        # Auto-generate doctor_code if not provided
        if not self.doctor_code:
            self.doctor_code = self._generate_unique_doctor_code()

        super().save(*args, **kwargs)

    def __str__(self):
        return f"Dr. {self.first_name} {self.last_name}"
# ----------------------
# Visit Type
# ----------------------
class VisitType(models.Model):
    name = models.CharField(max_length=50, unique=True)

    def __str__(self):
        return self.name


# ----------------------
# Medical Report
# ----------------------
class MedicalReport(models.Model):
    # Added blank=True so Django forms/serializers don't require it during creation
    report_number = models.CharField(max_length=20, unique=True, blank=True)

    patient = models.ForeignKey(
        Patient,
        on_delete=models.CASCADE,
        related_name="medical_reports"
    )
    doctor = models.ForeignKey(
        Doctor,
        on_delete=models.PROTECT,
        related_name="medical_reports"
    )
    visit_type = models.ForeignKey(
        VisitType,
        on_delete=models.PROTECT,
        related_name="medical_reports"
    )
    visit_date = models.DateField(db_index=True)

    # Patient complaint
    chief_complaint = models.TextField()
    symptoms = models.TextField(blank=True)

    # Vital signs
    temperature = models.DecimalField(max_digits=4, decimal_places=1, null=True, blank=True)
    blood_pressure = models.CharField(max_length=20, blank=True)
    pulse_rate = models.IntegerField(null=True, blank=True)
    weight = models.DecimalField(max_digits=5, decimal_places=2, null=True, blank=True)
    height = models.DecimalField(max_digits=5, decimal_places=2, null=True, blank=True)

    # Medical information
    diagnosis = models.TextField()
    investigation = models.TextField(blank=True)
    treatment = models.TextField(blank=True)
    prescription = models.TextField(blank=True)
    doctor_notes = models.TextField(blank=True)

    follow_up_date = models.DateField(null=True, blank=True)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ['-visit_date', '-created_at']

    def _generate_unique_report_number(self):
        """Generates a unique report number like REP-58291"""
        while True:
            random_digits = ''.join(random.choices(string.digits, k=5))
            code = f"REP-{random_digits}"
            if not MedicalReport.objects.filter(report_number=code).exists():
                return code

    def save(self, *args, **kwargs):
        # Auto-generate report_number if not provided or empty
        if isinstance(self.report_number, str):
            self.report_number = self.report_number.strip()

        if not self.report_number:
            self.report_number = self._generate_unique_report_number()

        super().save(*args, **kwargs)

    def __str__(self):
        return f"{self.report_number} - {self.patient}"