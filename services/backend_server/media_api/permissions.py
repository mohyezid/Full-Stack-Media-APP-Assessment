"""
Custom permissions for media API.
"""
import logging
import sys
from rest_framework import permissions

logger = logging.getLogger(__name__)



class IsAuthenticated(permissions.BasePermission):
    """Custom permission to check if user is authenticated."""
    
    def has_permission(self, request, view):
 
        
        # Check if user is authenticated
        is_authenticated = bool(request.user and request.user.is_authenticated)
        
        
        return is_authenticated


class IsOwnerOrReadOnly(permissions.BasePermission):
    """Permission to allow owners to edit their own media files."""
    
    def has_permission(self, request, view):
       
        return True
    
    def has_object_permission(self, request, view, obj):
        
        # Read permissions are allowed for any request
        if request.method in permissions.SAFE_METHODS:
            return True
        
        # Write permissions are only allowed to the owner
        user_id = getattr(request, 'user_id', None)
        if user_id:
            return str(obj.user_id) == str(user_id)
        return False


class IsOwner(permissions.BasePermission):
    """Permission to allow only owners to access their media files."""
    
    def has_permission(self, request, view):
        
        return True
    
    def has_object_permission(self, request, view, obj):
        
        user_id = getattr(request, 'user_id', None)
        if user_id:
            return str(obj.user_id) == str(user_id)
        return False


class IsPublicOrOwner(permissions.BasePermission):
    """Permission to allow public access or owner access."""
    
    def has_permission(self, request, view):
   
        return True
    
    def has_object_permission(self, request, view, obj):
       
        # Public files are accessible to everyone
        if obj.is_public:
            return True
        
        # Private files are only accessible to owners
        user_id = getattr(request, 'user_id', None)
        if user_id:
            return str(obj.user_id) == str(user_id)
        return False
