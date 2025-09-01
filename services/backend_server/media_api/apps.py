from django.apps import AppConfig


class MediaApiConfig(AppConfig):
    default_auto_field = 'django.db.models.BigAutoField'
    name = 'media_api'
    verbose_name = 'Media API'

    def ready(self):
        """Import signals when app is ready."""
        import media_api.signals
