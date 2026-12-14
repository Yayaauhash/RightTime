import 'package:flutter/material.dart';

import '../localization/app_locale_controller.dart';
import '../../models/student_profile.dart';

class StudentResultCard extends StatelessWidget {
  const StudentResultCard({
    required this.profile,
    this.distanceKm,
    required this.onMessage,
    required this.onRequest,
    super.key,
  });

  final StudentProfile profile;
  final double? distanceKm;
  final VoidCallback onMessage;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                CircleAvatar(
                  backgroundImage: profile.photoUrl.isEmpty
                      ? null
                      : NetworkImage(profile.photoUrl),
                  child: profile.photoUrl.isEmpty
                      ? Text(profile.displayName.isEmpty
                          ? '?'
                          : profile.displayName[0].toUpperCase())
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.profileDisplayName(profile.displayName),
                            style: Theme.of(context).textTheme.titleMedium),
                        Text(
                            [
                              if (profile.occupation == 'other' &&
                                  profile.customOccupation.isNotEmpty)
                                profile.customOccupation
                              else
                                context.tr(switch (profile.occupation) {
                                  'lecturer' => 'Dosen',
                                  'teacher' => 'Guru',
                                  'tutor' => 'Tutor',
                                  'campus_staff' => 'Staf kampus',
                                  'other' => 'Lainnya',
                                  'student' => 'Pengguna',
                                  _ => 'Pengguna',
                                }),
                              profile.major,
                              profile.university,
                            ].where((value) => value.isNotEmpty).join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ]),
                ),
                if (distanceKm != null)
                  Text('~${distanceKm!.toStringAsFixed(1)} km',
                      style: Theme.of(context).textTheme.labelMedium),
              ]),
              if (profile.uid.startsWith('sample_')) ...[
                const SizedBox(height: 8),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Chip(label: Text(context.tr('Example profile')))),
              ],
              if (profile.subjectsToTeach.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                    '${context.tr('Topics shared:')} ${profile.subjectsToTeach.join(', ')}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ],
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onMessage,
                    icon: const Icon(Icons.chat_outlined),
                    label: Text(context.tr('Contact')),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onRequest,
                    icon: const Icon(Icons.event_available_outlined),
                    label: Text(context.tr('Request session')),
                  ),
                ),
              ]),
            ],
          ),
        ),
      );
}
