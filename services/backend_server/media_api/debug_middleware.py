"""
Debug middleware to capture all middleware execution and request processing.
"""
import sys
import logging
from django.utils.deprecation import MiddlewareMixin

logger = logging.getLogger(__name__)

def debug_print(message):
    """Print debug message directly to stderr to ensure visibility."""
    print(f"DEBUG: {message}", file=sys.stderr, flush=True)


class DebugMiddleware(MiddlewareMixin):
    """
    Debug middleware to log all middleware execution.
    """
    
    def process_request(self, request):
        """Log request processing."""
        debug_print(f"DebugMiddleware.process_request - {request.method} {request.path}")
        debug_print(f"DebugMiddleware - request.user: {getattr(request, 'user', 'NOT_SET')}")
        debug_print(f"DebugMiddleware - request.user_id: {getattr(request, 'user_id', 'NOT_SET')}")
        debug_print(f"DebugMiddleware - request.META keys: {list(request.META.keys())}")
        return None
    
    def process_response(self, request, response):
        """Log response processing."""
        debug_print(f"DebugMiddleware.process_response - {request.method} {request.path} -> {response.status_code}")
        return response
    
    def process_exception(self, request, exception):
        """Log exception processing."""
        debug_print(f"DebugMiddleware.process_exception - {request.method} {request.path} -> {type(exception).__name__}: {exception}")
        return None


class RequestLoggingMiddleware(MiddlewareMixin):
    """
    Middleware to log detailed request information.
    """
    
    def process_request(self, request):
        """Log detailed request information."""
        debug_print(f"RequestLoggingMiddleware - Processing {request.method} {request.path}")
        debug_print(f"RequestLoggingMiddleware - Headers: {dict(request.META)}")
        debug_print(f"RequestLoggingMiddleware - User: {getattr(request, 'user', 'NOT_SET')}")
        debug_print(f"RequestLoggingMiddleware - User ID: {getattr(request, 'user_id', 'NOT_SET')}")
        return None
    
    def process_response(self, request, response):
        """Log response information."""
        debug_print(f"RequestLoggingMiddleware - Response {request.method} {request.path} -> {response.status_code}")
        return response


class DRFDebugMiddleware(MiddlewareMixin):
    """
    Debug middleware specifically for DRF processing.
    """
    
    def process_request(self, request):
        """Log DRF request processing."""
        debug_print(f"DRFDebugMiddleware.process_request - {request.method} {request.path}")
        debug_print(f"DRFDebugMiddleware - Content-Type: {request.content_type}")
        debug_print(f"DRFDebugMiddleware - Accept: {request.META.get('HTTP_ACCEPT', 'NOT_SET')}")
        return None
    
    def process_response(self, request, response):
        """Log DRF response processing."""
        debug_print(f"DRFDebugMiddleware.process_response - {request.method} {request.path} -> {response.status_code}")
        return response


class AuthenticationDebugMiddleware(MiddlewareMixin):
    """
    Debug middleware for authentication processing.
    """
    
    def process_request(self, request):
        """Log authentication processing."""
        debug_print(f"AuthenticationDebugMiddleware.process_request - {request.method} {request.path}")
        debug_print(f"AuthenticationDebugMiddleware - Authorization header: {request.META.get('HTTP_AUTHORIZATION', 'NOT_SET')}")
        debug_print(f"AuthenticationDebugMiddleware - User before auth: {getattr(request, 'user', 'NOT_SET')}")
        return None
    
    def process_response(self, request, response):
        """Log authentication response."""
        debug_print(f"AuthenticationDebugMiddleware.process_response - {request.method} {request.path} -> {response.status_code}")
        debug_print(f"AuthenticationDebugMiddleware - User after auth: {getattr(request, 'user', 'NOT_SET')}")
        return response


class PermissionDebugMiddleware(MiddlewareMixin):
    """
    Debug middleware for permission processing.
    """
    
    def process_request(self, request):
        """Log permission processing."""
        debug_print(f"PermissionDebugMiddleware.process_request - {request.method} {request.path}")
        debug_print(f"PermissionDebugMiddleware - User: {getattr(request, 'user', 'NOT_SET')}")
        debug_print(f"PermissionDebugMiddleware - User authenticated: {getattr(request.user, 'is_authenticated', False) if hasattr(request, 'user') and request.user else False}")
        return None
    
    def process_response(self, request, response):
        """Log permission response."""
        debug_print(f"PermissionDebugMiddleware.process_response - {request.method} {request.path} -> {response.status_code}")
        return response
