import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../localization/app_locale_controller.dart';
import '../../models/student_profile.dart';
import '../../repositories/request_repository.dart';

Future<void> showTutoringRequestDialog(
  BuildContext context,
  StudentProfile tutor,
) async {
  final subject = TextEditingController(
    text: tutor.subjectsToTeach.isEmpty ? '' : tutor.subjectsToTeach.first,
  );
  final preferredTime = TextEditingController();
  var sessionFormat = 'Online';
  final result = await showDialog<(String, String, String)>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => AlertDialog(
        title: Text(
            '${dialogContext.tr('Request a session with')} ${tutor.displayName}'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: subject,
            maxLength: 100,
            decoration: InputDecoration(labelText: dialogContext.tr('Topic')),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: preferredTime,
            maxLength: 200,
            decoration: InputDecoration(
              labelText: dialogContext.tr('Preferred time'),
              hintText: dialogContext.tr('e.g. Tue afternoon'),
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: sessionFormat,
            decoration:
                InputDecoration(labelText: dialogContext.tr('Meeting format')),
            items: [
              DropdownMenuItem(
                  value: 'Online', child: Text(dialogContext.tr('Online'))),
              DropdownMenuItem(
                  value: 'In person',
                  child: Text(dialogContext.tr('In person'))),
            ],
            onChanged: (value) => setDialogState(
              () => sessionFormat = value ?? 'Online',
            ),
          ),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(dialogContext.tr('Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              (subject.text, preferredTime.text, sessionFormat),
            ),
            child: Text(dialogContext.tr('Send request')),
          ),
        ],
      ),
    ),
  );
  subject.dispose();
  preferredTime.dispose();
  if (result == null || !context.mounted) return;

  try {
    await context.read<RequestRepository>().create(
          tutorId: tutor.uid,
          subject: result.$1,
          preferredTime: result.$2,
          sessionFormat: result.$3,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Session request sent.'))),
      );
    }
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$error')),
      );
    }
  }
}
