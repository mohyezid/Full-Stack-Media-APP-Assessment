"""
JWT authentication for backend server
- Token blacklisting for revoked tokens
- Rate limiting for brute force protection
- Token validation caching for performance
- User data synchronization from auth service
"""
import logging
import sys
import time
import hashlib
import uuid
from typing import Optional, Tuple, Dict, Any
from django.contrib.auth.backends import BaseBackend
from django.contrib.auth.models import User
from django.conf import settings
from django.core.cache import cache
from django.http import HttpRequest
from rest_framework_simplejwt.tokens import AccessToken, RefreshToken
from rest_framework_simplejwt.exceptions import InvalidToken, TokenError
from rest_framework import authentication
from rest_framework.exceptions import AuthenticationFailed, PermissionDenied
from rest_framework.response import Response
from rest_framework import status
import requests
from .user import CustomUser

 

logger = logging.getLogger(__name__)


class JWTTokenManager:
    """
    Manages JWT token validation, caching, and blacklisting.
    """
    
    def __init__(self):
        self.cache_timeout = getattr(settings, 'JWT_CACHE_TIMEOUT', 300)  # 5 minutes
        self.auth_service_url = getattr(settings, 'AUTH_SERVICE_URL', 'http://127.0.0.1:8000')
    
    def get_cache_key(self, token: str) -> str:
        """Generate cache key for token validation."""
        token_hash = hashlib.sha256(token.encode()).hexdigest()
        return f"jwt_validation:{token_hash}"
    
    def get_blacklist_key(self, token: str) -> str:
        """Generate cache key for blacklisted tokens."""
        token_hash = hashlib.sha256(token.encode()).hexdigest()
        return f"jwt_blacklist:{token_hash}"
    
    def is_token_blacklisted(self, token: str) -> bool:
        """Check if token is blacklisted."""
        blacklist_key = self.get_blacklist_key(token)
        return cache.get(blacklist_key) is not None
    
    def blacklist_token(self, token: str, expires_in: int = 3600):
        """Blacklist a token."""
        blacklist_key = self.get_blacklist_key(token)
        cache.set(blacklist_key, True, expires_in)
        logger.info(f"Token blacklisted: {blacklist_key}")
    
    def validate_token(self, token: str) -> Optional[Dict[str, Any]]:
        """
        Validate JWT token with caching and blacklist checking.
        
        Args:
            token: JWT token string
            
        Returns:
            Token payload if valid, None otherwise
        """
        # Check if token is blacklisted
        if self.is_token_blacklisted(token):
            logger.warning("Token is blacklisted")
            return None
        
        cache_key = self.get_cache_key(token)
        
        # Check cache first
        cached_result = cache.get(cache_key)
        if cached_result is not None:
            logger.debug(f"Token validation result retrieved from cache: {cache_key}")
            return cached_result
        
        try:
            # Validate token
            access_token = AccessToken(token)
            payload = {
                'user_id': access_token.get('user_id'),
                'username': access_token.get('username'),
                'email': access_token.get('email'),
                'exp': access_token.get('exp'),
                'iat': access_token.get('iat'),
                'token_type': access_token.get('token_type'),
            }
            
            # Cache the result
            cache.set(cache_key, payload, self.cache_timeout)
            logger.debug(f"Token validation result cached: {cache_key}")
            
            return payload
            
        except (InvalidToken, TokenError) as e:
            logger.warning(f"Invalid JWT token: {e}")
            # Cache negative result to prevent repeated validation attempts
            cache.set(cache_key, None, 60)  # Cache for 1 minute
            return None
        except Exception as e:
            logger.error(f"Token validation error: {e}")
            return None
    
    def sync_user_data(self, user_id: str) -> Optional[Dict[str, Any]]:
        """
        Synchronize user data from auth service.
        
        Args:
            user_id: User ID
            
        Returns:
            User data if successful, None otherwise
        """
        cache_key = f"user_data:{user_id}"
        
        # Check cache first
        cached_data = cache.get(cache_key)
        if cached_data:
            return cached_data
        
        try:
            response = requests.get(
                f"{self.auth_service_url}/api/auth/users/{user_id}/",
                timeout=10,
                headers={'Content-Type': 'application/json'}
            )
            
            if response.status_code == 200:
                user_data = response.json()
                # Cache user data for 15 minutes
                cache.set(cache_key, user_data, 900)
                logger.debug(f"User data synced and cached: {user_id}")
                return user_data
            else:
                logger.warning(f"User data sync failed: {response.status_code}")
                return None
                
        except requests.RequestException as e:
            logger.error(f"User data sync request failed: {e}")
            return None


class RateLimiter:
    """
    Rate limiter for authentication attempts.
    """
    
    def __init__(self):
        self.max_attempts = getattr(settings, 'AUTH_RATE_LIMIT_MAX', 10)
        self.window = getattr(settings, 'AUTH_RATE_LIMIT_WINDOW', 300)  # 5 minutes
    
    def is_allowed(self, identifier: str) -> bool:
        """
        Check if authentication attempt is allowed.
        
        Args:
            identifier: IP address or user identifier
            
        Returns:
            True if allowed, False if rate limited
        """
        cache_key = f"auth_rate_limit:{identifier}"
        attempts = cache.get(cache_key, 0)
        
        if attempts >= self.max_attempts:
            logger.warning(f"Rate limit exceeded for {identifier}")
            return False
        
        cache.set(cache_key, attempts + 1, self.window)
        return True
    
    def reset(self, identifier: str):
        """Reset rate limit for identifier."""
        cache_key = f"auth_rate_limit:{identifier}"
        cache.delete(cache_key)


class UUIDUser:
    """
    Custom user class that properly handles UUID user IDs.
    """
    
    def __init__(self, user_id: str, username: str = None, email: str = None, **kwargs):
        self.user_id = user_id
        self.username = username or f"user_{user_id}"
        self.email = email or ""
        self.is_active = True
        self.is_authenticated = True
        self.is_anonymous = False
        self._id = 1  # Dummy integer for Django compatibility
        
        # Additional user data
        for key, value in kwargs.items():
            setattr(self, key, value)
    
    def __str__(self):
        return self.username
    
    def __repr__(self):
        return f'<UUIDUser: {self.username}>'
    
    @property
    def id(self):
        """Return dummy integer ID for Django compatibility."""
        return self._id
    
    @id.setter
    def id(self, value):
        """Allow setting the ID (needed by some Django operations)."""
        self._id = value

    @property
    def pk(self):
        """Return primary key for DRF compatibility."""
        return self._id


class ProductionJWTAuthentication(authentication.BaseAuthentication):
    """
    Production-ready JWT authentication class with proper UUID handling.
    """
    
    def __init__(self):
        self.token_manager = JWTTokenManager()
        self.rate_limiter = RateLimiter()
    
    def authenticate(self, request: HttpRequest) -> Optional[Tuple[UUIDUser, None]]:
        """
        Authenticate user using JWT token with production features.
        
        Args:
            request: HTTP request
            
        Returns:
            Tuple of (user, None) if authenticated, None otherwise
        """
        # Rate limiting only for authentication endpoints (login/register)
        # Skip rate limiting for other API endpoints
        if self._is_auth_endpoint(request):
            client_ip = self._get_client_ip(request)
            if not self.rate_limiter.is_allowed(client_ip):
                raise AuthenticationFailed("Too many authentication attempts. Please try again later.")
        
        # Extract token
        token = self._extract_token(request)
        if not token:
            return None
        
        try:
            # Validate token
            payload = self.token_manager.validate_token(token)
            if not payload:
                return None
            
            # Check token expiration
            if self._is_token_expired(payload):
                raise AuthenticationFailed("Token expired.")
            
            # Create user object with proper UUID handling
            user = self._create_user_from_payload(payload)
            
            # Sync user data from auth service
            user_data = self.token_manager.sync_user_data(payload['user_id'])
            if user_data:
                self._update_user_from_data(user, user_data)
            
            # Store user info in request
            request.user_id = payload['user_id']
            request.user_email = payload.get('email', '')
            request.token_payload = payload
            
            logger.info(f"User authenticated successfully: {payload['user_id']}")
            return (user, None)
            
        except AuthenticationFailed:
            raise
        except Exception as e:
            logger.error(f"Authentication error: {e}")
            return None
    
    def _extract_token(self, request: HttpRequest) -> Optional[str]:
        """Extract JWT token from request headers."""
        auth_header = request.META.get('HTTP_AUTHORIZATION', '')
        if auth_header.startswith('Bearer '):
            return auth_header.split(' ')[1]
        return None
    
    def _get_client_ip(self, request: HttpRequest) -> str:
        """Get client IP address."""
        x_forwarded_for = request.META.get('HTTP_X_FORWARDED_FOR')
        if x_forwarded_for:
            return x_forwarded_for.split(',')[0].strip()
        return request.META.get('REMOTE_ADDR', 'unknown')
    
    def _is_auth_endpoint(self, request: HttpRequest) -> bool:
        """Check if the request is for an authentication endpoint."""
        # Check if the request path contains auth-related endpoints
        path = request.path.lower()
        auth_keywords = ['/api/auth/login/', '/api/auth/register/', '/api/auth/token/']
        return any(keyword in path for keyword in auth_keywords)
    
    def _is_token_expired(self, payload: Dict[str, Any]) -> bool:
        """Check if token is expired."""
        exp = payload.get('exp')
        if not exp:
            return True
        
        current_time = int(time.time())
        return current_time >= exp
    
    def _create_user_from_payload(self, payload: Dict[str, Any]) -> UUIDUser:
        """Create UUIDUser object from token payload."""
        return UUIDUser(
            user_id=payload['user_id'],
            username=payload.get('username', f"user_{payload['user_id']}"),
            email=payload.get('email', ''),
            token_type=payload.get('token_type'),
            exp=payload.get('exp'),
            iat=payload.get('iat')
        )
    
    def _update_user_from_data(self, user: UUIDUser, user_data: Dict[str, Any]):
        """Update user object with synced data."""
        user.username = user_data.get('username', user.username)
        user.email = user_data.get('email', user.email)
        user.first_name = user_data.get('first_name', '')
        user.last_name = user_data.get('last_name', '')
        user.is_active = user_data.get('is_active', True)


class JWTAuthenticationBackend(BaseBackend):
    """
    Django authentication backend for JWT tokens with proper UUID handling.
    """
    
    def __init__(self):
        self.token_manager = JWTTokenManager()
    
    def authenticate(self, request: HttpRequest, token: str = None) -> Optional[UUIDUser]:
        """
        Authenticate user using JWT token.
        
        Args:
            request: HTTP request
            token: JWT token string
            
        Returns:
            UUIDUser object if authenticated, None otherwise
        """
        if not token:
            return None
        
        try:
            payload = self.token_manager.validate_token(token)
            if not payload:
                return None
            
            # Create user object with proper UUID handling
            user = UUIDUser(
                user_id=payload['user_id'],
                username=payload.get('username', f"user_{payload['user_id']}"),
                email=payload.get('email', ''),
                token_type=payload.get('token_type'),
                exp=payload.get('exp'),
                iat=payload.get('iat')
            )
            
            # Store user info in request
            request.user_id = payload['user_id']
            request.user_email = payload.get('email', '')
            
            logger.info(f"User authenticated via backend: {payload['user_id']}")
            return user
            
        except Exception as e:
            logger.error(f"Backend authentication error: {e}")
            return None
    
    def get_user(self, user_id: int) -> Optional[UUIDUser]:
        """
        Get user by ID (required by Django).
        
        Args:
            user_id: User ID
            
        Returns:
            UUIDUser object or None
        """
        try:
            # This is called by Django's session framework
            # We return a minimal user object since we don't store users in DB
            return UUIDUser(
                user_id=str(user_id),
                username=f"user_{user_id}",
                is_active=True
            )
        except Exception as e:
            logger.error(f"Error getting user {user_id}: {e}")
            return None


class JWTMiddleware:
    """
    Enhanced JWT middleware with production features.
    """
    
    def __init__(self, get_response):
        self.get_response = get_response
        self.auth_backend = JWTAuthenticationBackend()
    
    def __call__(self, request):
        # Extract token from Authorization header
        auth_header = request.META.get('HTTP_AUTHORIZATION', '')
        
        if auth_header.startswith('Bearer '):
            token = auth_header.split(' ')[1]
            
            # Authenticate user using JWT token
            user = self.auth_backend.authenticate(request, token)
            if user:
                request.user = user
        
        response = self.get_response(request)
        return response


#  classes for  compatibility
class CustomJWTAuthentication(ProductionJWTAuthentication):
    """
     authentication class for compatibility.
    """
    pass
