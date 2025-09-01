"""
Serializers for media file upload and management.
"""
import os
import sys
from rest_framework import serializers
from django.conf import settings
from .models import MediaFile, MediaCollection, MediaCollectionItem

 


class MediaFileSerializer(serializers.ModelSerializer):
    """Serializer for MediaFile model."""
    
    file_url = serializers.ReadOnlyField()
    file_size_mb = serializers.ReadOnlyField()
    
    class Meta:
        model = MediaFile
        fields = [
            'id', 'user_id', 'file', 'file_name', 'file_type', 'mime_type',
            'file_size', 'file_size_mb', 'duration', 'width', 'height',
            'is_public', 'created_at', 'updated_at', 'file_url'
        ]
        read_only_fields = [
            'id', 'user_id', 'file_size', 'mime_type', 'duration', 'width', 'height',
            'created_at', 'updated_at', 'file_url', 'file_size_mb'
        ]


class MediaFileUploadSerializer(serializers.ModelSerializer):
    """Serializer for file upload with validation."""
    
    file = serializers.FileField(
        max_length=255,
        allow_empty_file=False,
        use_url=False
    )
    
    class Meta:
        model = MediaFile
        fields = ['file', 'file_type', 'is_public']
    
    def validate_file(self, value):
        """Validate uploaded file."""
        # Check file size
        max_size = getattr(settings, 'MAX_FILE_SIZE', 10 * 1024 * 1024)  # 10MB default
        if value.size > max_size:
            raise serializers.ValidationError(
                f"File size must not exceed {max_size / (1024 * 1024):.1f}MB"
            )
        
        # Check file type
        file_extension = os.path.splitext(value.name)[1].lower()
        allowed_extensions = {
            'image': ['.jpg', '.jpeg', '.png', '.gif', '.webp'],
            'audio': ['.mp3', '.wav', '.ogg', '.aac', '.m4a', '.flac', '.m4b'],
            'video': ['.mp4', '.webm', '.ogg', '.avi', '.mov', '.mkv'],
            'document': ['.pdf', '.doc', '.docx']
        }
        
      
        file_type = self.initial_data.get('file_type', 'document')
        if file_type not in allowed_extensions:
            raise serializers.ValidationError("Invalid file type")
        
        if file_extension not in allowed_extensions[file_type]:
            raise serializers.ValidationError(
                f"File extension {file_extension} not allowed for {file_type} files"
            )
        
        return value
    
    def validate_file_type(self, value):
        """Validate file type."""
        valid_types = ['image', 'audio', 'video']
        if value not in valid_types:
            raise serializers.ValidationError(f"Invalid file type. Must be one of: {valid_types}")
        return value
    
    def create(self, validated_data):
        """Create MediaFile instance with user info."""
        request = self.context.get('request')
        if request and hasattr(request, 'user_id'):
            validated_data['user_id'] = request.user_id
        else:
           
            validated_data['user_id'] = self.context.get('user_id')
        
        
        file_obj = validated_data['file']
        validated_data['file_name'] = file_obj.name
        validated_data['file_size'] = file_obj.size
        validated_data['mime_type'] = file_obj.content_type
        
        return super().create(validated_data)


class MediaFileListSerializer(serializers.ModelSerializer):
    """Serializer for listing media files."""
    
    file_url = serializers.ReadOnlyField()
    file_size_mb = serializers.ReadOnlyField()
    
    def __init__(self, *args, **kwargs):
       
        super().__init__(*args, **kwargs)
    
    def to_representation(self, instance):
        
        return super().to_representation(instance)
    
    class Meta:
        model = MediaFile
        fields = [
            'id', 'file_type', 'file_name', 'file_size', 'file_size_mb',
            'mime_type', 'is_public', 'created_at', 'file_url'
        ]


class MediaCollectionSerializer(serializers.ModelSerializer):
    """Serializer for MediaCollection model."""
    
    items_count = serializers.SerializerMethodField()
    
    class Meta:
        model = MediaCollection
        fields = [
            'id', 'user_id', 'name', 'description', 'is_public',
            'created_at', 'updated_at', 'items_count'
        ]
        read_only_fields = ['id', 'user_id', 'created_at', 'updated_at', 'items_count']
    
    def get_items_count(self, obj):
        """Get the number of items in the collection."""
        try:
            return obj.items.count()
        except Exception as e:
            # Fallback to avoid UUID-related errors
            return 0
    
    def create(self, validated_data):
        """Create MediaCollection instance with user info."""
        request = self.context.get('request')
        if request and hasattr(request, 'user_id'):
            validated_data['user_id'] = request.user_id
        else:
            validated_data['user_id'] = self.context.get('user_id')
        
        return super().create(validated_data)


class MediaCollectionItemSerializer(serializers.ModelSerializer):
    """Serializer for MediaCollectionItem model."""
    
    media_file = MediaFileSerializer(read_only=True)
    media_file_id = serializers.UUIDField(write_only=True)
    
    class Meta:
        model = MediaCollectionItem
        fields = ['id', 'collection', 'media_file', 'media_file_id', 'order', 'created_at']
        read_only_fields = ['id', 'created_at']
    
    def validate_media_file_id(self, value):
        """Validate that media file exists and belongs to user."""
        request = self.context.get('request')
        user_id = getattr(request, 'user_id', None) if request else None
        
        try:
            media_file = MediaFile.objects.get(id=value)
            if user_id and str(media_file.user_id) != str(user_id):
                raise serializers.ValidationError("Media file does not belong to user")
        except MediaFile.DoesNotExist:
            raise serializers.ValidationError("Media file not found")
        
        return value
    
    def create(self, validated_data):
        """Create MediaCollectionItem with media file."""
        media_file_id = validated_data.pop('media_file_id')
        media_file = MediaFile.objects.get(id=media_file_id)
        validated_data['media_file'] = media_file
        return super().create(validated_data)


class MediaFileUpdateSerializer(serializers.ModelSerializer):
    """Serializer for updating media file metadata."""
    
    class Meta:
        model = MediaFile
        fields = ['title', 'description', 'tags', 'is_public']
    
    def validate(self, attrs):
        """Validate that user owns the media file."""
        request = self.context.get('request')
        user_id = getattr(request, 'user_id', None) if request else None
        
        if user_id and self.instance:
            if str(self.instance.user_id) != str(user_id):
                raise serializers.ValidationError("You can only update your own media files")
        
        return attrs
