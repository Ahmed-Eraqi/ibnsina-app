import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../models/admin_models.dart';
import '../../models/category.dart';
import '../../models/promo_banner.dart';
import '../../services/admin_service.dart';
import '../../services/category_service.dart';
import '../../widgets/admin_image_picker.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/press_bounce.dart';
import '../../widgets/soft_surface.dart';

/// Add / Edit Home banner form calling POST /api/admin/banners or PUT /api/admin/banners/{id}.
/// Reuses AdminImagePicker with `folder: 'banners'` and loads live categories + active
/// products for optional tap-action targeting.
class AdminBannerFormScreen extends StatefulWidget {
  const AdminBannerFormScreen({
    super.key,
    required this.adminService,
    required this.categoryService,
    this.existingBanner,
    this.imagePicker,
  });

  final AdminService adminService;
  final CategoryService categoryService;
  final PromoBanner? existingBanner;

  /// Optional file picker override for widget tests; defaults to real ImagePicker.
  final ImageFilePicker? imagePicker;

  bool get isEditing => existingBanner != null;

  @override
  State<AdminBannerFormScreen> createState() => _AdminBannerFormScreenState();
}

class _AdminBannerFormScreenState extends State<AdminBannerFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _subtitleController;
  late final TextEditingController _sortOrderController;
  late final TextEditingController _imageUrlController;

  final _titleFocus = FocusNode();
  final _subtitleFocus = FocusNode();
  final _sortOrderFocus = FocusNode();
  final _imageFocus = FocusNode();

  late String _actionType;
  int? _selectedCategoryId;
  int? _selectedProductId;
  late bool _isActive;

  List<Category> _categories = const [];
  List<AdminProduct> _products = const [];
  bool _isLoadingTargets = true;
  String? _targetsError;

  bool _isSaving = false;
  bool _isUploadingImage = false;
  String? _errorMessage;

  bool get _isBusy => _isSaving || _isUploadingImage;

  @override
  void initState() {
    super.initState();
    final banner = widget.existingBanner;
    _titleController = TextEditingController(text: banner?.title ?? '');
    _subtitleController = TextEditingController(text: banner?.subtitle ?? '');
    _sortOrderController = TextEditingController(
      text: '${banner?.sortOrder ?? 0}',
    );
    _imageUrlController = TextEditingController(text: banner?.imageUrl ?? '');

    _actionType = banner?.actionType ?? PromoBannerActionTypes.none;
    _isActive = banner?.isActive ?? true;

    if (banner?.actionType == PromoBannerActionTypes.category) {
      _selectedCategoryId = banner?.targetId;
    } else if (banner?.actionType == PromoBannerActionTypes.product) {
      _selectedProductId = banner?.targetId;
    }

    _loadTargetOptions();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _sortOrderController.dispose();
    _imageUrlController.dispose();
    _titleFocus.dispose();
    _subtitleFocus.dispose();
    _sortOrderFocus.dispose();
    _imageFocus.dispose();
    super.dispose();
  }

  Future<void> _loadTargetOptions() async {
    setState(() {
      _isLoadingTargets = true;
      _targetsError = null;
    });

    try {
      final results = await Future.wait<dynamic>([
        widget.categoryService.getAll(),
        _fetchAllActiveProducts(),
      ]);
      if (!mounted) return;

      final categories = results[0] as List<Category>;
      final products = results[1] as List<AdminProduct>;

      // Guard dropdown values so a deleted/hidden target never crashes DropdownButtonFormField.
      final validCategoryId =
          categories.any((c) => c.id == _selectedCategoryId)
              ? _selectedCategoryId
              : (categories.isNotEmpty ? categories.first.id : null);
      final validProductId = products.any((p) => p.id == _selectedProductId)
          ? _selectedProductId
          : (products.isNotEmpty ? products.first.id : null);

      setState(() {
        _categories = categories;
        _products = products;
        _selectedCategoryId = validCategoryId;
        _selectedProductId = validProductId;
        _isLoadingTargets = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingTargets = false;
        _targetsError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingTargets = false;
        _targetsError = 'Could not load categories and products.';
      });
    }
  }

  Future<List<AdminProduct>> _fetchAllActiveProducts() async {
    const pageSize = 50;
    final all = <AdminProduct>[];
    var page = 1;

    while (true) {
      final result = await widget.adminService.getProducts(
        isActive: true,
        page: page,
        pageSize: pageSize,
      );
      all.addAll(result.items);
      if (all.length >= result.total || result.items.isEmpty) {
        break;
      }
      page++;
    }
    return all;
  }

  void _selectActionType(String next) {
    if (_isSaving || _actionType == next) return;
    HapticFeedback.selectionClick();
    setState(() {
      _actionType = next;
      _errorMessage = null;
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (_isBusy || !_formKey.currentState!.validate()) return;

    final imageUrl = _imageUrlController.text.trim();
    if (imageUrl.isEmpty) {
      setState(() => _errorMessage = 'Please upload or enter a banner image.');
      return;
    }
    final validUrl = imageUrl.startsWith('/') ||
        imageUrl.startsWith('http://') ||
        imageUrl.startsWith('https://');
    if (!validUrl || imageUrl.length > 500) {
      setState(
        () => _errorMessage =
            'Banner image URL must start with / or http and be 500 characters or fewer.',
      );
      return;
    }

    int? targetId;
    if (_actionType == PromoBannerActionTypes.category) {
      if (_selectedCategoryId == null) {
        setState(() => _errorMessage = 'Please select a target category.');
        return;
      }
      targetId = _selectedCategoryId;
    } else if (_actionType == PromoBannerActionTypes.product) {
      if (_selectedProductId == null) {
        setState(() => _errorMessage = 'Please select a target product.');
        return;
      }
      targetId = _selectedProductId;
    }

    final sortOrder = int.parse(_sortOrderController.text.trim());

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      if (widget.isEditing) {
        await widget.adminService.updateBanner(
          widget.existingBanner!.id,
          title: _titleController.text,
          subtitle: _subtitleController.text,
          imageUrl: imageUrl,
          actionType: _actionType,
          targetId: targetId,
          sortOrder: sortOrder,
          isActive: _isActive,
        );
      } else {
        await widget.adminService.createBanner(
          title: _titleController.text,
          subtitle: _subtitleController.text,
          imageUrl: imageUrl,
          actionType: _actionType,
          targetId: targetId,
          sortOrder: sortOrder,
          isActive: _isActive,
        );
      }

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = 'Could not save banner. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: true,
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            children: [
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.l,
                      AppSpace.m,
                      AppSpace.l,
                      AppSpace.xl,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              SoftIconButton(
                                icon: Icons.arrow_back_ios_new_rounded,
                                tooltip: 'Back',
                                onPressed: _isBusy
                                    ? null
                                    : () => Navigator.of(context).pop(false),
                              ),
                              const SizedBox(width: AppSpace.m),
                              Expanded(
                                child: Text(
                                  widget.isEditing
                                      ? 'Edit banner'
                                      : 'Add banner',
                                  style: AppText.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpace.l),

                          AdminImagePicker(
                            controller: _imageUrlController,
                            folder: 'banners',
                            label: 'Banner image',
                            urlHintText: '/images/banners/summer-sale.jpg',
                            previewAspectRatio: 2.0,
                            enabled: !_isSaving,
                            urlFocusNode: _imageFocus,
                            filePicker: widget.imagePicker,
                            onUpload: (path, folder) =>
                                widget.adminService.uploadImage(
                              path,
                              folder: folder,
                            ),
                            onUploadingChanged: (uploading) {
                              if (!mounted) return;
                              setState(() => _isUploadingImage = uploading);
                            },
                            onUrlSubmitted: (_) => _save(),
                          ),
                          const SizedBox(height: AppSpace.m),

                          AppTextField(
                            label: 'Title',
                            controller: _titleController,
                            focusNode: _titleFocus,
                            hintText: 'Summer Wellness Sale',
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(100),
                            ],
                            enabled: !_isSaving,
                            validator: (value) {
                              final trimmed = value?.trim() ?? '';
                              if (trimmed.isEmpty) {
                                return 'Enter a banner title.';
                              }
                              return null;
                            },
                            onFieldSubmitted: (_) =>
                                _subtitleFocus.requestFocus(),
                          ),
                          const SizedBox(height: AppSpace.m),

                          AppTextField(
                            label: 'Subtitle, optional',
                            controller: _subtitleController,
                            focusNode: _subtitleFocus,
                            hintText: 'Up to 20% off daily vitamins',
                            maxLines: 2,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(200),
                            ],
                            enabled: !_isSaving,
                            onFieldSubmitted: (_) =>
                                _sortOrderFocus.requestFocus(),
                          ),
                          const SizedBox(height: AppSpace.m),

                          AppTextField(
                            label: 'Sort order (0-1000)',
                            controller: _sortOrderController,
                            focusNode: _sortOrderFocus,
                            hintText: '0',
                            helperText: 'Lower numbers appear first on Home.',
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                            enabled: !_isSaving,
                            validator: (value) {
                              final parsed = int.tryParse(value?.trim() ?? '');
                              if (parsed == null ||
                                  parsed < 0 ||
                                  parsed > 1000) {
                                return 'Enter a whole number between 0 and 1000.';
                              }
                              return null;
                            },
                            onFieldSubmitted: (_) =>
                                FocusScope.of(context).unfocus(),
                          ),
                          const SizedBox(height: AppSpace.m),

                          // Tap action selector (None / Category / Product)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: AppSpace.xs,
                              bottom: AppSpace.s,
                            ),
                            child: Text('Tap action', style: AppText.label),
                          ),
                          _ActionTypePicker(
                            selected: _actionType,
                            enabled: !_isSaving,
                            onSelect: _selectActionType,
                          ),
                          if (_actionType != PromoBannerActionTypes.none) ...[
                            const SizedBox(height: AppSpace.m),
                            _buildTargetSelector(),
                          ],
                          const SizedBox(height: AppSpace.m),

                          // Visible on Home switch card
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.l,
                              vertical: AppSpace.s,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: AppRadius.mediumBorder,
                              border: Border.all(
                                color: AppColors.border,
                                width: 1.5,
                              ),
                              boxShadow: AppShadows.card,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Visible on Home',
                                        style: AppText.bodyStrong,
                                      ),
                                      Text(
                                        _isActive
                                            ? 'Shown to customers in the Home carousel.'
                                            : 'Saved as hidden draft.',
                                        style: AppText.caption,
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: _isActive,
                                  activeThumbColor: AppColors.surface,
                                  activeTrackColor: AppColors.primary,
                                  onChanged: _isSaving
                                      ? null
                                      : (value) =>
                                          setState(() => _isActive = value),
                                ),
                              ],
                            ),
                          ),

                          if (_errorMessage != null) ...[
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
                                      _errorMessage!,
                                      style: AppText.caption.copyWith(
                                        color: AppColors.danger,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              GlassSurface(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppRadius.large),
                  topRight: Radius.circular(AppRadius.large),
                ),
                color: AppColors.glassFill,
                shadows: AppShadows.bottomBar,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.l,
                      AppSpace.m,
                      AppSpace.l,
                      AppSpace.m,
                    ),
                    child: AppButton(
                      label: widget.isEditing ? 'Save changes' : 'Create banner',
                      isLoading: _isSaving,
                      onPressed: _isBusy ? null : _save,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTargetSelector() {
    if (_isLoadingTargets) {
      return Container(
        padding: const EdgeInsets.all(AppSpace.m),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.mediumBorder,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const SizedBox(
              width: AppSpace.l,
              height: AppSpace.l,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: AppSpace.m),
            Text('Loading options...', style: AppText.caption),
          ],
        ),
      );
    }

    if (_targetsError != null) {
      return Container(
        padding: const EdgeInsets.all(AppSpace.m),
        decoration: const BoxDecoration(
          color: AppColors.lowBg,
          borderRadius: AppRadius.mediumBorder,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _targetsError!,
                style: AppText.caption.copyWith(color: AppColors.danger),
              ),
            ),
            TextButton(
              onPressed: _loadTargetOptions,
              child: Text(
                'Retry',
                style: AppText.label.copyWith(color: AppColors.primary),
              ),
            ),
          ],
        ),
      );
    }

    if (_actionType == PromoBannerActionTypes.category) {
      if (_categories.isEmpty) {
        return Text(
          'No categories available. Create a category first.',
          style: AppText.caption.copyWith(color: AppColors.danger),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpace.xs,
              bottom: AppSpace.s,
            ),
            child: Text('Target category', style: AppText.label),
          ),
          DropdownButtonFormField<int>(
            key: const ValueKey('banner_category_dropdown'),
            initialValue: _selectedCategoryId,
            isExpanded: true,
            decoration: const InputDecoration(
              constraints: BoxConstraints(minHeight: AppSpace.inputHeight),
            ),
            style: AppText.body,
            dropdownColor: AppColors.surface,
            items: [
              for (final cat in _categories)
                DropdownMenuItem<int>(
                  value: cat.id,
                  child: Text(
                    cat.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: _isSaving
                ? null
                : (value) => setState(() => _selectedCategoryId = value),
            validator: (value) => value == null ? 'Select a category.' : null,
          ),
        ],
      );
    }

    // Product action
    if (_products.isEmpty) {
      return Text(
        'No active products available to link.',
        style: AppText.caption.copyWith(color: AppColors.danger),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpace.xs,
            bottom: AppSpace.s,
          ),
          child: Text('Target product', style: AppText.label),
        ),
        DropdownButtonFormField<int>(
          key: const ValueKey('banner_product_dropdown'),
          initialValue: _selectedProductId,
          isExpanded: true,
          decoration: const InputDecoration(
            constraints: BoxConstraints(minHeight: AppSpace.inputHeight),
          ),
          style: AppText.body,
          dropdownColor: AppColors.surface,
          items: [
            for (final product in _products)
              DropdownMenuItem<int>(
                value: product.id,
                child: Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: _isSaving
              ? null
              : (value) => setState(() => _selectedProductId = value),
          validator: (value) => value == null ? 'Select a product.' : null,
        ),
      ],
    );
  }
}

class _ActionTypePicker extends StatelessWidget {
  const _ActionTypePicker({
    required this.selected,
    required this.enabled,
    required this.onSelect,
  });

  final String selected;
  final bool enabled;
  final ValueChanged<String> onSelect;

  static const _options = [
    (PromoBannerActionTypes.none, 'None'),
    (PromoBannerActionTypes.category, 'Category'),
    (PromoBannerActionTypes.product, 'Product'),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < _options.length; i++) ...[
          Expanded(
            child: PressBounce(
              enabled: enabled,
              child: Material(
                color: selected == _options[i].$1
                    ? AppColors.primary
                    : AppColors.surface,
                borderRadius: AppRadius.fullBorder,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: enabled ? () => onSelect(_options[i].$1) : null,
                  borderRadius: AppRadius.fullBorder,
                  child: Container(
                    height: AppSpace.touchTarget,
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.fullBorder,
                      border: Border.all(
                        color: selected == _options[i].$1
                            ? AppColors.primary
                            : AppColors.border,
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _options[i].$2,
                      style: AppText.label.copyWith(
                        color: selected == _options[i].$1
                            ? AppColors.surface
                            : AppColors.textSecondary,
                      ),
                      maxLines: 1,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (i < _options.length - 1) const SizedBox(width: AppSpace.s),
        ],
      ],
    );
  }
}
