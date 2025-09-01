"""
Signals for media file processing and management.
"""
import logging
from django.db.models.signals import post_save, post_delete
from django.dispatch import receiver
from django.core.cache import cache
from .models import MediaFile, MediaCollection

logger = logging.getLogger(__name__)


@receiver(post_save, sender=MediaFile)
def media_file_saved(sender, instance, created, **kwargs):
    """
    Signal handler for when a MediaFile is saved.
    
    Args:
        sender: The model class
        instance: The actual instance being saved
        created: Boolean indicating if this is a new instance
    """
    if created:
        logger.info(f"New media file created: {instance.id} ({instance.file_type})")
        
        # Clear user stats cache
        cache_key = f"user_stats_{instance.user_id}"
        cache.delete(cache_key)
        
      
        
    
    else:
        logger.info(f"Media file updated: {instance.id}")


@receiver(post_delete, sender=MediaFile)
def media_file_deleted(sender, instance, **kwargs):
    """
    Signal handler for when a MediaFile is deleted.
    
    Args:
        sender: The model class
        instance: The actual instance being deleted
    """
    logger.info(f"Media file deleted: {instance.id} ({instance.file_type})")
    
    # Clear user stats cache
    cache_key = f"user_stats_{instance.user_id}"
    cache.delete(cache_key)
   


@receiver(post_save, sender=MediaCollection)
def media_collection_saved(sender, instance, created, **kwargs):
    """
    Signal handler for when a MediaCollection is saved.
    
    Args:
        sender: The model class
        instance: The actual instance being saved
        created: Boolean indicating if this is a new instance
    """
    if created:
        logger.info(f"New media collection created: {instance.id} ({instance.name})")
    else:
        logger.info(f"Media collection updated: {instance.id}")


@receiver(post_delete, sender=MediaCollection)
def media_collection_deleted(sender, instance, **kwargs):
    """
    Signal handler for when a MediaCollection is deleted.
    
    Args:
        sender: The model class
        instance: The actual instance being deleted
    """
    logger.info(f"Media collection deleted: {instance.id} ({instance.name})")
