"""
Production-ready Django settings for Backend Server.
"""
import os
import sys
from pathlib import Path
from datetime import timedelta

import environ
import structlog
from decouple import config

# Build paths inside the project
BASE_DIR = Path(__file__).resolve().parent

# Load environment variables
env = environ.Env(
    DEBUG=(bool, False),
    SECRET_KEY=(str, "django-insecure-8g7@#i6&9j1^2k3!x4z$y!u5v9w8r2t6p7q%l3b1c0d5e8h7k"),
    ALLOWED_HOSTS=(list, ["localhost", "127.0.0.1"]),
)

# Read .env file
environ.Env.read_env(os.path.join(BASE_DIR.parent.parent, ".env", "backend.env"))
SECRET_KEY = env("SECRET_KEY")
DEBUG = env("DEBUG")

# Read from environment (.env/backend.env) and fall back to localhost
ALLOWED_HOSTS = env.list("ALLOWED_HOSTS", default=["localhost", "127.0.0.1"])

# Application definition
DJANGO_APPS = [
    'django.contrib.admin',
    'django.contrib.auth',
    'django.contrib.contenttypes',
    'django.contrib.sessions',
    'django.contrib.messages',
    'django.contrib.staticfiles',
]

THIRD_PARTY_APPS = [
    'rest_framework',
    'rest_framework_simplejwt',
    'corsheaders',
  
    'storages',
]

LOCAL_APPS = [
    'media_api',
]

INSTALLED_APPS = DJANGO_APPS + THIRD_PARTY_APPS + LOCAL_APPS

MIDDLEWARE = [
    # Debug middleware (add first to capture everything)
    'media_api.debug_middleware.DebugMiddleware',
    'media_api.debug_middleware.RequestLoggingMiddleware',
    'media_api.debug_middleware.AuthenticationDebugMiddleware',
    'media_api.debug_middleware.PermissionDebugMiddleware',
    'media_api.debug_middleware.DRFDebugMiddleware',
    
    'corsheaders.middleware.CorsMiddleware',
    'django.middleware.security.SecurityMiddleware',
    'whitenoise.middleware.WhiteNoiseMiddleware',
    'django.contrib.sessions.middleware.SessionMiddleware',
    'django.middleware.common.CommonMiddleware',
    'django.middleware.csrf.CsrfViewMiddleware',
    'django.contrib.auth.middleware.AuthenticationMiddleware',
    'django.contrib.messages.middleware.MessageMiddleware',
    'django.middleware.clickjacking.XFrameOptionsMiddleware',
    'media_api.authentication.JWTMiddleware',
    # Video streaming middleware (add at the end to handle range requests for iOS)
    'media_api.middleware.VideoStreamingMiddleware',
]

ROOT_URLCONF = 'urls'

TEMPLATES = [
    {
        'BACKEND': 'django.template.backends.django.DjangoTemplates',
        'DIRS': [BASE_DIR / 'templates'],
        'APP_DIRS': True,
        'OPTIONS': {
            'context_processors': [
                'django.template.context_processors.debug',
                'django.template.context_processors.request',
                'django.contrib.auth.context_processors.auth',
                'django.contrib.messages.context_processors.messages',
            ],
        },
    },
]

WSGI_APPLICATION = 'wsgi.application'

# Database
DATABASES = {
    'default': env.db('DATABASE_URL', default='sqlite:///db.sqlite3'),
}

# Cache configuration
# Use Redis if available, fallback to local memory cache if not
REDIS_URL = env('REDIS_URL', default=None)

if REDIS_URL and not DEBUG:
    # Production: Use Redis
    CACHES = {
        'default': {
            'BACKEND': 'django_redis.cache.RedisCache',
            'LOCATION': REDIS_URL,
            'OPTIONS': {
                'CLIENT_CLASS': 'django_redis.client.DefaultClient',
            },
        }
    }
else:
    #  Use local memory cache
    CACHES = {
        'default': {
            'BACKEND': 'django.core.cache.backends.locmem.LocMemCache',
            'LOCATION': 'unique-snowflake',
        }
    }

# Password validation
AUTH_PASSWORD_VALIDATORS = [
    {
        'NAME': 'django.contrib.auth.password_validation.UserAttributeSimilarityValidator',
    },
    {
        'NAME': 'django.contrib.auth.password_validation.MinimumLengthValidator',
        'OPTIONS': {
            'min_length': int(env('PASSWORD_MIN_LENGTH', default=8)),
        }
    },
    {
        'NAME': 'django.contrib.auth.password_validation.CommonPasswordValidator',
    },
    {
        'NAME': 'django.contrib.auth.password_validation.NumericPasswordValidator',
    },
]

# Internationalization
LANGUAGE_CODE = 'en-us'
TIME_ZONE = 'UTC'
USE_I18N = True
USE_TZ = True

# Static files (CSS, JavaScript, Images)
STATIC_URL = '/static/'
STATIC_ROOT = BASE_DIR / 'staticfiles'
STATICFILES_STORAGE = 'whitenoise.storage.CompressedManifestStaticFilesStorage'

# Media files
MEDIA_URL = '/media/'
MEDIA_ROOT = BASE_DIR / 'media'

# Default primary key field type
DEFAULT_AUTO_FIELD = 'django.db.models.BigAutoField'

# REST Framework settings
REST_FRAMEWORK = {
    'DEFAULT_AUTHENTICATION_CLASSES': (
        'media_api.authentication.ProductionJWTAuthentication',
    ),
    'DEFAULT_PERMISSION_CLASSES': (
        'rest_framework.permissions.IsAuthenticated',
    ),
    'DEFAULT_PAGINATION_CLASS': 'rest_framework.pagination.PageNumberPagination',
    'PAGE_SIZE': 20,
    'DEFAULT_RENDERER_CLASSES': (
        'rest_framework.renderers.JSONRenderer',
    ),
    'EXCEPTION_HANDLER': 'media_api.exceptions.custom_exception_handler',
}

# JWT settings (shared with auth service)
SIMPLE_JWT = {
    'ACCESS_TOKEN_LIFETIME': timedelta(hours=int(env('JWT_ACCESS_TOKEN_LIFETIME', default=5))),
    'REFRESH_TOKEN_LIFETIME': timedelta(days=int(env('JWT_REFRESH_TOKEN_LIFETIME', default=1))),
    'ROTATE_REFRESH_TOKENS': True,
    'BLACKLIST_AFTER_ROTATION': True,
    'UPDATE_LAST_LOGIN': True,
    'ALGORITHM': env('JWT_ALGORITHM', default='HS256'),
    'SIGNING_KEY': env('JWT_SECRET_KEY'),
    'VERIFYING_KEY': None,
    'AUTH_HEADER_TYPES': env('JWT_AUTH_HEADER_TYPES', default='Bearer').split(','),
    'AUTH_HEADER_NAME': 'HTTP_AUTHORIZATION',
    'USER_ID_FIELD': 'id',
    'USER_ID_CLAIM': 'user_id',
    'AUTH_TOKEN_CLASSES': ('rest_framework_simplejwt.tokens.AccessToken',),
    'TOKEN_TYPE_CLAIM': 'token_type',
    'USER_AUTHENTICATION_RULE': 'rest_framework_simplejwt.authentication.default_user_authentication_rule',
}

# JWT Authentication Settings
JWT_CACHE_TIMEOUT = int(env('JWT_CACHE_TIMEOUT', default=300))  # 5 minutes
JWT_MAX_RETRIES = int(env('JWT_MAX_RETRIES', default=3))
AUTH_SERVICE_URL = env('AUTH_SERVICE_URL', default='http://127.0.0.1:8000')

# Rate Limiting Settings
AUTH_RATE_LIMIT_MAX = int(env('AUTH_RATE_LIMIT_MAX', default=10))  # Max attempts per window
AUTH_RATE_LIMIT_WINDOW = int(env('AUTH_RATE_LIMIT_WINDOW', default=300))  # 5 minutes window

# CORS settings
CORS_ALLOWED_ORIGINS = env('CORS_ALLOWED_ORIGINS', default='http://localhost:3000').split(',')
CORS_ALLOW_CREDENTIALS = env('CORS_ALLOW_CREDENTIALS', default=True, cast=bool)
CORS_ALLOWED_METHODS = env('CORS_ALLOWED_METHODS', default='GET,POST,PUT,PATCH,DELETE,OPTIONS').split(',')
CORS_ALLOWED_HEADERS = env('CORS_ALLOWED_HEADERS', default='Authorization,Content-Type,X-Requested-With').split(',')

# Security settings
if not DEBUG:
    SECURE_SSL_REDIRECT = env('SECURE_SSL_REDIRECT', default=True, cast=bool)
    SESSION_COOKIE_SECURE = env('SESSION_COOKIE_SECURE', default=True, cast=bool)
    CSRF_COOKIE_SECURE = env('CSRF_COOKIE_SECURE', default=True, cast=bool)
    SECURE_BROWSER_XSS_FILTER = env('SECURE_BROWSER_XSS_FILTER', default=True, cast=bool)
    SECURE_CONTENT_TYPE_NOSNIFF = env('SECURE_CONTENT_TYPE_NOSNIFF', default=True, cast=bool)
    SECURE_HSTS_SECONDS = int(env('SECURE_HSTS_SECONDS', default=31536000))
    SECURE_HSTS_INCLUDE_SUBDOMAINS = env('SECURE_HSTS_INCLUDE_SUBDOMAINS', default=True, cast=bool)
    SECURE_HSTS_PRELOAD = env('SECURE_HSTS_PRELOAD', default=True, cast=bool)
    X_FRAME_OPTIONS = env('X_FRAME_OPTIONS', default='DENY')

# File upload settings
MAX_FILE_SIZE = int(env('MAX_FILE_SIZE', default=10485760))  # 10MB
MAX_UPLOAD_SIZE = int(env('MAX_UPLOAD_SIZE', default=52428800))  # 50MB total per user
ALLOWED_IMAGE_TYPES = env('ALLOWED_IMAGE_TYPES', default='image/jpeg,image/png,image/gif,image/webp').split(',')
ALLOWED_AUDIO_TYPES = env('ALLOWED_AUDIO_TYPES', default='audio/mpeg,audio/wav,audio/ogg,audio/mp4,audio/aac,audio/x-m4a,audio/flac').split(',')
ALLOWED_VIDEO_TYPES = env('ALLOWED_VIDEO_TYPES', default='video/mp4,video/webm,video/ogg,video/x-msvideo,video/quicktime,video/x-matroska').split(',')

# File storage configuration
DEFAULT_FILE_STORAGE = env('DEFAULT_FILE_STORAGE', default='django.core.files.storage.FileSystemStorage')

# AWS S3 configuration (for production)
if env('DEFAULT_FILE_STORAGE', default='') == 'storages.backends.s3boto3.S3Boto3Storage':
    AWS_ACCESS_KEY_ID = env('AWS_ACCESS_KEY_ID')
    AWS_SECRET_ACCESS_KEY = env('AWS_SECRET_ACCESS_KEY')
    AWS_STORAGE_BUCKET_NAME = env('AWS_STORAGE_BUCKET_NAME')
    AWS_S3_REGION_NAME = env('AWS_S3_REGION_NAME', default='us-east-1')
    AWS_S3_FILE_OVERWRITE = False
    AWS_DEFAULT_ACL = None
    AWS_S3_VERIFY = True
    AWS_S3_CUSTOM_DOMAIN = env('CDN_URL', default=None)

# Logging configuration
LOGGING = {
    'version': 1,
    'disable_existing_loggers': False,
    'formatters': {
        'verbose': {
            'format': '[{asctime}] {levelname} {name} {message}',
            'style': '{',
        },
        'debug': {
            'format': '[{asctime}] 🔍 DEBUG {name}: {message}',
            'style': '{',
        },
        'simple': {
            'format': '🔍 DEBUG: {message}',
            'style': '{',
        },
    },
    'handlers': {
        'console': {
            'class': 'logging.StreamHandler',
            'formatter': 'simple',
            'level': 'DEBUG',
        },
        'file': {
            'class': 'logging.FileHandler',
            'filename': env('LOG_FILE', default=BASE_DIR / 'logs' / 'backend_server.log'),
            'formatter': 'verbose',
            'level': 'DEBUG',
        },
    },
    'loggers': {
        # Filter out Django's file system monitoring
        'django.utils.autoreload': {
            'handlers': ['file'],
            'level': 'WARNING',
            'propagate': False,
        },
        'django.core.management': {
            'handlers': ['file'],
            'level': 'WARNING',
            'propagate': False,
        },
        # Only show relevant Django logs
        'django.request': {
            'handlers': ['console', 'file'],
            'level': 'INFO',
            'propagate': False,
        },
        'django.db.backends': {
            'handlers': ['file'],
            'level': 'INFO',
            'propagate': False,
        },
        # Our custom debug logs
        'media_api': {
            'handlers': ['console', 'file'],
            'level': 'DEBUG',
            'propagate': False,
        },
        'media_api.authentication': {
            'handlers': ['console', 'file'],
            'level': 'DEBUG',
            'propagate': False,
        },
        'media_api.debug_middleware': {
            'handlers': ['console', 'file'],
            'level': 'DEBUG',
            'propagate': False,
        },
        'rest_framework': {
            'handlers': ['console', 'file'],
            'level': 'INFO',
            'propagate': False,
        },
        'rest_framework.authentication': {
            'handlers': ['console', 'file'],
            'level': 'DEBUG',
            'propagate': False,
        },
        'rest_framework.permissions': {
            'handlers': ['console', 'file'],
            'level': 'DEBUG',
            'propagate': False,
        },
    },
    'root': {
        'handlers': ['file'],
        'level': 'WARNING',
    },
}

# Sentry configuration (for error tracking)
if not DEBUG and env('SENTRY_DSN', default=None):
    import sentry_sdk
    from sentry_sdk.integrations.django import DjangoIntegration
    
    sentry_sdk.init(
        dsn=env('SENTRY_DSN'),
        integrations=[DjangoIntegration()],
        traces_sample_rate=0.1,
        send_default_pii=True,
    )

# Custom authentication backend for JWT token validation
AUTHENTICATION_BACKENDS = [
    'django.contrib.auth.backends.ModelBackend',
    'media_api.authentication.JWTAuthenticationBackend',
]
