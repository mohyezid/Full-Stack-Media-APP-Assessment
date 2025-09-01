"""
Admin interface for media models.
"""
from django.contrib import admin
from django.utils.html import format_html
from django.urls import reverse
from django.utils.safestring import mark_safe
from .models import MediaFile, MediaCollection, MediaCollectionItem


@admin.register(MediaFile)
class MediaFileAdmin(admin.ModelAdmin):
    """Admin interface for MediaFile model."""
    
    list_display = [
        'id', 'file_name', 'file_type', 'file_size_mb', 
        'user_id', 'is_public', 'created_at'
    ]
    list_filter = [
        'file_type', 'is_public', 'created_at'
    ]
    search_fields = ['file_name', 'user_id']
    readonly_fields = [
        'id', 'user_id', 'file_size', 'mime_type',
        'created_at', 'updated_at', 'file_url_display'
    ]
    fieldsets = (
        ('Basic Information', {
            'fields': ('id', 'user_id', 'file_name', 'file_type')
        }),
        ('File Details', {
            'fields': ('file', 'file_size', 'mime_type', 'file_url_display')
        }),
        ('Media Properties', {
            'fields': ('duration', 'width', 'height')
        }),
        ('Access Control', {
            'fields': ('is_public',)
        }),
        ('Timestamps', {
            'fields': ('created_at', 'updated_at'),
            'classes': ('collapse',)
        }),
    )
    
    def file_size_mb(self, obj):
        """Display file size in MB."""
        if obj.file_size:
            return f"{obj.file_size / (1024 * 1024):.2f} MB"
        return "N/A"
    file_size_mb.short_description = "File Size (MB)"
    
    def file_url_display(self, obj):
        """Display file URL as clickable link."""
        file_url = obj.get_file_url()
        if file_url:
            return format_html(
                '<a href="{}" target="_blank">View File</a>',
                file_url
            )
        return "No file"
    file_url_display.short_description = "File URL"
    
    def get_queryset(self, request):
        """Optimize queryset with select_related."""
        return super().get_queryset(request).select_related()


@admin.register(MediaCollection)
class MediaCollectionAdmin(admin.ModelAdmin):
    """Admin interface for MediaCollection model."""
    
    list_display = [
        'id', 'name', 'user_id', 'items_count', 'is_public', 'created_at'
    ]
    list_filter = ['is_public', 'created_at']
    search_fields = ['name', 'description', 'user_id']
    readonly_fields = ['id', 'user_id', 'created_at', 'updated_at', 'items_count']
    fieldsets = (
        ('Basic Information', {
            'fields': ('id', 'user_id', 'name', 'description')
        }),
        ('Access Control', {
            'fields': ('is_public',)
        }),
        ('Timestamps', {
            'fields': ('created_at', 'updated_at'),
            'classes': ('collapse',)
        }),
    )
    
    def items_count(self, obj):
        """Display number of items in collection."""
        return obj.items.count()
    items_count.short_description = "Items Count"
    
    def get_queryset(self, request):
        """Optimize queryset with prefetch_related."""
        return super().get_queryset(request).prefetch_related('items')


@admin.register(MediaCollectionItem)
class MediaCollectionItemAdmin(admin.ModelAdmin):
    """Admin interface for MediaCollectionItem model."""
    
    list_display = [
        'id', 'collection_name', 'media_file_name', 'order', 'created_at'
    ]
    list_filter = ['created_at']
    search_fields = ['collection__name', 'media_file__file_name']
    readonly_fields = ['id', 'created_at']
    fieldsets = (
        ('Basic Information', {
            'fields': ('id', 'collection', 'media_file', 'order')
        }),
        ('Timestamps', {
            'fields': ('created_at',),
            'classes': ('collapse',)
        }),
    )
    
    def collection_name(self, obj):
        """Display collection name."""
        return obj.collection.name
    collection_name.short_description = "Collection"
    
    def media_file_name(self, obj):
        """Display media file name."""
        return obj.media_file.file_name
    media_file_name.short_description = "Media File"
    
    def get_queryset(self, request):
        """Optimize queryset with select_related."""
        return super().get_queryset(request).select_related('collection', 'media_file')
