import 'package:flutter/material.dart';

import '../models/service_item.dart';
import '../services/app_scope.dart';
import '../theme/app_colors.dart';
import '../utils/service_icons.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';

/// Opens the Add / Edit form. Returns a success message after saving,
/// or null if the user cancelled.
Future<String?> showServiceForm(
  BuildContext context, {
  ServiceItem? existing,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ServiceFormSheet(existing: existing),
  );
}

/// One form for both CREATE (existing == null) and UPDATE.
class ServiceFormSheet extends StatefulWidget {
  const ServiceFormSheet({super.key, this.existing});

  final ServiceItem? existing;

  @override
  State<ServiceFormSheet> createState() => _ServiceFormSheetState();
}

class _ServiceFormSheetState extends State<ServiceFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title =
      TextEditingController(text: widget.existing?.title ?? '');
  late final TextEditingController _description =
      TextEditingController(text: widget.existing?.description ?? '');

  String? _iconKey;
  late int _colorValue;
  bool _saving = false;
  bool _showIconError = false;
  String? _error;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existingKey = widget.existing?.iconKey;
    _iconKey = ServiceIcons.isValidKey(existingKey) ? existingKey : null;
    _colorValue =
        widget.existing?.colorValue ?? ServicePalette.colors.first.toARGB32();
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final formOk = _formKey.currentState?.validate() ?? false;
    final iconOk = _iconKey != null;
    setState(() {
      _showIconError = !iconOk;
      _error = null;
    });
    if (!formOk || !iconOk) return;

    setState(() => _saving = true);
    final scope = AppScope.of(context);
    final navigator = Navigator.of(context);
    final title = _title.text.trim();

    try {
      if (_isEdit) {
        // UPDATE
        await scope.repository.updateService(
          id: widget.existing!.id,
          title: title,
          description: _description.text,
          iconKey: _iconKey!,
          colorValue: _colorValue,
        );
        navigator.pop('"$title" updated successfully.');
      } else {
        // CREATE
        final uid = scope.authService.currentUser?.uid;
        if (uid == null) {
          throw StateError('You are no longer logged in.');
        }
        await scope.repository.createService(
          ownerId: uid,
          title: title,
          description: _description.text,
          iconKey: _iconKey!,
          colorValue: _colorValue,
        );
        navigator.pop('"$title" added successfully.');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Could not save service: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(_colorValue);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.92,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 5,
                          decoration: BoxDecoration(
                            color: AppColors.inputBorder,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildHeader(),
                      const SizedBox(height: 20),
                      _buildPreview(color),
                      const SizedBox(height: 20),
                      AppTextField(
                        controller: _title,
                        label: 'Service title',
                        hint: 'e.g. Website Design',
                        icon: Icons.title_rounded,
                        maxLength: 60,
                        textInputAction: TextInputAction.next,
                        validator: (v) => Validators.requiredText(
                          v,
                          'Service title',
                          min: 3,
                          max: 60,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AppTextField(
                        controller: _description,
                        label: 'Description',
                        hint: 'What does this service include?',
                        icon: Icons.notes_rounded,
                        maxLines: 4,
                        maxLength: 300,
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        validator: (v) => Validators.requiredText(
                          v,
                          'Description',
                          min: 10,
                          max: 300,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const _SectionLabel('Choose an icon'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final option in ServiceIcons.options)
                            _IconChoice(
                              option: option,
                              color: color,
                              selected: option.key == _iconKey,
                              onTap: () => setState(() {
                                _iconKey = option.key;
                                _showIconError = false;
                              }),
                            ),
                        ],
                      ),
                      if (_showIconError)
                        const Padding(
                          padding: EdgeInsets.only(top: 8, left: 4),
                          child: Text(
                            'Please choose an icon for this service.',
                            style: TextStyle(
                              color: AppColors.error,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      const _SectionLabel('Accent colour'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final c in ServicePalette.colors)
                            _ColorDot(
                              color: c,
                              selected: c.toARGB32() == _colorValue,
                              onTap: () => setState(
                                () => _colorValue = c.toARGB32(),
                              ),
                            ),
                        ],
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 16),
                        StatusBanner(message: _error!),
                      ],
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _saving
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 56),
                                foregroundColor: AppColors.textMuted,
                                side: const BorderSide(
                                  color: AppColors.inputBorder,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: PrimaryButton(
                              label: _isEdit ? 'Save Changes' : 'Add Service',
                              icon: Icons.cloud_upload_rounded,
                              isLoading: _saving,
                              onPressed: _save,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        IconTile(
          icon: _isEdit ? Icons.edit_note_rounded : Icons.add_box_rounded,
          color: AppColors.violet,
          size: 46,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEdit ? 'Edit Service' : 'New Service',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                _isEdit
                    ? 'Update the details and save to Firebase.'
                    : 'Fill in the details for your new service.',
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Close',
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
        ),
      ],
    );
  }

  /// Live preview of how the card will look.
  Widget _buildPreview(Color color) {
    return ListenableBuilder(
      listenable: Listenable.merge([_title, _description]),
      builder: (context, _) {
        final title = _title.text.trim();
        final description = _description.text.trim();
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.withValues(alpha: 0.14),
                color.withValues(alpha: 0.04),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              IconTile(
                icon: _iconKey == null
                    ? Icons.help_outline_rounded
                    : ServiceIcons.iconFor(_iconKey!),
                color: color,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PREVIEW',
                      style: TextStyle(
                        color: color,
                        fontSize: 11,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title.isEmpty ? 'Your service title' : title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description.isEmpty
                          ? 'A short description appears here.'
                          : description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.option,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final ServiceIconOption option;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: option.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: selected ? color : AppColors.inputFill,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? color : AppColors.inputBorder,
              width: 1.4,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: Icon(
            option.icon,
            color: selected ? Colors.white : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.textDark : Colors.white,
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.35),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: selected
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
            : null,
      ),
    );
  }
}
