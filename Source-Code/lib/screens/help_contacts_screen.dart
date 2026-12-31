import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/care_guide.dart';
import '../models/emergency_contact.dart';
import '../providers/senior_hub_controller.dart';
import '../widgets/contact_card.dart';
import '../widgets/emergency_sheet.dart';
import '../widgets/emergency_sos_banner.dart';
import '../widgets/empty_state_view.dart';
import 'contact_form_screen.dart';
import 'guide_detail_screen.dart';

class HelpContactsScreen extends StatefulWidget {
  const HelpContactsScreen({super.key, required this.controller});

  final SeniorHubController controller;

  @override
  State<HelpContactsScreen> createState() => _HelpContactsScreenState();
}

class _HelpContactsScreenState extends State<HelpContactsScreen> {
  int _section = 0; // 0 = Contacts, 1 = Guides
  String _searchQuery = '';
  String _selectedCategory = 'All';

  Future<void> _openContactForm([EmergencyContact? contact]) async {
    final allowed = await ensureCaregiverAccess(context, widget.controller);
    if (!allowed || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ContactFormScreen(
          controller: widget.controller,
          existing: contact,
        ),
      ),
    );
  }

  Future<void> _copyNumber(String phone) async {
    await Clipboard.setData(ClipboardData(text: phone));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied $phone')),
    );
  }

  IconData _guideIcon(String key) {
    switch (key) {
      case 'shield':
        return Icons.shield_outlined;
      case 'medication':
        return Icons.medication_outlined;
      case 'water':
        return Icons.water_drop_outlined;
      case 'phone':
        return Icons.phone_locked_outlined;
      default:
        return Icons.menu_book_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final contacts = controller.contacts;
    final allGuides = controller.guides;
    final categories = ['All', ...{for (final g in allGuides) g.category}];
    final filteredGuides = allGuides.where((guide) {
      final matchesCat = _selectedCategory == 'All' || guide.category == _selectedCategory;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          guide.title.toLowerCase().contains(q) ||
          guide.summary.toLowerCase().contains(q) ||
          guide.category.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Help & Contacts')),
      floatingActionButton: _section == 0
          ? FloatingActionButton.extended(
              heroTag: 'add_contact_fab',
              onPressed: () => _openContactForm(),
              icon: const Icon(Icons.person_add),
              label: const Text('Add Contact'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.screenPaddingH,
          12,
          AppConstants.screenPaddingH,
          96,
        ),
        children: [
          EmergencySosBanner(
            contactLabel: 'Tap to open emergency numbers & Medical ID',
            onTap: () => showEmergencySheet(context, controller),
          ),
          const SizedBox(height: 16),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, icon: Icon(Icons.contact_phone), label: Text('Contacts')),
              ButtonSegment(value: 1, icon: Icon(Icons.menu_book), label: Text('Guides')),
            ],
            selected: {_section},
            onSelectionChanged: (values) => setState(() => _section = values.first),
          ),
          const SizedBox(height: 18),
          if (_section == 0) ...[
            if (contacts.isEmpty)
              EmptyStateView(
                icon: Icons.contacts_outlined,
                title: 'No trusted contacts yet',
                subtitle: 'Add a family member, caregiver, doctor, or local pharmacy for quick access.',
                actionLabel: 'Add Contact',
                onAction: () => _openContactForm(),
              )
            else
              for (final contact in contacts) ...[
                ContactCard(
                  contact: contact,
                  onCopy: () => _copyNumber(contact.phoneNumber),
                  onEdit: () => _openContactForm(contact),
                ),
                const SizedBox(height: 12),
              ],
          ] else ...[
            TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search wellness & safety guides',
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categories
                  .map(
                    (cat) => FilterChip(
                      label: Text(cat),
                      selected: _selectedCategory == cat,
                      onSelected: (_) => setState(() => _selectedCategory = cat),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),
            if (filteredGuides.isEmpty)
              const EmptyStateView(
                icon: Icons.search_off,
                title: 'No guides found',
                subtitle: 'Try clearing your search or choosing a different category.',
              )
            else
              for (final CareGuide guide in filteredGuides) ...[
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: CircleAvatar(
                      radius: 22,
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      child: Icon(
                        _guideIcon(guide.iconKey),
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                    title: Text(guide.title, style: Theme.of(context).textTheme.titleMedium),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('${guide.category} · ${guide.readMinutes} min read\n${guide.summary}'),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => GuideDetailScreen(guide: guide),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
          ],
        ],
      ),
    );
  }
}
