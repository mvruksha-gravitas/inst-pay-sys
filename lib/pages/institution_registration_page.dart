import 'package:flutter/material.dart';
import 'package:institutation_payment_system/services/firebase_institution_repository.dart';

class InstitutionRegistrationPage extends StatefulWidget {
  const InstitutionRegistrationPage({super.key});

  @override
  State<InstitutionRegistrationPage> createState() => _InstitutionRegistrationPageState();
}

class _InstitutionRegistrationPageState extends State<InstitutionRegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _institutionController = TextEditingController();
  final _personController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _institutionController.dispose();
    _personController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;

  String? _phoneValidator(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 7 || digits.length > 15) return 'Enter a valid phone number';
    return null;
  }

  String? _emailValidator(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    final re = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!re.hasMatch(v.trim())) return 'Enter a valid email';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      await FirebaseInstitutionRepository().submitInstitutionRequest(
        institutionName: _institutionController.text.trim(),
        personName: _personController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        email: _emailController.text.trim(),
      );
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (ctx) => const _ThankYouDialog(),
      );
      if (!mounted) return;
      _formKey.currentState!.reset();
      _institutionController.clear();
      _personController.clear();
      _phoneController.clear();
      _emailController.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error submitting request: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Institution Enrollment')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const _HeaderSection(),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2))),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            _LabeledField(label: 'Name Of The Institution', controller: _institutionController, validator: _requiredValidator, icon: Icons.apartment),
                            const SizedBox(height: 12),
                            _LabeledField(label: 'Person Name', controller: _personController, validator: _requiredValidator, icon: Icons.person_outline),
                            const SizedBox(height: 12),
                            _LabeledField(label: 'Phone Number', controller: _phoneController, validator: _phoneValidator, icon: Icons.phone, keyboardType: TextInputType.phone),
                            const SizedBox(height: 12),
                            _LabeledField(label: 'Email ID', controller: _emailController, validator: _emailValidator, icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                icon: _submitting ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send),
                                label: Text(_submitting ? 'Submitting...' : 'Submit Enrollment'),
                                onPressed: _submitting ? null : _submit,
                              ),
                            ),
                          ],
                        ),
                      ),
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

class _HeaderSection extends StatelessWidget {
  const _HeaderSection();
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text('Register your Institution', style: theme.textTheme.headlineMedium, textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text('Provide your details to request access. An admin will review your request.', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant), textAlign: TextAlign.center),
      ],
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label; final TextEditingController controller; final String? Function(String?)? validator; final IconData icon; final TextInputType? keyboardType;
  const _LabeledField({required this.label, required this.controller, required this.validator, required this.icon, this.keyboardType});
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, color: Colors.blue), border: const OutlineInputBorder()),
    );
  }
}

class _ThankYouDialog extends StatelessWidget {
  const _ThankYouDialog();
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Thank you for enrolling'),
      content: const Text('Your institution registration request has been submitted and is awaiting admin approval.'),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
      ],
    );
  }
}
