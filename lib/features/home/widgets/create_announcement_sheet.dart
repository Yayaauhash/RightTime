import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../announcement.dart';

class CreateAnnouncementSheet extends StatefulWidget {
  const CreateAnnouncementSheet({super.key});

  @override
  State<CreateAnnouncementSheet> createState() =>
      _CreateAnnouncementSheetState();
}

class _CreateAnnouncementSheetState extends State<CreateAnnouncementSheet> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _details = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    super.dispose();
  }

  void _publish() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      AnnouncementDraft(
        title: _title.text.trim(),
        details: _details.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  context.tr('Buat info baru'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  context.tr(
                      'Bagikan kabar yang bermanfaat untuk orang-orang di sekitarmu.'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _title,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 80,
                  decoration: InputDecoration(
                    labelText: context.tr('Judul'),
                    hintText: context.tr('Contoh: Jadwal kelas diperbarui'),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? context.tr('Title is required.')
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _details,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 4,
                  maxLines: 6,
                  maxLength: 500,
                  decoration: InputDecoration(
                    labelText: context.tr('Detail'),
                    hintText: context.tr('Tulis informasi selengkapnya...'),
                    alignLabelWithHint: true,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? context.tr('Details are required.')
                      : null,
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: _publish,
                  icon: const Icon(Icons.send_rounded),
                  label: Text(context.tr('Terbitkan')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
