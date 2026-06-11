import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';
import '../providers.dart';

class PhotoUploadWidget extends ConsumerStatefulWidget {
  final String? currentPhotoUrl;
  final double size;
  final Function(String?) onPhotoChanged;
  final bool enabled;
  final String? initials;
  final bool showRemoveButton;

  const PhotoUploadWidget({
    super.key,
    this.currentPhotoUrl,
    this.size = 100,
    required this.onPhotoChanged,
    this.enabled = true,
    this.initials,
    this.showRemoveButton = true,
  });

  @override
  ConsumerState<PhotoUploadWidget> createState() => _PhotoUploadWidgetState();
}

class _PhotoUploadWidgetState extends ConsumerState<PhotoUploadWidget> {
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  Future<void> _pickImage(ImageSource source) async {
    if (!widget.enabled) return;

    setState(() => _isLoading = true);

    try {
      // Request permission
      if (source == ImageSource.camera) {
        final status = await Permission.camera.request();
        if (!status.isGranted) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Camera permission denied')),
            );
          }
          setState(() => _isLoading = false);
          return;
        }
      } else if (source == ImageSource.gallery) {
        final status = await Permission.photos.request();
        if (!status.isGranted) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Photo library permission denied')),
            );
          }
          setState(() => _isLoading = false);
          return;
        }
      }

      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (image != null && mounted) {
        widget.onPhotoChanged(image.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showImageSourceDialog() {
    final isDark = ref.watch(isDarkProvider);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Select Photo Source',
          style: GoogleFonts.inter(
            color: isDark ? AppColors.darkText : AppColors.lightText,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt_rounded, color: AppColors.accent),
              title: Text(
                'Camera',
                style: GoogleFonts.inter(
                  color: isDark ? AppColors.darkText : AppColors.lightText,
                  fontSize: 14,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library_rounded, color: AppColors.blue),
              title: Text(
                'Gallery',
                style: GoogleFonts.inter(
                  color: isDark ? AppColors.darkText : AppColors.lightText,
                  fontSize: 14,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _removePhoto() {
    widget.onPhotoChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(isDarkProvider);
    final hasPhoto = widget.currentPhotoUrl != null && widget.currentPhotoUrl!.isNotEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Photo container
        GestureDetector(
          onTap: widget.enabled ? _showImageSourceDialog : null,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              gradient: hasPhoto ? null : AppColors.accentGradient,
              borderRadius: BorderRadius.circular(widget.size * 0.2),
              border: Border.all(
                color: hasPhoto 
                    ? AppColors.accent.withValues(alpha: 0.3)
                    : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                width: 2,
              ),
              boxShadow: hasPhoto 
                  ? AppColors.glowShadowSm(AppColors.accent)
                  : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(widget.size * 0.2),
              child: _isLoading
                  ? Center(
                      child: SizedBox(
                        width: widget.size * 0.3,
                        height: widget.size * 0.3,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      ),
                    )
                  : hasPhoto
                      ? _buildPhoto()
                      : _buildPlaceholder(isDark),
            ),
          ),
        ),

        // Action buttons
        if (widget.enabled) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (hasPhoto && widget.showRemoveButton) ...[
                _ActionButton(
                  icon: Icons.delete_outline_rounded,
                  label: 'Remove',
                  color: AppColors.red,
                  onTap: _removePhoto,
                ),
                const SizedBox(width: 8),
              ],
              _ActionButton(
                icon: Icons.camera_alt_rounded,
                label: hasPhoto ? 'Change' : 'Add Photo',
                color: AppColors.accent,
                onTap: _showImageSourceDialog,
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildPhoto() {
    if (widget.currentPhotoUrl!.startsWith('http')) {
      return Image.network(
        widget.currentPhotoUrl!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildErrorPlaceholder(),
      );
    } else {
      return Image.file(
        File(widget.currentPhotoUrl!),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildErrorPlaceholder(),
      );
    }
  }

  Widget _buildPlaceholder(bool isDark) {
    return Container(
      color: AppColors.accent.withValues(alpha: 0.1),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add_a_photo_rounded,
              size: widget.size * 0.35,
              color: AppColors.accent.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 4),
            Text(
              'Add Photo',
              style: GoogleFonts.inter(
                color: AppColors.accent.withValues(alpha: 0.8),
                fontSize: widget.size * 0.1,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorPlaceholder() {
    return Container(
      color: AppColors.red.withValues(alpha: 0.1),
      child: Center(
        child: Icon(
          Icons.broken_image_rounded,
          size: widget.size * 0.4,
          color: AppColors.red.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.inter(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
