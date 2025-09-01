"""
Signals for user model events.
"""
import logging
from django.db.models.signals import post_save, post_delete
from django.dispatch import receiver
from django.contrib.auth import get_user_model

from .models import UserProfile

User = get_user_model()
logger = logging.getLogger(__name__)


@receiver(post_save, sender=User)
def create_user_profile(sender, instance, created, **kwargs):
    """Create user profile when user is created."""
    if created:
        try:
            UserProfile.objects.create(user=instance)
            logger.info(f"User profile created for user: {instance.email}")
        except Exception as e:
            logger.error(f"Failed to create user profile for {instance.email}: {str(e)}")


@receiver(post_save, sender=User)
def save_user_profile(sender, instance, **kwargs):
    """Save user profile when user is saved."""
    try:
        if hasattr(instance, 'profile'):
            instance.profile.save()
    except UserProfile.DoesNotExist:
        # Profile doesn't exist, create it
        UserProfile.objects.create(user=instance)
        logger.info(f"User profile created for existing user: {instance.email}")


@receiver(post_delete, sender=User)
def delete_user_profile(sender, instance, **kwargs):
    """Delete user profile when user is deleted."""
    try:
        if hasattr(instance, 'profile'):
            instance.profile.delete()
            logger.info(f"User profile deleted for user: {instance.email}")
    except UserProfile.DoesNotExist:
        pass
