import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/input_formatters.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/soft_surface.dart';

/// Allows signed-in users to edit their full name, phone, and saved delivery address
/// via PUT /api/Auth/me and syncs the updated User back into AuthProvider.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;

  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameController = TextEditingController(text: user?.fullName ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _addressController = TextEditingController(text: user?.address ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (_isSaving || !_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await context.read<AuthProvider>().updateProfile(
            fullName: _nameController.text,
            phone: _phoneController.text,
            address: _addressController.text,
          );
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
        _errorMessage = 'Could not update your profile. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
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
                        onPressed:
                            _isSaving ? null : () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: AppSpace.m),
                      Expanded(
                        child: Text(
                          'Edit profile',
                          style: AppText.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.l),
                  AppTextField(
                    label: 'Full name',
                    controller: _nameController,
                    hintText: 'Mariam Hassan',
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    validator: Validators.fullName,
                    enabled: !_isSaving,
                  ),
                  const SizedBox(height: AppSpace.m),
                  AppTextField(
                    label: 'Phone, optional',
                    controller: _phoneController,
                    hintText: '01xxxxxxxxx',
                    helperText:
                        'Used by the courier when your order is delivered.',
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [PhoneInputFormatter()],
                    validator: Validators.optionalPhone,
                    enabled: !_isSaving,
                  ),
                  const SizedBox(height: AppSpace.m),
                  AppTextField(
                    label: 'Delivery address, optional',
                    controller: _addressController,
                    hintText: 'Street, building, floor, area, city',
                    helperText:
                        'Prefilled automatically whenever you check out.',
                    keyboardType: TextInputType.streetAddress,
                    textInputAction: TextInputAction.done,
                    maxLines: 3,
                    minLines: 2,
                    validator: Validators.optionalAddress,
                    enabled: !_isSaving,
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
                  const SizedBox(height: AppSpace.xl),
                  AppButton(
                    label: 'Save changes',
                    isLoading: _isSaving,
                    onPressed: _isSaving ? null : _save,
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
