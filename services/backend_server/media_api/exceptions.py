"""
Custom exception handler for consistent API error responses.
"""
import logging
from rest_framework.views import exception_handler
from rest_framework.response import Response
from rest_framework import status
from django.core.exceptions import ValidationError
from django.http import Http404
from django.utils.translation import gettext_lazy as _
from django.conf import settings

logger = logging.getLogger(__name__)


def custom_exception_handler(exc, context):
    """
    Custom exception handler for consistent API error responses.
    
    Args:
        exc: The exception that was raised
        context: The context in which the exception was raised
        
    Returns:
        Response: Standardized error response
    """
    
    
    # Call REST framework's default exception handler first
    response = exception_handler(exc, context)
    
    if response is not None:
        # Customize the error response format
        error_data = {
            'success': False,
            'error': _get_error_code(exc),
            'message': _get_error_message(exc),
            'details': response.data if isinstance(response.data, dict) else None
        }
        
        # Log the error
        logger.error(f"API Error: {error_data['error']} - {error_data['message']}")
        
        response.data = error_data
        return response
    
    # Handle Django-specific exceptions
    if isinstance(exc, ValidationError):
        error_data = {
            'success': False,
            'error': 'VALIDATION_ERROR',
            'message': 'Validation error occurred',
            'details': exc.message_dict if hasattr(exc, 'message_dict') else str(exc)
        }
        logger.error(f"Validation Error: {error_data['details']}")
        return Response(error_data, status=status.HTTP_400_BAD_REQUEST)
    
    if isinstance(exc, Http404):
        error_data = {
            'success': False,
            'error': 'NOT_FOUND',
            'message': 'Resource not found',
            'details': None
        }
        logger.error(f"Not Found Error: {context['request'].path}")
        return Response(error_data, status=status.HTTP_404_NOT_FOUND)
    
    # Handle generic exceptions
    error_data = {
        'success': False,
        'error': 'INTERNAL_SERVER_ERROR',
        'message': 'An unexpected error occurred',
        'details': str(exc) if settings.DEBUG else None
    }
    logger.error(f"Unexpected Error: {exc}")
    return Response(error_data, status=status.HTTP_500_INTERNAL_SERVER_ERROR)


def _get_error_message(exc):
    """Extract error message from exception."""
    if hasattr(exc, 'detail'):
        if isinstance(exc.detail, list):
            return exc.detail[0] if exc.detail else 'An error occurred'
        elif isinstance(exc.detail, dict):
            # Get first error message from dict
            for field, errors in exc.detail.items():
                if isinstance(errors, list):
                    return f"{field}: {errors[0]}"
                return f"{field}: {errors}"
        return str(exc.detail)
    
    if hasattr(exc, 'message'):
        return exc.message
    
    return str(exc)


def _get_error_code(exc):
    """Get error code from exception."""
    if hasattr(exc, 'default_code'):
        return exc.default_code.upper()
    
    if hasattr(exc, 'code'):
        return exc.code.upper()
    
    # Map common exceptions to error codes
    error_mapping = {
        'permission_denied': 'PERMISSION_DENIED',
        'not_authenticated': 'NOT_AUTHENTICATED',
        'not_found': 'NOT_FOUND',
        'method_not_allowed': 'METHOD_NOT_ALLOWED',
        'throttled': 'RATE_LIMITED',
    }
    
    exception_name = exc.__class__.__name__.lower()
    for key, code in error_mapping.items():
        if key in exception_name:
            return code
    
    return 'UNKNOWN_ERROR'
