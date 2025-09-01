"""
Authentication-related views for the backend server.
"""
import logging
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework import status
from .authentication import JWTTokenManager

logger = logging.getLogger(__name__)


@api_view(['POST'])
@permission_classes([IsAuthenticated])
def blacklist_token_view(request):
    """
    Blacklist the current token.
    
    POST /api/media/auth/blacklist/
    """
    try:
        auth_header = request.META.get('HTTP_AUTHORIZATION', '')
        if auth_header.startswith('Bearer '):
            token = auth_header.split(' ')[1]
            
            # Blacklist the token
            token_manager = JWTTokenManager()
            token_manager.blacklist_token(token)
            
            logger.info(f"Token blacklisted by user: {getattr(request, 'user_id', 'unknown')}")
            
            return Response({
                'success': True,
                'message': 'Token blacklisted successfully'
            })
        else:
            return Response({
                'success': False,
                'error': 'No token provided'
            }, status=status.HTTP_400_BAD_REQUEST)
            
    except Exception as e:
        logger.error(f"Token blacklisting failed: {str(e)}")
        return Response({
            'success': False,
            'error': 'Token blacklisting failed'
        }, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
