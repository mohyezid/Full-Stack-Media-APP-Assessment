"""
Models for media file management.
"""
import uuid
import os
from django.db import models
from django.core.validators import FileExtensionValidator
from django.conf import settings


class MediaFile(models.Model):
    """Model for storing media file information."""
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user_id = models.UUIDField(help_text="User ID from auth service", db_index=True, null=False)
    file = models.FileField(upload_to='%Y/%m/%d/')
    file_name = models.CharField(max_length=255)
    file_type = models.CharField(max_length=50, choices=[
        ('image', 'Image'),
        ('audio', 'Audio'),
        ('video', 'Video'),
    ])
    mime_type = models.CharField(max_length=100)
    file_size = models.BigIntegerField(help_text="File size in bytes")
    duration = models.DurationField(null=True, blank=True, help_text="Duration for audio/video files")
    width = models.IntegerField(null=True, blank=True, help_text="Width for image/video files")
    height = models.IntegerField(null=True, blank=True, help_text="Height for image/video files")
    is_public = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'media_files'
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['user_id', 'file_type']),
            models.Index(fields=['created_at']),
            models.Index(fields=['is_public']),
        ]
    
    def __str__(self):
        return f"{self.file_name} ({self.file_type})"
    
    def get_file_url(self):
        """Get the URL for the file."""
        if hasattr(settings, 'USE_S3') and settings.USE_S3:
            return self.file.url
        return self.file.url
    
    def get_file_size_mb(self):
        """Get file size in MB."""
        return round(self.file_size / (1024 * 1024), 2)
    
    def delete(self, *args, **kwargs):
        """Delete the file from storage when the model is deleted."""
        if self.file:
            if os.path.isfile(self.file.path):
                os.remove(self.file.path)
        super().delete(*args, **kwargs)


class MediaCollection(models.Model):
    """Model for organizing media files into collections."""
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user_id = models.UUIDField(help_text="User ID from auth service", db_index=True, null=False)
    name = models.CharField(max_length=255)
    description = models.TextField(blank=True)
    is_public = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'media_collections'
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['user_id']),
            models.Index(fields=['is_public']),
        ]
    
    def __str__(self):
        return self.name
    
    def get_items_count(self):
        """Get the number of items in this collection."""
        try:
            return self.items.count()
        except Exception:
            return 0


class MediaCollectionItem(models.Model):
    """Model for items within a media collection."""
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    collection = models.ForeignKey(MediaCollection, on_delete=models.CASCADE, related_name='items', to_field='id')
    media_file = models.ForeignKey(MediaFile, on_delete=models.CASCADE, related_name='collections', to_field='id')
    order = models.PositiveIntegerField(default=0)
    created_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        db_table = 'media_collection_items'
        ordering = ['order', 'created_at']
        unique_together = ['collection', 'media_file']
        indexes = [
            models.Index(fields=['collection']),
            models.Index(fields=['media_file']),
        ]
    
    def __str__(self):
        return f"{self.media_file.file_name} in {self.collection.name}"
