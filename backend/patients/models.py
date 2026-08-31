import random
import string
from django.db import models


class Patient(models.Model):
    # Choice Enums / Tuples
    TITLE_CHOICES = [
        ('mr', 'Mr.'),
        ('mrs', 'Mrs.'),
        ('ms', 'Ms.'),
        ('dr', 'Dr.'),
        ('other', 'Other'),
    ]

    GENDER_CHOICES = [
        ('male', 'Male'),
        ('female', 'Female'),
        ('other', 'Other'),
    ]

    BLOOD_GROUP_CHOICES = [
        ('A+', 'A+'), ('A-', 'A-'),
        ('B+', 'B+'), ('B-', 'B-'),
        ('AB+', 'AB+'), ('AB-', 'AB-'),
        ('O+', 'O+'), ('O-', 'O-'),
    ]

    # Fields
    patient_code = models.CharField(max_length=20, unique=True, blank=True)
    title = models.CharField(max_length=10, choices=TITLE_CHOICES)
    first_name = models.CharField(max_length=50)
    middle_name = models.CharField(max_length=50, blank=True, null=True)
    last_name = models.CharField(max_length=50)
    date_of_birth = models.DateField()
    gender = models.CharField(max_length=10, choices=GENDER_CHOICES)

    # Contact Info
    phone_number = models.CharField(max_length=15)
    address = models.TextField(max_length=255)
    blood_group = models.CharField(max_length=5, choices=BLOOD_GROUP_CHOICES)

    # Emergency Contact
    emergency_contact_name = models.CharField(max_length=100)
    emergency_contact_phone = models.CharField(max_length=15)

    # Timestamps
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ['-created_at']

    def _generate_unique_patient_code(self):
        """Generates a unique patient code like PAT-84921"""
        while True:
            random_digits = ''.join(random.choices(string.digits, k=5))
            code = f"PAT-{random_digits}"

            if not Patient.objects.filter(patient_code=code).exists():
                return code

    def save(self, *args, **kwargs):
        # 1. Clean the code string if it exists
        if isinstance(self.patient_code, str):
            self.patient_code = self.patient_code.strip()

        # 2. Check if patient_code is empty, None, or empty string
        if not self.patient_code:
            self.patient_code = self._generate_unique_patient_code()

        super().save(*args, **kwargs)

    def __str__(self):
        full_name = f"{self.first_name} {f'{self.middle_name} ' if self.middle_name else ''}{self.last_name}"
        return f"{self.patient_code} - {full_name.strip()}"