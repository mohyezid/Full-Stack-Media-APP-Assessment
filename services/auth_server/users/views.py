"""
Views for user authentication and management.
"""
import logging
from django.contrib.auth import authenticate
from django.utils import timezone
from django.core.mail import send_mail
from django.template.loader import render_to_string
from django.conf import settings
from rest_framework import status, generics
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response
from rest_framework.parsers import MultiPartParser, FormParser, JSONParser
from rest_framework_simplejwt.tokens import RefreshToken
from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView

from .models import User, UserProfile
from .serializers import (
    RegisterSerializer, LoginSerializer, UserSerializer,
    PasswordChangeSerializer, PasswordResetRequestSerializer,
    PasswordResetConfirmSerializer, UserUpdateSerializer
)
from .exceptions import custom_exception_handler

logger = logging.getLogger(__name__)


class RegisterView(generics.CreateAPIView):
    """
    Register a new user.
    
    POST /api/auth/register/
    Supports both JSON and multipart form data for avatar uploads.
    """
    queryset = User.objects.all()
    permission_classes = (AllowAny,)
    serializer_class = RegisterSerializer
    parser_classes = (MultiPartParser, FormParser, JSONParser)

    def create(self, request, *args, **kwargs):
        """Create user and return tokens."""
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        try:
            user = serializer.save()
            
           
            refresh = RefreshToken.for_user(user)
            
            # Send welcome email
            self._send_welcome_email(user)
            
            logger.info(f"User registered successfully: {user.email}")
            
            return Response({
                'success': True,
                'message': 'User registered successfully',
                'data': {
                    'access': str(refresh.access_token),
                    'refresh': str(refresh),
                    'user': UserSerializer(user, context=self.get_serializer_context()).data
                }
            }, status=status.HTTP_201_CREATED)
            
        except Exception as e:
            logger.error(f"User registration failed: {str(e)}")
            return Response({
                'error': 'Registration failed. Please try again.'
            }, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
    
    def _send_welcome_email(self, user):
        """Send welcome email to new user."""
        try:
            subject = 'Welcome to Our Platform!'
            message = render_to_string('users/emails/welcome.html', {
                'user': user,
                'site_name': getattr(settings, 'SITE_NAME', 'Our Platform')
            })
            
            send_mail(
                subject=subject,
                message=message,
                from_email=settings.DEFAULT_FROM_EMAIL,
                recipient_list=[user.email],
                fail_silently=True
            )
        except Exception as e:
            logger.warning(f"Failed to send welcome email to {user.email}: {str(e)}")


class LoginView(generics.GenericAPIView):
    """
    Login user and return tokens.
    
    POST /api/auth/login/
    """
    permission_classes = (AllowAny,)
    serializer_class = LoginSerializer

    def post(self, request):
        """Authenticate user and return tokens."""
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        try:
            user = serializer.validated_data['user']
            
            # Generate tokens
            refresh = RefreshToken.for_user(user)
            
            logger.info(f"User logged in successfully: {user.email}")
            
            return Response({
                'message': 'Login successful',
                'user': UserSerializer(user).data,
                'tokens': {
                    'refresh': str(refresh),
                    'access': str(refresh.access_token),
                }
            })
            
        except Exception as e:
            logger.error(f"Login failed: {str(e)}")
            return Response({
                'error': 'Login failed. Please check your credentials.'
            }, status=status.HTTP_401_UNAUTHORIZED)


class UserProfileView(generics.RetrieveUpdateAPIView):
    """
    Get and update user profile.
    
    GET /api/auth/profile/
    PUT /api/auth/profile/
    """
    permission_classes = (IsAuthenticated,)
    serializer_class = UserUpdateSerializer

    def get_object(self):
        """Return the current user."""
        return self.request.user
    
    def get(self, request, *args, **kwargs):
        """Get user profile."""
        user = self.get_object()
        serializer = UserSerializer(user)
        return Response(serializer.data)


class UserDetailView(generics.RetrieveAPIView):
    """
    Get user details by ID (for service-to-service communication).
    
    GET /api/auth/users/{user_id}/
    """
    permission_classes = (IsAuthenticated,)
    serializer_class = UserSerializer
    lookup_field = 'id'
    lookup_url_kwarg = 'user_id'
    
    def get_queryset(self):
        """Return queryset of users."""
        return User.objects.all()
    
    def get(self, request, *args, **kwargs):
        """Get user details."""
        try:
            user = self.get_object()
            serializer = self.get_serializer(user)
            return Response(serializer.data)
        except User.DoesNotExist:
            return Response({
                'error': 'User not found'
            }, status=status.HTTP_404_NOT_FOUND)
    
    def update(self, request, *args, **kwargs):
        """Update user profile."""
        user = self.get_object()
        serializer = self.get_serializer(user, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        
        try:
            updated_user = serializer.save()
            logger.info(f"User profile updated: {user.email}")
            
            return Response({
                'message': 'Profile updated successfully',
                'user': UserSerializer(updated_user).data
            })
            
        except Exception as e:
            logger.error(f"Profile update failed: {str(e)}")
            return Response({
                'error': 'Profile update failed. Please try again.'
            }, status=status.HTTP_500_INTERNAL_SERVER_ERROR)


class PasswordChangeView(generics.GenericAPIView):
    """
    Change user password.
    
    POST /api/auth/password/change/
    """
    permission_classes = (IsAuthenticated,)
    serializer_class = PasswordChangeSerializer

    def post(self, request):
        """Change user password."""
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        try:
            user = request.user
            user.set_password(serializer.validated_data['new_password'])
            user.save()
            
            # Invalidate all existing tokens
            RefreshToken.for_user(user)
            
            logger.info(f"Password changed successfully: {user.email}")
            
            return Response({
                'message': 'Password changed successfully'
            })
            
        except Exception as e:
            logger.error(f"Password change failed: {str(e)}")
            return Response({
                'error': 'Password change failed. Please try again.'
            }, status=status.HTTP_500_INTERNAL_SERVER_ERROR)


class PasswordResetRequestView(generics.GenericAPIView):
    """
    Request password reset.
    
    POST /api/auth/password/reset/
    """
    permission_classes = (AllowAny,)
    serializer_class = PasswordResetRequestSerializer

    def post(self, request):
        """Send password reset email."""
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        try:
            email = serializer.validated_data['email']
            user = User.objects.get(email=email, is_active=True)
            
            # Generate reset token
            reset_token = user.generate_password_reset_token()
            
            # Send reset email
            self._send_reset_email(user, reset_token)
            
            logger.info(f"Password reset requested: {email}")
            
            return Response({
                'message': 'Password reset email sent successfully'
            })
            
        except User.DoesNotExist:
            # Don't reveal if email exists or not
            return Response({
                'message': 'If an account with this email exists, a reset link has been sent.'
            })
        except Exception as e:
            logger.error(f"Password reset request failed: {str(e)}")
            return Response({
                'error': 'Password reset request failed. Please try again.'
            }, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
    
    def _send_reset_email(self, user, reset_token):
        """Send password reset email."""
        try:
            subject = 'Password Reset Request'
            reset_url = f"{getattr(settings, 'FRONTEND_URL', 'http://localhost:3000')}/reset-password?token={reset_token}"
            
            message = render_to_string('users/emails/password_reset.html', {
                'user': user,
                'reset_url': reset_url,
                'site_name': getattr(settings, 'SITE_NAME', 'Our Platform')
            })
            
            send_mail(
                subject=subject,
                message=message,
                from_email=settings.DEFAULT_FROM_EMAIL,
                recipient_list=[user.email],
                fail_silently=True
            )
        except Exception as e:
            logger.warning(f"Failed to send reset email to {user.email}: {str(e)}")


class PasswordResetConfirmView(generics.GenericAPIView):
    """
    Confirm password reset.
    
    POST /api/auth/password/reset/confirm/
    """
    permission_classes = (AllowAny,)
    serializer_class = PasswordResetConfirmSerializer

    def post(self, request):
        """Confirm password reset."""
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        try:
            user = serializer.validated_data['user']
            new_password = serializer.validated_data['new_password']
            
            # Update password
            user.set_password(new_password)
            user.password_reset_token = None
            user.password_reset_expires = None
            user.save()
            
            # Invalidate all existing tokens
            RefreshToken.for_user(user)
            
            logger.info(f"Password reset confirmed: {user.email}")
            
            return Response({
                'message': 'Password reset successfully'
            })
            
        except Exception as e:
            logger.error(f"Password reset confirmation failed: {str(e)}")
            return Response({
                'error': 'Password reset failed. Please try again.'
            }, status=status.HTTP_500_INTERNAL_SERVER_ERROR)


@api_view(['POST'])
@permission_classes([IsAuthenticated])
def logout_view(request):
    """
    Logout user and invalidate tokens.
    
    POST /api/auth/logout/
    """
    try:
       
        refresh_token = request.data.get('refresh')
        
        if refresh_token:
            # Blacklist the refresh token
            token = RefreshToken(refresh_token)
            token.blacklist()
        
        logger.info(f"User logged out: {request.user.email}")
        
        return Response({
            'message': 'Logout successful'
        })
        
    except Exception as e:
        logger.error(f"Logout failed: {str(e)}")
        return Response({
            'error': 'Logout failed'
        }, status=status.HTTP_400_BAD_REQUEST)


@api_view(['POST'])
@permission_classes([IsAuthenticated])
def verify_token_view(request):
    """
    Verify if the current token is valid.
    
    POST /api/auth/verify/
    """
    return Response({
        'valid': True,
        'user': UserSerializer(request.user).data
    })


@api_view(['POST'])
@permission_classes([AllowAny])
def refresh_token_view(request):
    """
    Refresh access token using refresh token.
    
    POST /api/auth/refresh/
    """
    try:
        refresh_token = request.data.get('refresh')
        
        if not refresh_token:
            return Response({
                'error': 'Refresh token is required'
            }, status=status.HTTP_400_BAD_REQUEST)
        
        token = RefreshToken(refresh_token)
        
        return Response({
            'access': str(token.access_token),
        })
        
    except Exception as e:
        logger.error(f"Token refresh failed: {str(e)}")
        return Response({
            'error': 'Invalid refresh token'
        }, status=status.HTTP_401_UNAUTHORIZED)
