"""
Admin configuration for user management.
"""
from django.contrib import admin
from django.contrib.auth.admin import UserAdmin as BaseUserAdmin
from django.utils.html import format_html
from django.urls import reverse
from django.utils.safestring import mark_safe

from .models import User, UserProfile


class UserProfileInline(admin.StackedInline):
    """Inline admin for UserProfile."""
    model = UserProfile
    can_delete = False
    verbose_name_plural = 'Profile'
    fields = ('bio', 'website', 'location', 'email_notifications', 'push_notifications', 'two_factor_enabled')


@admin.register(User)
class UserAdmin(BaseUserAdmin):
    """Custom User admin."""
    inlines = (UserProfileInline,)
    
    list_display = (
        'email', 'username', 'first_name', 'last_name', 'is_active',
        'email_verified', 'is_staff', 'created_at', 'last_login'
    )
    list_filter = (
        'is_active', 'is_staff', 'is_superuser', 'email_verified',
        'created_at', 'last_login'
    )
    search_fields = ('email', 'username', 'first_name', 'last_name')
    ordering = ('-created_at',)
    
    fieldsets = (
        (None, {'fields': ('email', 'username', 'password')}),
        ('Personal info', {
            'fields': ('first_name', 'last_name', 'phone_number', 'date_of_birth', 'avatar')
        }),
        ('Permissions', {
            'fields': ('is_active', 'is_staff', 'is_superuser', 'groups', 'user_permissions'),
        }),
        ('Security', {
            'fields': ('email_verified', 'failed_login_attempts', 'locked_until'),
            'classes': ('collapse',)
        }),
        ('Important dates', {
            'fields': ('last_login', 'date_joined'),
            'classes': ('collapse',)
        }),
    )
    
    add_fieldsets = (
        (None, {
            'classes': ('wide',),
            'fields': ('email', 'username', 'password1', 'password2'),
        }),
    )
    
    readonly_fields = ('created_at', 'updated_at', 'last_login', 'failed_login_attempts')
    
    def get_queryset(self, request):
        """Optimize queryset with select_related."""
        return super().get_queryset(request).select_related('profile')
    
    def email_verified_status(self, obj):
        """Display email verification status with icon."""
        if obj.email_verified:
            return format_html(
                '<span style="color: green;">✓</span> Verified'
            )
        return format_html(
            '<span style="color: red;">✗</span> Not Verified'
        )
    email_verified_status.short_description = 'Email Status'
    
    def account_status(self, obj):
        """Display account status."""
        if obj.is_locked():
            return format_html(
                '<span style="color: red;">🔒 Locked</span>'
            )
        elif obj.is_active:
            return format_html(
                '<span style="color: green;">✓ Active</span>'
            )
        else:
            return format_html(
                '<span style="color: red;">✗ Inactive</span>'
            )
    account_status.short_description = 'Account Status'


@admin.register(UserProfile)
class UserProfileAdmin(admin.ModelAdmin):
    """Admin for UserProfile."""
    list_display = ('user', 'location', 'email_notifications', 'push_notifications', 'two_factor_enabled')
    list_filter = ('email_notifications', 'push_notifications', 'two_factor_enabled', 'created_at')
    search_fields = ('user__email', 'user__username', 'bio', 'location')
    ordering = ('-created_at',)
    
    fieldsets = (
        ('User', {'fields': ('user',)}),
        ('Profile Information', {
            'fields': ('bio', 'website', 'location')
        }),
        ('Preferences', {
            'fields': ('email_notifications', 'push_notifications', 'two_factor_enabled')
        }),
        ('Timestamps', {
            'fields': ('created_at', 'updated_at'),
            'classes': ('collapse',)
        }),
    )
    
    readonly_fields = ('created_at', 'updated_at')
    
    def get_queryset(self, request):
        """Optimize queryset with select_related."""
        return super().get_queryset(request).select_related('user')
