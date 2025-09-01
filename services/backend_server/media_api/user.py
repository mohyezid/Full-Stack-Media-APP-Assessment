"""
Custom user class for backend service that can handle UUID user IDs.
"""
import uuid


class CustomUser:
    """
    Custom user class for backend service that can handle UUID user IDs.
    This avoids conflicts with Django's User model which expects integer IDs.
    """
    
    def __init__(self, user_id, username=None, email=None):
        self.user_id = user_id
        self.username = username or f'user_{user_id}'
        self.email = email or ''
        self.is_active = True
        self.is_authenticated = True
        self.is_anonymous = False
        self._id = 1
    
    def __str__(self):
        return self.username
    
    def __repr__(self):
        return f'<CustomUser: {self.username}>'
    
    @property
    def id(self):
        """Return a dummy integer ID to satisfy Django's expectations."""
        return self._id
    
    @id.setter
    def id(self, value):
        """Allow setting the ID (needed by some Django operations)."""
        self._id = value
