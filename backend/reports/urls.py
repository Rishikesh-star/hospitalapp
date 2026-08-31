from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import (
    DepartmentViewSet,
    DoctorViewSet,
    VisitTypeViewSet,
    MedicalReportViewSet,
)

router = DefaultRouter()
router.register(r'departments', DepartmentViewSet, basename='department')
router.register(r'doctors', DoctorViewSet, basename='doctor')
router.register(r'visit-types', VisitTypeViewSet, basename='visittype')
router.register(r'reports', MedicalReportViewSet, basename='report')

urlpatterns = [
    path('', include(router.urls)),
]