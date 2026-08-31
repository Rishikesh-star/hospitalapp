from django.contrib import admin
from .models import Patient


@admin.register(Patient)
class PatientAdmin(admin.ModelAdmin):
    # Columns displayed in the main table list view
    list_display = (
        'patient_code',
        'title',
        'first_name',
        'last_name',
        'gender',
        'phone_number',
        'created_at',
        'updated_at',
    )

    # Enable search by these fields in admin
    search_fields = ('patient_code', 'first_name', 'last_name', 'phone_number')

    # Enable filtering on the right sidebar
    list_filter = ('gender', 'blood_group', 'created_at')

    # Force Django Admin to show timestamp fields in the detailed view form
    readonly_fields = ('created_at', 'updated_at')

    # Optional: Group form fields nicely into sections on the detail view page
    fieldsets = (
        ('Patient Info', {
            'fields': ('patient_code', 'title', 'first_name', 'middle_name', 'last_name', 'date_of_birth', 'gender')
        }),
        ('Contact & Health', {
            'fields': ('phone_number', 'address', 'blood_group')
        }),
        ('Emergency Contact', {
            'fields': ('emergency_contact_name', 'emergency_contact_phone')
        }),
        ('Timestamps', {
            'fields': ('created_at', 'updated_at')
        }),
    )