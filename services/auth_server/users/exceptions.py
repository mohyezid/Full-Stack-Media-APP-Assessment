"""
Custom exception handler for consistent error responses.
"""
import logging
from rest_framework.views import exception_handler
from rest_framework.response import Response
from rest_framework import status
from django.core.exceptions import ValidationError
from django.http import Http404
from django.utils.translation import gettext_lazy as _

logger = logging.getLogger(__name__)


def custom_exception_handler(exc, context):
    """
    Custom exception handler for DRF.
    
    Returns consistent error responses across the API.
    """
    # Call REST framework's default exception handler first
    response = exception_handler(exc, context)
    
    if response is not None:
        # Customize the error response
        error_data = {
            'error': True,
            'message': _get_error_message(exc),
            'code': _get_error_code(exc),
        }
        
        # Add details for validation errors
        if hasattr(exc, 'detail') and isinstance(exc.detail, dict):
            error_data['details'] = exc.detail
        
        response.data = error_data
        
        # Log the error
        logger.error(f"API Error: {exc} - {context}")
        
        return response
    
    # Handle Django-specific exceptions
    if isinstance(exc, ValidationError):
        return Response({
            'error': True,
            'message': 'Validation error',
            'code': 'VALIDATION_ERROR',
            'details': exc.message_dict if hasattr(exc, 'message_dict') else str(exc)
        }, status=status.HTTP_400_BAD_REQUEST)
    
    if isinstance(exc, Http404):
        return Response({
            'error': True,
            'message': 'Resource not found',
            'code': 'NOT_FOUND'
        }, status=status.HTTP_404_NOT_FOUND)
    
    # Handle unexpected exceptions
    logger.error(f"Unexpected error: {exc} - {context}")
    
    return Response({
        'error': True,
        'message': 'An unexpected error occurred',
        'code': 'INTERNAL_ERROR'
    }, status=status.HTTP_500_INTERNAL_SERVER_ERROR)


def _get_error_message(exc):
    """Extract error message from exception."""
    if hasattr(exc, 'detail'):
        if isinstance(exc.detail, str):
            return exc.detail
        elif isinstance(exc.detail, list):
            return exc.detail[0] if exc.detail else 'Error occurred'
        elif isinstance(exc.detail, dict):
            return 'Validation error'
    
    return str(exc) if exc else 'Error occurred'


def _get_error_code(exc):
    """Extract error code from exception."""
    if hasattr(exc, 'default_code'):
        return exc.default_code
    
    # Map common exceptions to error codes
    error_mapping = {
        'authentication_failed': 'AUTHENTICATION_FAILED',
        'not_authenticated': 'NOT_AUTHENTICATED',
        'permission_denied': 'PERMISSION_DENIED',
        'not_found': 'NOT_FOUND',
        'method_not_allowed': 'METHOD_NOT_ALLOWED',
        'throttled': 'RATE_LIMITED',
    }
    
    if hasattr(exc, 'default_code'):
        return error_mapping.get(exc.default_code, exc.default_code.upper())
    
    return 'UNKNOWN_ERROR'
