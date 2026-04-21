from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import JobApplicationViewSet
from .views import ResumeUploadView

router = DefaultRouter()
router.register(r'jobs', JobApplicationViewSet)

urlpatterns = [
    path('', include(router.urls)),
    path('analyze/', ResumeUploadView.as_view()),
]