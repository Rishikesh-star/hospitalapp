from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response

from .models import Department, Doctor, VisitType, MedicalReport
from .serializers import (
    DepartmentSerializer,
    DoctorSerializer,
    VisitTypeSerializer,
    MedicalReportSerializer,
)


class DepartmentViewSet(viewsets.ModelViewSet):
    queryset = Department.objects.all()
    serializer_class = DepartmentSerializer

    # GET /api/departments/count/
    @action(detail=False, methods=['get'])
    def count(self, request):
        """Returns the total number of departments."""
        total_departments = Department.objects.count()
        return Response({'total_departments': total_departments}, status=status.HTTP_200_OK)


class DoctorViewSet(viewsets.ModelViewSet):
    queryset = Doctor.objects.all()
    serializer_class = DoctorSerializer

    # GET /api/doctors/count/
    @action(detail=False, methods=['get'])
    def count(self, request):
        """Returns the total number of doctors."""
        total_doctors = Doctor.objects.count()
        return Response({'total_doctors': total_doctors}, status=status.HTTP_200_OK)


class VisitTypeViewSet(viewsets.ModelViewSet):
    queryset = VisitType.objects.all()
    serializer_class = VisitTypeSerializer


class MedicalReportViewSet(viewsets.ModelViewSet):
    queryset = MedicalReport.objects.all()
    serializer_class = MedicalReportSerializer

    # GET /api/reports/count/
    @action(detail=False, methods=['get'])
    def count(self, request):
        """Returns the total number of medical reports."""
        total_reports = MedicalReport.objects.count()
        return Response({'total_reports': total_reports}, status=status.HTTP_200_OK)