import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/category_icons.dart';
import '../../models/category.dart';
import '../../providers/admin_provider.dart';
import '../../services/admin_service.dart';
import '../../services/category_service.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_empty_state.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/soft_surface.dart';

/// Admin Category Management screen: lists categories with pull-to-refresh,
/// Add / Edit dialog (with inline 409 duplicate-name handling), and Delete
/// confirmation dialog (surfacing backend 409 if products still use the category).
class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({
    super.key,
    required this.adminService,
    required this.categoryService,
    this.onCategoriesChanged,
  });

  final AdminService adminService;
  final CategoryService categoryService;
  final VoidCallback? onCategoriesChanged;

  @override
  State<AdminCategoriesScreen> createState() => _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen> {
  List<Category> _categories = const [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCategories(showSpinner: true);
  }

  Future<void> _loadCategories({required bool showSpinner}) async {
    if (showSpinner) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final items = await widget.categoryService.getAll();
      if (!mounted) return;
      setState(() {
        _categories = items;
        _isLoading = false;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not load categories. Please try again.';
      });
    }
  }

  Future<void> _openFormDialog([Category? existing]) async {
    final saved = await showDialog<Category>(
      context: context,
      barrierColor: AppColors.scrim,
      builder: (_) => _CategoryFormDialog(
        adminService: widget.adminService,
        existing: existing,
      ),
    );
    if (!mounted || saved == null) return;

    await _loadCategories(showSpinner: false);
    if (!mounted) return;

    widget.onCategoriesChanged?.call();

    // If a category was renamed, refresh AdminProductsTab so product cards show the new name.
    if (existing != null && existing.name != saved.name) {
      context.read<AdminProvider>().notifyProductsChanged();
    }

    _showSnackBar(
      existing == null ? 'Category created.' : 'Category updated.',
    );
  }

  Future<void> _confirmDelete(Category category) async {
    final deleted = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.scrim,
      builder: (_) => _DeleteCategoryDialog(
        adminService: widget.adminService,
        category: category,
      ),
    );
    if (!mounted || deleted != true) return;

    await _loadCategories(showSpinner: false);
    if (!mounted) return;

    widget.onCategoriesChanged?.call();
    _showSnackBar('Deleted "${category.name}".');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.l,
                  AppSpace.m,
                  AppSpace.l,
                  AppSpace.s,
                ),
                child: Row(
                  children: [
                    SoftIconButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: AppSpace.m),
                    Expanded(
                      child: Text(
                        'Categories',
                        style: AppText.heading,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    AppButton(
                      label: 'Add',
                      icon: Icons.add_rounded,
                      small: true,
                      onPressed: () => _openFormDialog(),
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null && _categories.isEmpty) {
      return AppEmptyState(
        icon: Icons.wifi_off_rounded,
        accentTopIcon: Icons.sync_problem_rounded,
        accentBottomIcon: Icons.refresh_rounded,
        title: 'Could not load categories',
        message: _errorMessage!,
        actionLabel: 'Try again',
        actionIcon: Icons.refresh_rounded,
        onAction: () => _loadCategories(showSpinner: true),
      );
    }

    if (_categories.isEmpty) {
      return AppEmptyState(
        icon: Icons.category_outlined,
        accentTopIcon: Icons.add_circle_outline_rounded,
        accentBottomIcon: Icons.inventory_2_outlined,
        title: 'No categories yet',
        message: 'Create your first category to organize products in the store.',
        actionLabel: 'Add category',
        actionIcon: Icons.add_rounded,
        onAction: () => _openFormDialog(),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () => _loadCategories(showSpinner: false),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.l,
          AppSpace.s,
          AppSpace.l,
          AppSpace.xl,
        ),
        itemCount: _categories.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpace.m),
        itemBuilder: (context, index) {
          final category = _categories[index];
          return _CategoryCard(
            category: category,
            onEdit: () => _openFormDialog(category),
            onDelete: () => _confirmDelete(category),
          );
        },
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  final Category category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final description = category.description?.trim();
    final hasDescription = description != null && description.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(AppSpace.m),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mediumBorder,
        border: Border.all(color: AppColors.surface, width: 1.5),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: AppSpace.touchTarget,
                height: AppSpace.touchTarget,
                decoration: BoxDecoration(
                  color: AppColors.pendingBg,
                  borderRadius: AppRadius.inner(AppRadius.medium, AppSpace.s),
                ),
                alignment: Alignment.center,
                child: Icon(
                  iconForCategoryName(category.name),
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: AppText.bodyStrong,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (hasDescription) ...[
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        description,
                        style: AppText.caption,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s),
          const Divider(),
          Row(
            children: [
              TextButton.icon(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    AppSpace.touchTarget,
                    AppSpace.touchTarget,
                  ),
                  foregroundColor: AppColors.primary,
                ),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(
                  'Edit',
                  style: AppText.label.copyWith(color: AppColors.primary),
                ),
              ),
              const SizedBox(width: AppSpace.s),
              TextButton.icon(
                onPressed: onDelete,
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    AppSpace.touchTarget,
                    AppSpace.touchTarget,
                  ),
                  foregroundColor: AppColors.danger,
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: Text(
                  'Delete',
                  style: AppText.label.copyWith(color: AppColors.danger),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryFormDialog extends StatefulWidget {
  const _CategoryFormDialog({
    required this.adminService,
    this.existing,
  });

  final AdminService adminService;
  final Category? existing;

  @override
  State<_CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<_CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descFocus = FocusNode();

  late final TextEditingController _nameController;
  late final TextEditingController _descController;

  bool _isSaving = false;
  String? _errorMessage;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _descController = TextEditingController(
      text: widget.existing?.description ?? '',
    );
  }

  @override
  void dispose() {
    _descFocus.dispose();
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (_isSaving || !_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final name = _nameController.text.trim();
    final description = _descController.text.trim();

    try {
      final result = _isEditing
          ? await widget.adminService.updateCategory(
              widget.existing!.id,
              name: name,
              description: description.isEmpty ? null : description,
            )
          : await widget.adminService.createCategory(
              name: name,
              description: description.isEmpty ? null : description,
            );
      if (!mounted) return;
      Navigator.of(context).pop(result);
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
        _errorMessage = 'Could not save category. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.largeBorder),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpace.xl),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing ? 'Edit category' : 'Add category',
                style: AppText.heading,
              ),
              const SizedBox(height: AppSpace.l),
              AppTextField(
                label: 'Category name',
                controller: _nameController,
                hintText: 'e.g. Pain Relief',
                textInputAction: TextInputAction.next,
                inputFormatters: [LengthLimitingTextInputFormatter(100)],
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Category name is required.';
                  }
                  return null;
                },
                enabled: !_isSaving,
                onFieldSubmitted: (_) => _descFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpace.m),
              AppTextField(
                label: 'Description (optional)',
                controller: _descController,
                focusNode: _descFocus,
                hintText: 'Short summary for customers and staff',
                maxLines: 3,
                textInputAction: TextInputAction.done,
                inputFormatters: [LengthLimitingTextInputFormatter(255)],
                enabled: !_isSaving,
                onFieldSubmitted: (_) => _save(),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: AppSpace.m),
                Text(
                  _errorMessage!,
                  style: AppText.caption.copyWith(color: AppColors.danger),
                ),
              ],
              const SizedBox(height: AppSpace.l),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Cancel',
                      variant: AppButtonVariant.secondary,
                      small: true,
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: AppSpace.m),
                  Expanded(
                    child: AppButton(
                      label: _isEditing ? 'Save' : 'Create',
                      small: true,
                      isLoading: _isSaving,
                      onPressed: _isSaving ? null : _save,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeleteCategoryDialog extends StatefulWidget {
  const _DeleteCategoryDialog({
    required this.adminService,
    required this.category,
  });

  final AdminService adminService;
  final Category category;

  @override
  State<_DeleteCategoryDialog> createState() => _DeleteCategoryDialogState();
}

class _DeleteCategoryDialogState extends State<_DeleteCategoryDialog> {
  bool _isDeleting = false;
  String? _errorMessage;

  Future<void> _delete() async {
    if (_isDeleting) return;
    setState(() {
      _isDeleting = true;
      _errorMessage = null;
    });

    try {
      await widget.adminService.deleteCategory(widget.category.id);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
        _errorMessage = 'Could not delete category. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.largeBorder),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Delete category?', style: AppText.heading),
            const SizedBox(height: AppSpace.s),
            Text(
              'Delete "${widget.category.name}"? Categories with products assigned cannot be deleted until those products are moved.',
              style: AppText.body.copyWith(color: AppColors.textSecondary),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: AppSpace.m),
              Text(
                _errorMessage!,
                style: AppText.caption.copyWith(color: AppColors.danger),
              ),
            ],
            const SizedBox(height: AppSpace.l),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Cancel',
                    variant: AppButtonVariant.secondary,
                    small: true,
                    onPressed: _isDeleting
                        ? null
                        : () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: AppSpace.m),
                Expanded(
                  child: AppButton(
                    label: 'Delete',
                    variant: AppButtonVariant.danger,
                    small: true,
                    isLoading: _isDeleting,
                    onPressed: _isDeleting ? null : _delete,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
