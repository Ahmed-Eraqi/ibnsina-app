import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../models/admin_models.dart';
import '../../models/category.dart';
import '../../providers/admin_provider.dart';
import '../../services/admin_service.dart';
import '../../widgets/admin_image_picker.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/soft_surface.dart';

/// Add / Edit product form calling POST /api/Products or PUT /api/Products/{id}.
/// When editing a discounted product, prefills Regular Price from `originalPrice`
/// and Discount Price from `price`. Clearing Discount Price sends `null` (never 0).
/// Visibility is managed via the toggle on AdminProductsTab, and stock via the Stock dialog.
class AdminProductFormScreen extends StatefulWidget {
  const AdminProductFormScreen({
    super.key,
    required this.adminService,
    required this.categories,
    this.existingProduct,
    this.imagePicker,
  });

  final AdminService adminService;
  final List<Category> categories;
  final AdminProduct? existingProduct;

  /// Optional file picker override for widget tests; defaults to real ImagePicker.
  final ImageFilePicker? imagePicker;

  bool get isEditing => existingProduct != null;

  @override
  State<AdminProductFormScreen> createState() => _AdminProductFormScreenState();
}

class _AdminProductFormScreenState extends State<AdminProductFormScreen> {
  static final _decimalFormatter =
      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'));

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _discountPriceController;
  late final TextEditingController _stockController;
  late final TextEditingController _imageUrlController;

  final _nameFocus = FocusNode();
  final _descFocus = FocusNode();
  final _priceFocus = FocusNode();
  final _discountFocus = FocusNode();
  final _stockFocus = FocusNode();
  final _imageFocus = FocusNode();

  int? _selectedCategoryId;
  bool _isSaving = false;
  bool _isUploadingImage = false;
  String? _errorMessage;

  bool get _isBusy => _isSaving || _isUploadingImage;

  @override
  void initState() {
    super.initState();
    final product = widget.existingProduct;

    _nameController = TextEditingController(text: product?.name ?? '');
    _descriptionController =
        TextEditingController(text: product?.description ?? '');
    _priceController = TextEditingController(
      text: product != null ? _formatEditablePrice(product.regularPrice) : '',
    );
    _discountPriceController = TextEditingController(
      text: product?.discountPrice != null
          ? _formatEditablePrice(product!.discountPrice!)
          : '',
    );
    _stockController = TextEditingController(
      text: product != null ? '${product.stock}' : '0',
    );
    _imageUrlController = TextEditingController(text: product?.imageUrl ?? '');

    if (product != null &&
        widget.categories.any((c) => c.id == product.categoryId)) {
      _selectedCategoryId = product.categoryId;
    } else if (widget.categories.isNotEmpty) {
      _selectedCategoryId = widget.categories.first.id;
    }
  }

  String _formatEditablePrice(double value) {
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _discountPriceController.dispose();
    _stockController.dispose();
    _imageUrlController.dispose();
    _nameFocus.dispose();
    _descFocus.dispose();
    _priceFocus.dispose();
    _discountFocus.dispose();
    _stockFocus.dispose();
    _imageFocus.dispose();
    super.dispose();
  }

  double? _parseDiscountPrice() {
    final trimmed = _discountPriceController.text.trim();
    // Blank or cleared discount price must always send null, never 0.
    if (trimmed.isEmpty) return null;
    return double.tryParse(trimmed);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (_isBusy || !_formKey.currentState!.validate()) return;

    final categoryId = _selectedCategoryId;
    if (categoryId == null) {
      setState(() => _errorMessage = 'Please select a category.');
      return;
    }

    final regularPrice = double.parse(_priceController.text.trim());
    final discountPrice = _parseDiscountPrice();
    final trimmedImage = _imageUrlController.text.trim();
    final imageUrl = trimmedImage.isEmpty ? null : trimmedImage;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      if (widget.isEditing) {
        await widget.adminService.updateProduct(
          productId: widget.existingProduct!.id,
          name: _nameController.text,
          description: _descriptionController.text,
          price: regularPrice,
          discountPrice: discountPrice,
          categoryId: categoryId,
          imageUrl: imageUrl,
        );
      } else {
        final stock = int.parse(_stockController.text.trim());
        await widget.adminService.createProduct(
          name: _nameController.text,
          description: _descriptionController.text,
          price: regularPrice,
          discountPrice: discountPrice,
          stock: stock,
          categoryId: categoryId,
          imageUrl: imageUrl,
        );
      }

      if (!mounted) return;
      context.read<AdminProvider>().notifyProductsChanged();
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
        _errorMessage = 'Could not save product. Please try again.';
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
                                      ? 'Edit product'
                                      : 'Add product',
                                  style: AppText.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpace.l),

                          AppTextField(
                            label: 'Product name',
                            controller: _nameController,
                            focusNode: _nameFocus,
                            hintText: 'Panadol 500mg, 24 tablets',
                            textInputAction: TextInputAction.next,
                            enabled: !_isSaving,
                            validator: (value) {
                              final trimmed = value?.trim() ?? '';
                              if (trimmed.isEmpty) {
                                return 'Enter a product name.';
                              }
                              if (trimmed.length > 150) {
                                return 'Name must be 150 characters or fewer.';
                              }
                              return null;
                            },
                            onFieldSubmitted: (_) => _descFocus.requestFocus(),
                          ),
                          const SizedBox(height: AppSpace.m),

                          // Category dropdown matching design_system.html
                          Padding(
                            padding: const EdgeInsets.only(
                              left: AppSpace.xs,
                              bottom: AppSpace.s,
                            ),
                            child: Text('Category', style: AppText.label),
                          ),
                          DropdownButtonFormField<int>(
                            initialValue: _selectedCategoryId,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              constraints: BoxConstraints(
                                minHeight: AppSpace.inputHeight,
                              ),
                            ),
                            style: AppText.body,
                            dropdownColor: AppColors.surface,
                            items: [
                              for (final cat in widget.categories)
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
                                : (value) {
                                    setState(() => _selectedCategoryId = value);
                                  },
                            validator: (value) =>
                                value == null ? 'Select a category.' : null,
                          ),
                          const SizedBox(height: AppSpace.m),

                          AppTextField(
                            label: 'Description, optional',
                            controller: _descriptionController,
                            focusNode: _descFocus,
                            hintText: 'Active ingredients, usage notes',
                            maxLines: 3,
                            minLines: 2,
                            textInputAction: TextInputAction.next,
                            enabled: !_isSaving,
                            onFieldSubmitted: (_) => _priceFocus.requestFocus(),
                          ),
                          const SizedBox(height: AppSpace.m),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: AppTextField(
                                  label: 'Regular price (EGP)',
                                  controller: _priceController,
                                  focusNode: _priceFocus,
                                  hintText: '38.00',
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  textInputAction: TextInputAction.next,
                                  inputFormatters: [_decimalFormatter],
                                  enabled: !_isSaving,
                                  validator: (value) {
                                    final parsed =
                                        double.tryParse(value?.trim() ?? '');
                                    if (parsed == null ||
                                        parsed < 0.01 ||
                                        parsed > 1000000) {
                                      return 'Enter a price > 0.';
                                    }
                                    return null;
                                  },
                                  onFieldSubmitted: (_) =>
                                      _discountFocus.requestFocus(),
                                ),
                              ),
                              const SizedBox(width: AppSpace.m),
                              Expanded(
                                child: AppTextField(
                                  label: 'Discount price, optional',
                                  controller: _discountPriceController,
                                  focusNode: _discountFocus,
                                  hintText: 'Leave blank for none',
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  textInputAction: TextInputAction.next,
                                  inputFormatters: [_decimalFormatter],
                                  enabled: !_isSaving,
                                  validator: (value) {
                                    final trimmed = value?.trim() ?? '';
                                    if (trimmed.isEmpty) return null;
                                    final discount = double.tryParse(trimmed);
                                    if (discount == null ||
                                        discount <= 0 ||
                                        discount > 1000000) {
                                      return 'Must be > 0.';
                                    }
                                    final regular = double.tryParse(
                                      _priceController.text.trim(),
                                    );
                                    if (regular != null &&
                                        discount >= regular) {
                                      return 'Must be less than regular price.';
                                    }
                                    return null;
                                  },
                                  onFieldSubmitted: (_) {
                                    if (widget.isEditing) {
                                      if (_imageFocus.canRequestFocus) {
                                        _imageFocus.requestFocus();
                                      } else {
                                        FocusScope.of(context).unfocus();
                                      }
                                    } else {
                                      _stockFocus.requestFocus();
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpace.m),

                          if (!widget.isEditing) ...[
                            AppTextField(
                              label: 'Initial stock',
                              controller: _stockController,
                              focusNode: _stockFocus,
                              hintText: '25',
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(7),
                              ],
                              enabled: !_isSaving,
                              validator: (value) {
                                final parsed =
                                    int.tryParse(value?.trim() ?? '');
                                if (parsed == null || parsed < 0) {
                                  return 'Enter 0 or more.';
                                }
                                return null;
                              },
                              onFieldSubmitted: (_) {
                                if (_imageFocus.canRequestFocus) {
                                  _imageFocus.requestFocus();
                                } else {
                                  FocusScope.of(context).unfocus();
                                }
                              },
                            ),
                            const SizedBox(height: AppSpace.m),
                          ] else ...[
                            Container(
                              padding: const EdgeInsets.all(AppSpace.m),
                              decoration: const BoxDecoration(
                                color: AppColors.pendingBg,
                                borderRadius: AppRadius.mediumBorder,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    color: AppColors.pendingText,
                                    size: 18,
                                  ),
                                  const SizedBox(width: AppSpace.s),
                                  Expanded(
                                    child: Text(
                                      'Stock (${widget.existingProduct!.stock}) and visibility are adjusted directly from the Products list.',
                                      style: AppText.caption.copyWith(
                                        color: AppColors.pendingText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpace.m),
                          ],

                          AdminImagePicker(
                            controller: _imageUrlController,
                            folder: 'products',
                            label: 'Product image, optional',
                            urlHintText: '/images/products/panadol.jpg',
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
              // Sticky frosted Save bar stays cleanly above the keyboard.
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
                      label:
                          widget.isEditing ? 'Save changes' : 'Create product',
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
}
