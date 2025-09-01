"""
Views for media file upload and management.
"""
import logging
import sys
from rest_framework import status, generics, permissions
from rest_framework.decorators import api_view, permission_classes
from rest_framework.response import Response
from rest_framework.parsers import MultiPartParser, FormParser
from django.shortcuts import get_object_or_404
from django.db.models import Q, Sum, Count
from django.db import models
from django.conf import settings
import uuid

# Custom debug print function that writes directly to stderr
def debug_print(message):
    """Print debug message directly to stderr to ensure visibility."""
    print(f"🔍 DEBUG: {message}", file=sys.stderr, flush=True)

from .pagination import MediaAPIPagination

from .models import MediaFile, MediaCollection, MediaCollectionItem
from .serializers import (
    MediaFileSerializer, MediaFileUploadSerializer, MediaFileListSerializer,
    MediaCollectionSerializer, MediaCollectionItemSerializer, MediaFileUpdateSerializer
)
from .permissions import IsOwnerOrReadOnly
from .exceptions import custom_exception_handler

logger = logging.getLogger(__name__)


class MediaFileUploadView(generics.CreateAPIView):
    """View for uploading media files."""
    
    serializer_class = MediaFileUploadSerializer
    parser_classes = (MultiPartParser, FormParser)
    permission_classes = [permissions.IsAuthenticated]
    
    def create(self, request, *args, **kwargs):
        """Handle file upload with validation."""
        try:
          
            
            serializer = self.get_serializer(data=request.data)
           
            
            if not serializer.is_valid():
                debug_print(f"Serializer errors: {serializer.errors}")
                return Response({
                    'success': False,
                    'message': 'File upload failed',
                    'error': str(serializer.errors)
                }, status=status.HTTP_400_BAD_REQUEST)
            
            # Add user context
            serializer.context['request'] = request
            
            media_file = serializer.save()
           
            
            logger.info(f"File uploaded successfully: {media_file.id} by user {getattr(request, 'user_id', 'unknown')}")
            
            return Response({
                'success': True,
                'message': 'File uploaded successfully',
                'data': MediaFileSerializer(media_file).data
            }, status=status.HTTP_201_CREATED)
            
        except Exception as e:
           
            logger.error(f"File upload failed: {e}")
            return Response({
                'success': False,
                'message': 'File upload failed',
                'error': str(e)
            }, status=status.HTTP_400_BAD_REQUEST)


class MediaFileListView(generics.ListAPIView):
    """View for listing user's media files."""
    
    serializer_class = MediaFileListSerializer
    permission_classes = [permissions.IsAuthenticated]
    pagination_class = MediaAPIPagination
    
    def __init__(self, *args, **kwargs):
        
        super().__init__(*args, **kwargs)
    
    def dispatch(self, request, *args, **kwargs):
        
        return super().dispatch(request, *args, **kwargs)
    
    def get_queryset(self):
        """Filter queryset by user and query parameters."""
        try:
           
            user_id = getattr(self.request, 'user_id', None)
            
            
            if not user_id:
               
                logger.warning("No user_id found in request")
                return MediaFile.objects.none()
            
            # Convert user_id to string for UUID comparison
            user_id_str = str(user_id) if user_id else None
           
            
            queryset = MediaFile.objects.filter(user_id=user_id_str)
        
            # Filter by file type
            file_type = self.request.query_params.get('file_type', None)
            if file_type:
                queryset = queryset.filter(file_type=file_type)
            
            # Search by file name
            search = self.request.query_params.get('search', None)
            if search:
                queryset = queryset.filter(
                    Q(file_name__icontains=search)
                )
            
          
            is_public = self.request.query_params.get('is_public', None)
            if is_public is not None:
                queryset = queryset.filter(is_public=is_public.lower() == 'true')
            
            return queryset.order_by('-created_at')
        except Exception as e:
            logger.error(f"Error in MediaFileListView.get_queryset: {e}")
            return MediaFile.objects.none()


class MediaFileDetailView(generics.RetrieveUpdateDestroyAPIView):
    """View for retrieving, updating, and deleting media files."""
    
    serializer_class = MediaFileSerializer
    permission_classes = [permissions.IsAuthenticated, IsOwnerOrReadOnly]
    lookup_field = 'pk'
    
    def get_queryset(self):
        """Filter queryset by user."""
        user_id = getattr(self.request, 'user_id', None)
        if not user_id:
            return MediaFile.objects.none()
        # Convert user_id to string for UUID comparison
        user_id_str = str(user_id) if user_id else None
        return MediaFile.objects.filter(user_id=user_id_str)
    
    def update(self, request, *args, **kwargs):
        """Handle partial updates."""
        partial = kwargs.pop('partial', False)
        instance = self.get_object()
        serializer = MediaFileUpdateSerializer(instance, data=request.data, partial=partial)
        serializer.is_valid(raise_exception=True)
        self.perform_update(serializer)
        
        return Response({
            'success': True,
            'message': 'File updated successfully',
            'data': MediaFileSerializer(instance).data
        })
    
    def destroy(self, request, *args, **kwargs):
        """Handle file deletion."""
        instance = self.get_object()
        file_id = instance.id
        self.perform_destroy(instance)
        
        logger.info(f"File deleted: {file_id} by user {getattr(request, 'user_id', 'unknown')}")
        
        return Response({
            'success': True,
            'message': 'File deleted successfully'
        }, status=status.HTTP_204_NO_CONTENT)


class MediaCollectionListView(generics.ListCreateAPIView):
    """View for listing and creating media collections."""
    
    serializer_class = MediaCollectionSerializer
    permission_classes = [permissions.IsAuthenticated]
    pagination_class = MediaAPIPagination
    
    def get_queryset(self):
        """Filter queryset by user."""
        user_id = getattr(self.request, 'user_id', None)
        if not user_id:
            return MediaCollection.objects.none()
        # Convert user_id to string for UUID comparison
        user_id_str = str(user_id) if user_id else None
        return MediaCollection.objects.filter(user_id=user_id_str)
    
    def create(self, request, *args, **kwargs):
        """Handle collection creation."""
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        collection = serializer.save()
        
        logger.info(f"Collection created: {collection.id} by user {getattr(request, 'user_id', 'unknown')}")
        
        return Response({
            'success': True,
            'message': 'Collection created successfully',
            'data': serializer.data
        }, status=status.HTTP_201_CREATED)


class MediaCollectionDetailView(generics.RetrieveUpdateDestroyAPIView):
    """View for managing individual collections."""
    
    serializer_class = MediaCollectionSerializer
    permission_classes = [permissions.IsAuthenticated, IsOwnerOrReadOnly]
    lookup_field = 'pk'
    
    def get_queryset(self):
        """Filter queryset by user."""
        user_id = getattr(self.request, 'user_id', None)
        if not user_id:
            return MediaCollection.objects.none()
        # Convert user_id to string for UUID comparison
        user_id_str = str(user_id) if user_id else None
        return MediaCollection.objects.filter(user_id=user_id_str)


class MediaCollectionItemView(generics.CreateAPIView):
    """View for adding items to collections."""
    
    serializer_class = MediaCollectionItemSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def create(self, request, *args, **kwargs):
        """Handle adding item to collection."""
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        item = serializer.save()
        
        logger.info(f"Item added to collection: {item.id} by user {getattr(request, 'user_id', 'unknown')}")
        
        return Response({
            'success': True,
            'message': 'Item added to collection successfully',
            'data': MediaCollectionItemSerializer(item).data
        }, status=status.HTTP_201_CREATED)


@api_view(['GET'])
@permission_classes([permissions.IsAuthenticated])
def user_stats(request):
    """Get user's media statistics."""
    
    try:
        user_id = getattr(request, 'user_id', None)
       
        logger.info(f"user_stats - user_id: {user_id}, type: {type(user_id)}")
        
        if not user_id:
          
            logger.warning("No user_id found in request")
            return Response({
                'success': False,
                'message': 'User not authenticated'
            }, status=status.HTTP_401_UNAUTHORIZED)
        
        # Convert user_id to UUID object for proper comparison
        try:
            user_id_uuid = uuid.UUID(str(user_id)) if user_id else None
            
          
            logger.debug(f"user_stats - user_id_uuid type: {type(user_id_uuid)}")
        except ValueError as e:
           
            logger.error(f"Invalid UUID format: {e}")
            user_id_uuid = None
        
        # Get statistics with error handling
        # Test with UUID object
        if user_id_uuid:
            try:
                 
                total_files = MediaFile.objects.filter(user_id=user_id_uuid).count()
              
                logger.info(f"Total files: {total_files}")
            except Exception as e:
                
                logger.error(f"Error counting files: {e}")
                total_files = 0
        else:
        
            total_files = 0
        
        #  disable other queries
        total_size = 0
        file_types = []
        collections_count = 0
    
        return Response({
            'success': True,
            'data': {
                'total_files': total_files,
                'total_size_bytes': total_size,
                'total_size_mb': round(total_size / (1024 * 1024), 2),
                'file_types': list(file_types),
                'collections_count': collections_count
            }
        })
    except Exception as e:
        logger.error(f"Error in user_stats: {e}")
        return Response({
            'success': False,
            'message': 'Error retrieving statistics',
            'error': str(e)
        }, status=status.HTTP_500_INTERNAL_SERVER_ERROR)


@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def bulk_delete_files(request):
    """Bulk delete multiple files."""
    user_id = getattr(request, 'user_id', None)
    if not user_id:
        return Response({
            'success': False,
            'message': 'User not authenticated'
        }, status=status.HTTP_401_UNAUTHORIZED)
    
    file_ids = request.data.get('file_ids', [])
    if not file_ids:
        return Response({
            'success': False,
            'message': 'No file IDs provided'
        }, status=status.HTTP_400_BAD_REQUEST)
    
    # Convert user_id to string for UUID comparison
    user_id_str = str(user_id) if user_id else None
    
    # Delete files that belong to the user
    deleted_count = MediaFile.objects.filter(
        user_id=user_id_str,
        id__in=file_ids
    ).delete()[0]
    
    logger.info(f"Bulk deleted {deleted_count} files by user {user_id}")
    
    return Response({
        'success': True,
        'message': f'Successfully deleted {deleted_count} files',
        'deleted_count': deleted_count
    })
