"""
URL patterns for media API endpoints.
"""
from django.urls import path
from . import views
from .auth_views import blacklist_token_view

app_name = 'media_api'

urlpatterns = [
    # File upload and management
    path('upload/', views.MediaFileUploadView.as_view(), name='file_upload'),
    path('files/', views.MediaFileListView.as_view(), name='file_list'),
    path('files/<uuid:pk>/', views.MediaFileDetailView.as_view(), name='file_detail'),
    
    # Collections
    path('collections/', views.MediaCollectionListView.as_view(), name='collection_list'),
    path('collections/<uuid:pk>/', views.MediaCollectionDetailView.as_view(), name='collection_detail'),
    path('collections/<uuid:pk>/items/', views.MediaCollectionItemView.as_view(), name='collection_item_add'),
    
    # Statistics and bulk operations
    path('stats/', views.user_stats, name='user_stats'),
    path('bulk-delete/', views.bulk_delete_files, name='bulk_delete'),
    
    # Authentication
    path('auth/blacklist/', blacklist_token_view, name='blacklist_token'),
]
