import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/main_scaffold.dart';
import '../../models/tutoring_request.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/profile_repository.dart';
import '../../repositories/request_repository.dart';

class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context) => MainScaffold(
        title: 'Session requests',
        selectedIndex: 3,
        body: StreamBuilder<List<TutoringRequest>>(
          stream: context.read<RequestRepository>().watchRequests(),
          builder: (context, snapshot) {
            if (snapshot.hasError)
              return Center(
                  child: Text('Could not load requests: ${snapshot.error}'));
            if (!snapshot.hasData)
              return const Center(child: CircularProgressIndicator());
            if (snapshot.data!.isEmpty)
              return const Center(child: Text('No session requests yet.'));
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: snapshot.data!.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) =>
                  _RequestCard(request: snapshot.data![index]),
            );
          },
        ),
      );
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request});
  final TutoringRequest request;

  Future<void> _status(BuildContext context, String status) async {
    try {
      await context.read<RequestRepository>().updateStatus(request, status);
    } catch (error) {
      if (context.mounted)
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not update request: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthRepository>().currentUser!.uid;
    final incoming = request.tutorId == uid;
    final otherUid = incoming ? request.requesterId : request.tutorId;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FutureBuilder(
            future:
                context.read<ProfileRepository>().getPublicProfile(otherUid),
            builder: (context, snapshot) => Text(
              '${incoming ? 'From' : 'To'} ${snapshot.data?.displayName ?? 'user'}',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 6),
          Text('${request.subject} · ${request.sessionFormat}'),
          Text('Preferred: ${request.preferredTime}'),
          const SizedBox(height: 8),
          Chip(label: Text(request.status.toUpperCase())),
          if (request.status == 'pending')
            Wrap(spacing: 8, children: [
              if (incoming) ...[
                FilledButton(
                    onPressed: () => _status(context, 'accepted'),
                    child: const Text('Accept')),
                OutlinedButton(
                    onPressed: () => _status(context, 'rejected'),
                    child: const Text('Decline')),
              ] else
                OutlinedButton(
                    onPressed: () => _status(context, 'cancelled'),
                    child: const Text('Cancel request')),
            ]),
          if (request.status == 'accepted' && incoming)
            TextButton(
                onPressed: () => _status(context, 'completed'),
                child: const Text('Mark completed')),
        ]),
      ),
    );
  }
}
