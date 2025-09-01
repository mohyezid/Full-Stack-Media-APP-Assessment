"""
Health check endpoints for Backend Server.
"""
from django.urls import path
from django.http import JsonResponse
from django.db import connection
from django.core.cache import cache
from django.conf import settings

def health_check(request):
    """Basic health check endpoint."""
    return JsonResponse({
        'status': 'healthy',
        'service': 'backend_server',
        'timestamp': '2024-01-01T00:00:00Z'
    })

def health_check_db(request):
    """Database health check endpoint."""
    try:
        with connection.cursor() as cursor:
            cursor.execute("SELECT 1")
            cursor.fetchone()
        
        return JsonResponse({
            'status': 'healthy',
            'service': 'backend_server',
            'database': 'connected',
            'timestamp': '2024-01-01T00:00:00Z'
        })
    except Exception as e:
        return JsonResponse({
            'status': 'unhealthy',
            'service': 'backend_server',
            'database': 'disconnected',
            'error': str(e),
            'timestamp': '2024-01-01T00:00:00Z'
        }, status=500)

def health_check_cache(request):
    """Cache health check endpoint."""
    try:
        # Test cache connection
        cache.set('health_check', 'ok', 10)
        cache_value = cache.get('health_check')
        
        if cache_value == 'ok':
            return JsonResponse({
                'status': 'healthy',
                'service': 'backend_server',
                'cache': 'connected',
                'timestamp': '2024-01-01T00:00:00Z'
            })
        else:
            raise Exception("Cache read/write test failed")
            
    except Exception as e:
        return JsonResponse({
            'status': 'unhealthy',
            'service': 'backend_server',
            'cache': 'disconnected',
            'error': str(e),
            'timestamp': '2024-01-01T00:00:00Z'
        }, status=500)

urlpatterns = [
    path('', health_check, name='health_check'),
    path('db/', health_check_db, name='health_db'),
    path('cache/', health_check_cache, name='health_cache'),
]
