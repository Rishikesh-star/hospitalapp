
from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response

from .models import Patient
from .serializers import PatientSerializer


class PatientViewSet(viewsets.ModelViewSet):
    queryset = Patient.objects.all()
    serializer_class = PatientSerializer

    # GET /api/patients/count/
    @action(detail=False, methods=['get'])
    def count(self, request):
        """Returns the total number of registered patients."""
        total_patients = Patient.objects.count()
        return Response({'total_patients': total_patients}, status=status.HTTP_200_OK)