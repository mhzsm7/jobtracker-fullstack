from rest_framework import viewsets, status
from rest_framework.views import APIView
from rest_framework.response import Response

from .models import JobApplication
from .serializers import JobApplicationSerializer
from .utils import analyze_resume


# ✅ Job API
class JobApplicationViewSet(viewsets.ModelViewSet):
    queryset = JobApplication.objects.all()
    serializer_class = JobApplicationSerializer


# ✅ Resume Analyzer API (FINAL SAFE VERSION)
class ResumeUploadView(APIView):
    def post(self, request):
        print("FILES:", request.FILES)  # 👈 debug

        file = request.FILES.get('file')

        if not file:
            return Response(
                {"error": "No file uploaded"},
                status=status.HTTP_400_BAD_REQUEST
            )

        job_desc = request.data.get('job_description', "")

        try:
            result = analyze_resume(file, job_desc)

            # ✅ Ensure always valid JSON structure
            return Response({
                "match_score": result.get("match_score", 0),
                "match_skills": result.get("match_skills", []),
                "missing_skills": result.get("missing_skills", []),
                "suggestions": result.get("suggestions", "")
            }, status=status.HTTP_200_OK)

        except Exception as e:
            print("ERROR:", str(e))  # 👈 debug

            return Response(
                {"error": str(e)},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR
            )