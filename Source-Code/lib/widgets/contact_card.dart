import 'package:material_ui/material_ui.dart';

import '../models/emergency_contact.dart';
import 'status_badge.dart';

class ContactCard extends StatelessWidget {
  const ContactCard({
    super.key,
    required this.contact,
    required this.onCopy,
    this.onEdit,
  });

  final EmergencyContact contact;
  final VoidCallback onCopy;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: contact.isPrimary ? colors.errorContainer : colors.primaryContainer,
              child: Icon(
                contact.isPrimary ? Icons.favorite : Icons.person,
                color: contact.isPrimary ? colors.onErrorContainer : colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(contact.name, style: Theme.of(context).textTheme.titleMedium),
                      if (contact.isPrimary)
                        StatusBadge(label: 'Primary', color: colors.error, icon: Icons.star),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    contact.relationship,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    contact.phoneNumber,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(color: colors.primary),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  tooltip: 'Copy phone number',
                  onPressed: onCopy,
                  icon: const Icon(Icons.copy),
                ),
                if (onEdit != null)
                  IconButton(
                    tooltip: 'Edit contact',
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
