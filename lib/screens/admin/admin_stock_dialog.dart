import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../models/admin_models.dart';
import '../../providers/admin_provider.dart';
import '../../services/admin_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

/// Shared dialog for PUT /api/admin/products/{id}/stock used by both
/// AdminProductsTab and AdminLowStockScreen. Returns true if stock was updated.
Future<bool> showAdjustStockDialog({
  required BuildContext context,
  required AdminProduct product,
  required AdminService adminService,
  String title = 'Adjust stock',
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierColor: AppColors.scrim,
    builder: (_) => _AdjustStockDialog(
      product: product,
      adminService: adminService,
      title: title,
    ),
  );
  return result == true;
}

class _AdjustStockDialog extends StatefulWidget {
  const _AdjustStockDialog({
    required this.product,
    required this.adminService,
    required this.title,
  });

  final AdminProduct product;
  final AdminService adminService;
  final String title;

  @override
  State<_AdjustStockDialog> createState() => _AdjustStockDialogState();
}

class _AdjustStockDialogState extends State<_AdjustStockDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _stockController;

  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _stockController = TextEditingController(text: '${widget.product.stock}');
  }

  @override
  void dispose() {
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (_isSaving || !_formKey.currentState!.validate()) return;

    final nextStock = int.parse(_stockController.text.trim());
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await widget.adminService.updateStock(widget.product.id, nextStock);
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
        _errorMessage = 'Could not update stock. Please try again.';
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
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.title, style: AppText.heading),
              const SizedBox(height: AppSpace.xs),
              Text(
                widget.product.name,
                style: AppText.body.copyWith(color: AppColors.textSecondary),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpace.l),
              AppTextField(
                label: 'Stock quantity',
                controller: _stockController,
                hintText: '0',
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(7),
                ],
                validator: (value) {
                  final parsed = int.tryParse(value?.trim() ?? '');
                  if (parsed == null || parsed < 0) {
                    return 'Enter a whole number (0 or more).';
                  }
                  return null;
                },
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
                          : () => Navigator.of(context).pop(false),
                    ),
                  ),
                  const SizedBox(width: AppSpace.m),
                  Expanded(
                    child: AppButton(
                      label: 'Save',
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
