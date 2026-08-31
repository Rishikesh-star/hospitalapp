from django.contrib import admin
from reports.models import(
    Department,
    Doctor,
    VisitType,
    MedicalReport
)

admin.site.register(Department)
admin.site.register(Doctor)
admin.site.register(VisitType)
admin.site.register(MedicalReport)