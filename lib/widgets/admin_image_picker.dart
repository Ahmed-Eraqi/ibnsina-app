import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../core/config/api_config.dart';
import '../core/network/api_exception.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_gradients.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_shadows.dart';
import '../core/theme/app_space.dart';
import '../core/theme/app_text.dart';
import 'app_text_field.dart';
import 'press_bounce.dart';

/// Picks a local image file path from Gallery or Camera (returns null if cancelled).
typedef ImageFilePicker = Future<String?> Function(ImageSource source);

/// Uploads a local image file path into [folder] and returns the server URL.
typedef ImageFileUploader = Future<String> Function(
  String filePath,
  String folder,
);

/// Reusable Admin image picker & uploader (shared by Products now and Banners next).
/// Shows a live preview, Gallery & Camera buttons with compression (1200px / 85%),
/// upload loading overlay, inline error handling, Remove action, and a collapsible
/// manual URL fallback field synced with [controller].
class AdminImagePicker extends StatefulWidget {
  const AdminImagePicker({
    super.key,
    required this.controller,
    required this.onUpload,
    this.folder = 'products',
    this.label = 'Product image',
    this.urlHintText = '/images/products/panadol.jpg',
    this.previewHeight = 180,
    this.enabled = true,
    this.urlFocusNode,
    this.onUrlSubmitted,
    this.onUploadingChanged,
    this.filePicker,
  });

  final TextEditingController controller;
  final ImageFileUploader onUpload;
  final String folder;
  final String label;
  final String urlHintText;
  final double previewHeight;
  final bool enabled;
  final FocusNode? urlFocusNode;
  final ValueChanged<String>? onUrlSubmitted;
  final ValueChanged<bool>? onUploadingChanged;

  /// Optional override for widget tests; defaults to [ImagePicker].
  final ImageFilePicker? filePicker;

  @override
  State<AdminImagePicker> createState() => _AdminImagePickerState();
}

class _AdminImagePickerState extends State<AdminImagePicker> {
  final ImagePicker _defaultPicker = ImagePicker();

  bool _isUploading = false;
  bool _showUrlField = false;
  String? _uploadError;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant AdminImagePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<String?> _pickFile(ImageSource source) async {
    final override = widget.filePicker;
    if (override != null) {
      return override(source);
    }

    // Android 13+ uses the system Photo Picker; compressing keeps uploads fast and < 5 MB.
    final picked = await _defaultPicker.pickImage(
      source: source,
      maxWidth: 1200,
      imageQuality: 85,
    );
    return picked?.path;
  }

  Future<void> _pickAndUpload(ImageSource source) async {
    if (!widget.enabled || _isUploading) return;
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();

    String? filePath;
    try {
      filePath = await _pickFile(source);
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() {
        _uploadError = error.message?.trim().isNotEmpty == true
            ? error.message!.trim()
            : 'Could not access the selected photo source.';
      });
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _uploadError = 'Could not pick an image. Please try again.';
      });
      return;
    }

    if (!mounted || filePath == null || filePath.trim().isEmpty) return;

    setState(() {
      _isUploading = true;
      _uploadError = null;
    });
    widget.onUploadingChanged?.call(true);

    try {
      final uploadedUrl = await widget.onUpload(filePath, widget.folder);
      if (!mounted) return;
      widget.controller.text = uploadedUrl;
      setState(() {
        _uploadError = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      // Preserve any previously valid image URL when an upload fails.
      setState(() {
        _uploadError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _uploadError = 'Could not upload image. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
      widget.onUploadingChanged?.call(false);
    }
  }

  void _removeImage() {
    if (!widget.enabled || _isUploading) return;
    HapticFeedback.selectionClick();
    widget.controller.clear();
    setState(() => _uploadError = null);
  }

  @override
  Widget build(BuildContext context) {
    final rawUrl = widget.controller.text.trim();
    final resolvedUrl = ApiConfig.resolveImageUrl(rawUrl);
    final hasImage = rawUrl.isNotEmpty;
    final canInteract = widget.enabled && !_isUploading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: AppSpace.xs, bottom: AppSpace.s),
          child: Text(widget.label, style: AppText.label),
        ),
        Container(
          padding: const EdgeInsets.all(AppSpace.m),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.mediumBorder,
            border: Border.all(color: AppColors.border, width: 1.5),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Visual preview card
              ClipRRect(
                borderRadius: AppRadius.inner(AppRadius.medium, AppSpace.s),
                child: SizedBox(
                  height: widget.previewHeight,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      DecoratedBox(
                        decoration: const BoxDecoration(
                          gradient: AppGradients.imagePlaceholder,
                        ),
                        child: resolvedUrl != null
                            ? Image.network(
                                resolvedUrl,
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child, progress) {
                                  if (progress == null) return child;
                                  return const Center(
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                    ),
                                  );
                                },
                                errorBuilder: (_, _, _) =>
                                    _PreviewPlaceholder(
                                  icon: Icons.broken_image_outlined,
                                  title: 'Could not load image preview',
                                  subtitle: rawUrl,
                                ),
                              )
                            : const _PreviewPlaceholder(
                                icon: Icons.add_photo_alternate_outlined,
                                title: 'Add a photo from Gallery or Camera',
                                subtitle: 'JPG, PNG, or WebP up to 5 MB',
                              ),
                      ),
                      if (_isUploading)
                        Container(
                          color: AppColors.scrim,
                          alignment: Alignment.center,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.l,
                              vertical: AppSpace.m,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: AppRadius.mediumBorder,
                              boxShadow: AppShadows.card,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(
                                  width: AppSpace.l + AppSpace.xs,
                                  height: AppSpace.l + AppSpace.xs,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: AppSpace.m),
                                Text(
                                  'Uploading image...',
                                  style: AppText.bodyStrong.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.m),

              // Gallery & Camera pick actions
              Row(
                children: [
                  Expanded(
                    child: _SourceButton(
                      label: 'Gallery',
                      icon: Icons.photo_library_outlined,
                      onPressed: canInteract
                          ? () => _pickAndUpload(ImageSource.gallery)
                          : null,
                    ),
                  ),
                  const SizedBox(width: AppSpace.s),
                  Expanded(
                    child: _SourceButton(
                      label: 'Camera',
                      icon: Icons.photo_camera_outlined,
                      onPressed: canInteract
                          ? () => _pickAndUpload(ImageSource.camera)
                          : null,
                    ),
                  ),
                ],
              ),

              if (_uploadError != null) ...[
                const SizedBox(height: AppSpace.m),
                Container(
                  padding: const EdgeInsets.all(AppSpace.m),
                  decoration: const BoxDecoration(
                    color: AppColors.lowBg,
                    borderRadius: AppRadius.mediumBorder,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.danger,
                        size: AppSpace.l + AppSpace.xs,
                      ),
                      const SizedBox(width: AppSpace.s),
                      Expanded(
                        child: Text(
                          _uploadError!,
                          style: AppText.caption.copyWith(
                            color: AppColors.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: AppSpace.xs),

              // Secondary URL toggle + Remove action
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: widget.enabled
                            ? () => setState(
                                  () => _showUrlField = !_showUrlField,
                                )
                            : null,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(
                            AppSpace.touchTarget,
                            AppSpace.touchTarget,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.s,
                          ),
                          foregroundColor: AppColors.textSecondary,
                        ),
                        icon: Icon(
                          _showUrlField
                              ? Icons.expand_less_rounded
                              : Icons.link_rounded,
                          size: 18,
                        ),
                        label: Text(
                          'Or enter image URL',
                          style: AppText.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                  if (hasImage)
                    TextButton.icon(
                      onPressed: canInteract ? _removeImage : null,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(
                          AppSpace.touchTarget,
                          AppSpace.touchTarget,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.s,
                        ),
                        foregroundColor: AppColors.danger,
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: Text(
                        'Remove',
                        style: AppText.label.copyWith(color: AppColors.danger),
                      ),
                    ),
                ],
              ),

              if (_showUrlField) ...[
                const SizedBox(height: AppSpace.s),
                AppTextField(
                  label: 'Image URL, optional',
                  controller: widget.controller,
                  focusNode: widget.urlFocusNode,
                  hintText: widget.urlHintText,
                  helperText: 'Must start with / or http:// or https://.',
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  autocorrect: false,
                  enableSuggestions: false,
                  enabled: canInteract,
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) return null;
                    if (trimmed.length > 500) {
                      return 'Image URL must be 500 characters or fewer.';
                    }
                    final valid = trimmed.startsWith('/') ||
                        trimmed.startsWith('http://') ||
                        trimmed.startsWith('https://');
                    if (!valid) {
                      return 'Image URL must start with / or http.';
                    }
                    return null;
                  },
                  onFieldSubmitted: widget.onUrlSubmitted,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _PreviewPlaceholder extends StatelessWidget {
  const _PreviewPlaceholder({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpace.l),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: AppColors.primary,
            size: AppSpace.xxl + AppSpace.s,
          ),
          const SizedBox(height: AppSpace.s),
          Text(
            title,
            style: AppText.label.copyWith(color: AppColors.primary),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            subtitle,
            style: AppText.caption,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _SourceButton extends StatelessWidget {
  const _SourceButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final foreground = enabled ? AppColors.primary : AppColors.disabledText;

    return PressBounce(
      enabled: enabled,
      child: Container(
        height: AppSpace.touchTarget,
        decoration: BoxDecoration(
          color: enabled ? AppColors.surface : AppColors.disabledBg,
          borderRadius: AppRadius.mediumBorder,
          border: Border.all(
            color: enabled ? AppColors.primary : AppColors.disabledBg,
            width: 1.5,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: AppRadius.mediumBorder,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            borderRadius: AppRadius.mediumBorder,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.m),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: foreground, size: AppSpace.l + AppSpace.xs),
                  const SizedBox(width: AppSpace.s),
                  Flexible(
                    child: Text(
                      label,
                      style: AppText.label.copyWith(color: foreground),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
