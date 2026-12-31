import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/emergency_contact.dart';
import '../providers/senior_hub_controller.dart';
import '../utils/validators.dart';
import '../widgets/confirm_dialog.dart';

class ContactFormScreen extends StatefulWidget {
  const ContactFormScreen({
    super.key,
    required this.controller,
    this.existing,
  });

  final SeniorHubController controller;
  final EmergencyContact? existing;

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _relationshipController;
  late final TextEditingController _phoneController;
  late bool _isPrimary;

  @override
  void initState() {
    super.initState();
    final contact = widget.existing;
    _nameController = TextEditingController(text: contact?.name ?? '');
    _relationshipController = TextEditingController(text: contact?.relationship ?? '');
    _phoneController = TextEditingController(text: contact?.phoneNumber ?? '');
    _isPrimary = contact?.isPrimary ?? widget.controller.contacts.isEmpty;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _relationshipController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final existing = widget.existing;
    if (existing != null) {
      await widget.controller.saveContact(
        existing.copyWith(
          name: _nameController.text.trim(),
          relationship: _relationshipController.text.trim(),
          phoneNumber: _phoneController.text.trim(),
          isPrimary: _isPrimary,
        ),
      );
    } else {
      await widget.controller.createContact(
        name: _nameController.text,
        relationship: _relationshipController.text,
        phoneNumber: _phoneController.text,
        isPrimary: _isPrimary,
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete ${existing.name}?',
      message: 'Remove this trusted contact from SeniorHub?',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (confirmed && mounted) {
      await widget.controller.deleteContact(existing.id);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Contact' : 'Add Contact')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.screenPaddingH),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full name',
                hintText: 'e.g., Priya Patel',
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) => Validators.requiredText(v, label: 'Name'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _relationshipController,
              decoration: const InputDecoration(
                labelText: 'Relationship / role',
                hintText: 'e.g., Daughter, Doctor, Pharmacy',
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) => Validators.requiredText(v, label: 'Relationship'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                hintText: 'e.g., (555) 234-8910',
              ),
              validator: Validators.phoneNumber,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Primary emergency contact'),
              subtitle: const Text('Highlighted on the Home SOS banner'),
              value: _isPrimary,
              onChanged: (v) => setState(() => _isPrimary = v),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: Text(isEdit ? 'Save Changes' : 'Save Contact'),
            ),
            if (isEdit) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete Contact'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
