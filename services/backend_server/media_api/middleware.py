import os
import mimetypes
from django.http import HttpResponse
from django.conf import settings
from django.utils.http import http_date


class VideoStreamingMiddleware:
    """
    Middleware to handle HTTP range requests for video files.
    This enables iOS video streaming while keeping Django's default media serving.
    """
    
    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        # Check if this is a media file request with range header
        if (request.path.startswith('/media/') and 
            request.META.get('HTTP_RANGE') and
            self.is_video_request(request.path)):
            
            return self.handle_range_request(request)
        
        # For all other requests, proceed normally
        response = self.get_response(request)
        return response

    def is_video_request(self, path):
        """Check if the request is for a video file"""
        video_extensions = ['.mp4', '.webm', '.ogg', '.mov', '.avi', '.mkv']
        return any(path.lower().endswith(ext) for ext in video_extensions)

    def handle_range_request(self, request):
        """Handle HTTP range request for video streaming"""
        try:
            # Extract file path from URL
            file_path = request.path.replace('/media/', '', 1)
            full_path = os.path.join(settings.MEDIA_ROOT, file_path)
            
            # Check if file exists
            if not os.path.exists(full_path):
                return None  # Let Django handle the 404
            
            # Get file info
            file_size = os.path.getsize(full_path)
            file_stat = os.stat(full_path)
            
            # Determine content type
            content_type, _ = mimetypes.guess_type(full_path)
            if content_type is None:
                content_type = 'application/octet-stream'
            
            # Parse range header
            range_header = request.META.get('HTTP_RANGE', '')
            try:
                range_match = range_header.replace('bytes=', '').split('-')
                start = int(range_match[0]) if range_match[0] else 0
                end = int(range_match[1]) if range_match[1] else file_size - 1
                
                # Validate range
                if start >= file_size:
                    return HttpResponse(status=416)  # Range Not Satisfiable
                
                if end >= file_size:
                    end = file_size - 1
                
                # Calculate content length
                content_length = end - start + 1
                
                # Read the requested byte range
                with open(full_path, 'rb') as f:
                    f.seek(start)
                    content = f.read(content_length)
                
                # Create partial content response
                response = HttpResponse(content, content_type=content_type, status=206)
                response['Accept-Ranges'] = 'bytes'
                response['Content-Range'] = f'bytes {start}-{end}/{file_size}'
                response['Content-Length'] = content_length
                response['Last-Modified'] = http_date(file_stat.st_mtime)
                
                # Add CORS headers for cross-origin requests
                response['Access-Control-Allow-Origin'] = '*'
                response['Access-Control-Allow-Methods'] = 'GET, HEAD, OPTIONS'
                response['Access-Control-Allow-Headers'] = 'Range, Accept-Ranges'
                response['Access-Control-Expose-Headers'] = 'Accept-Ranges, Content-Range, Content-Length'
                
                return response
                
            except (ValueError, IndexError):
                # Invalid range header, let Django handle normally
                return None
                
        except Exception:
            # Any error, let Django handle normally
            return None
