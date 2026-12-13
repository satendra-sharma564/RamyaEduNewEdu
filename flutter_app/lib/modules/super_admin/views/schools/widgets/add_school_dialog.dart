import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../controllers/schools/schools_controller.dart';

class AddSchoolDialog extends StatefulWidget {
  final SchoolsController controller;

  const AddSchoolDialog({
    super.key,
    required this.controller,
  });

  @override
  State<AddSchoolDialog> createState() => _AddSchoolDialogState();
}

class _AddSchoolDialogState extends State<AddSchoolDialog> {
  final _formKey = GlobalKey<FormState>();

  final _schoolNameController = TextEditingController();
  final _schoolCodeController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _principalController = TextEditingController();
  final _websiteController = TextEditingController();

  final _adminNameController = TextEditingController();
  final _adminEmailController = TextEditingController();
  final _adminPhoneController = TextEditingController();
  final _adminPasswordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _schoolNameController.dispose();
    _schoolCodeController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _principalController.dispose();
    _websiteController.dispose();
    _adminNameController.dispose();
    _adminEmailController.dispose();
    _adminPhoneController.dispose();
    _adminPasswordController.dispose();
    super.dispose();
  }

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }

    return null;
  }

  String? _phoneValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }

    if (!RegExp(r'^\d{10,15}$').hasMatch(value.trim())) {
      return 'Enter 10 to 15 digits';
    }

    return null;
  }

  String? _schoolCodeValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'School code is required';
    }

    if (!RegExp(r'^[A-Z0-9-]{3,20}$').hasMatch(value.trim())) {
      return 'Use 3-20 uppercase letters, numbers or hyphens';
    }

    return null;
  }

  String? _websiteValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final uri = Uri.tryParse(value.trim());

    if (uri == null ||
        !uri.hasScheme ||
        !uri.hasAuthority ||
        !['http', 'https'].contains(uri.scheme)) {
      return 'Enter a valid URL starting with https://';
    }

    return null;
  }

  String? _passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Admin password is required';
    }

    if (value.length < 8) {
      return 'Password must contain at least 8 characters';
    }

    return null;
  }

  InputDecoration _decoration(
    String label,
    IconData icon, {
    String? hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, size: 20),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF7F8FA),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: Color(0xFFE5E9F0),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: Color(0xFFE5E9F0),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: AppTheme.accent,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    required String? Function(String?) validator,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
    Widget? suffixIcon,
    int maxLines = 1,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      maxLines: maxLines,
      onChanged: onChanged,
      decoration: _decoration(
        label,
        icon,
        hint: hint,
        suffixIcon: suffixIcon,
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 20,
        bottom: 14,
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: AppTheme.accent,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final schoolData = <String, dynamic>{
      'name': _schoolNameController.text.trim(),
      'schoolCode': _schoolCodeController.text.trim().toUpperCase(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'address': _addressController.text.trim(),
      'principalName': _principalController.text.trim(),
      'website': _websiteController.text.trim(),
      'adminName': _adminNameController.text.trim(),
      'adminEmail': _adminEmailController.text.trim(),
      'adminPhone': _adminPhoneController.text.trim(),
      'adminPassword': _adminPasswordController.text,
    };

    final success = await widget.controller.createSchool(schoolData);

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();

      Get.snackbar(
        'Success',
        'School registered successfully.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF16A36A),
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        'Registration Failed',
        widget.controller.errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 620,
          maxHeight: 750,
        ),
        child: Column(
          children: [
            _buildDialogHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle('School Information'),
                      _buildField(
                        label: 'School Name *',
                        icon: Icons.apartment_outlined,
                        controller: _schoolNameController,
                        validator: (value) {
                          if (value == null || value.trim().length < 2) {
                            return 'Enter at least 2 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildField(
                        label: 'School Code *',
                        icon: Icons.qr_code,
                        controller: _schoolCodeController,
                        validator: _schoolCodeValidator,
                        hint: 'Example: RAMYA001',
                        textCapitalization: TextCapitalization.characters,
                        onChanged: (value) {
                          final upper = value.toUpperCase();

                          if (value != upper) {
                            _schoolCodeController.value =
                                _schoolCodeController.value.copyWith(
                              text: upper,
                              selection: TextSelection.collapsed(
                                offset: upper.length,
                              ),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildField(
                        label: 'School Email *',
                        icon: Icons.email_outlined,
                        controller: _emailController,
                        validator: _emailValidator,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 14),
                      _buildField(
                        label: 'School Phone *',
                        icon: Icons.phone_outlined,
                        controller: _phoneController,
                        validator: _phoneValidator,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 14),
                      _buildField(
                        label: 'School Address *',
                        icon: Icons.location_on_outlined,
                        controller: _addressController,
                        validator: (value) {
                          if (value == null || value.trim().length < 5) {
                            return 'Enter at least 5 characters';
                          }
                          return null;
                        },
                        maxLines: 2,
                      ),
                      const SizedBox(height: 14),
                      _buildField(
                        label: 'Principal Name',
                        icon: Icons.person_outline,
                        controller: _principalController,
                        validator: (_) => null,
                      ),
                      const SizedBox(height: 14),
                      _buildField(
                        label: 'Website',
                        icon: Icons.language,
                        controller: _websiteController,
                        validator: _websiteValidator,
                        hint: 'https://example.com',
                        keyboardType: TextInputType.url,
                      ),
                      _sectionTitle('School Admin Account'),
                      _buildField(
                        label: 'Admin Full Name *',
                        icon: Icons.person_outline,
                        controller: _adminNameController,
                        validator: (value) {
                          if (value == null || value.trim().length < 2) {
                            return 'Enter at least 2 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildField(
                        label: 'Admin Email *',
                        icon: Icons.alternate_email,
                        controller: _adminEmailController,
                        validator: _emailValidator,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 14),
                      _buildField(
                        label: 'Admin Phone *',
                        icon: Icons.phone_android_outlined,
                        controller: _adminPhoneController,
                        validator: _phoneValidator,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _adminPasswordController,
                        validator: _passwordValidator,
                        obscureText: _obscurePassword,
                        decoration: _decoration(
                          'Admin Password *',
                          Icons.lock_outline,
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _buildDialogActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 20,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFE9EDF4),
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF0FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.add_business_outlined,
              color: Color(0xFF356AE6),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Register New School',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Enter school and administrator details.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogActions() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Color(0xFFE9EDF4),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          const SizedBox(width: 12),
          Obx(() {
            final isCreating = widget.controller.isCreating.value;

            return ElevatedButton.icon(
              onPressed: isCreating ? null : _submit,
              icon: isCreating
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check, size: 18),
              label: Text(
                isCreating ? 'Registering...' : 'Register School',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
