import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/localization/app_locale_controller.dart';
import '../chat/chat_screen.dart';
import '../../core/utils/device_location.dart';
import '../../core/utils/geohash.dart';
import '../../core/widgets/request_tutoring_dialog.dart';
import '../../core/widgets/student_result_card.dart';
import '../../models/student_profile.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/chat_repository.dart';
import '../../repositories/nearby_repository.dart';
import '../../repositories/profile_repository.dart';

class NearbyScreen extends StatefulWidget {
  const NearbyScreen({this.initialQuery = '', super.key});
  final String initialQuery;

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  final _subject = TextEditingController();
  final _search = TextEditingController();
  final _university = TextEditingController();
  Future<List<NearbyStudent>>? _nearby;
  Future<List<NearbyStudent>>? _suggested;
  bool _started = false;
  bool _settingLocation = false;
  String _preference = '';

  @override
  void initState() {
    super.initState();
    _search.text = widget.initialQuery;
  }

  @override
  void dispose() {
    _subject.dispose();
    _search.dispose();
    _university.dispose();
    super.dispose();
  }

  void _find({bool aroundMe = false}) {
    setState(() {
      _started = true;
      _nearby = _findStudents(aroundMe: aroundMe);
    });
  }

  Future<List<NearbyStudent>> _findStudents({required bool aroundMe}) async {
    final repository = context.read<NearbyRepository>();
    final subject = _subject.text.trim();
    final query = _search.text.trim();
    final university = _university.text.trim();
    final preference = _preference;
    final position = aroundMe ? await DeviceLocation.currentPosition() : null;
    return repository.findNearby(
      subject: subject,
      query: query,
      university: university,
      preference: preference,
      latitude: position?.latitude,
      longitude: position?.longitude,
    );
  }

  Future<void> _setLocationSharing(String uid, bool enabled) async {
    final profileRepository = context.read<ProfileRepository>();
    setState(() => _settingLocation = true);
    try {
      var geohash = '';
      if (enabled) {
        final position = await DeviceLocation.currentPosition();
        geohash = GeoHash.encode(
          position.latitude,
          position.longitude,
          precision: 5,
        );
      }
      await profileRepository.setApproximateLocation(
        uid,
        enabled: enabled,
        geohash: geohash,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  '${context.tr('Location sharing could not be updated:')} $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _settingLocation = false);
    }
  }

  Future<void> _message(StudentProfile profile) async {
    try {
      final id =
          await context.read<ChatRepository>().startConversation(profile.uid);
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ChatThreadScreen(
              conversationId: id,
              peerId: profile.uid,
              peerName: profile.displayName,
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.tr('Discover users'))),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(context.tr('Discover profiles shared by other users.')),
              const SizedBox(height: 12),
              _locationSharingCard(),
              const SizedBox(height: 8),
              _suggestedUsersMenu(),
              const SizedBox(height: 12),
              TextField(
                  controller: _search,
                  decoration: InputDecoration(
                      labelText: context.tr('Name, topic, or field'),
                      prefixIcon: Icon(Icons.search))),
              const SizedBox(height: 10),
              TextField(
                  controller: _subject,
                  decoration: InputDecoration(
                      labelText: context.tr('Topic or expertise'),
                      prefixIcon: Icon(Icons.menu_book_outlined))),
              const SizedBox(height: 10),
              TextField(
                  controller: _university,
                  decoration: InputDecoration(
                      labelText: context.tr('Organization or institution'),
                      prefixIcon: Icon(Icons.account_balance_outlined))),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _preference,
                decoration:
                    InputDecoration(labelText: context.tr('Meeting format')),
                items: [
                  DropdownMenuItem(
                      value: '', child: Text(context.tr('Any format'))),
                  DropdownMenuItem(
                      value: 'Online', child: Text(context.tr('Online'))),
                  DropdownMenuItem(
                      value: 'In person', child: Text(context.tr('In person'))),
                  DropdownMenuItem(
                      value: 'Either', child: Text(context.tr('Either')))
                ],
                onChanged: (value) => setState(() => _preference = value ?? ''),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                  onPressed: () => _find(),
                  icon: const Icon(Icons.search),
                  label: Text(context.tr('Search profiles'))),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _find(aroundMe: true),
                icon: const Icon(Icons.my_location_outlined),
                label: Text(context.tr('Find people near me')),
              ),
              const SizedBox(height: 14),
              if (!_started)
                _StateMessage(
                    icon: Icons.explore_outlined,
                    message: context.tr(
                        'Search by name, topic, organization, or meeting format.')),
              if (_started && _nearby != null)
                FutureBuilder<List<NearbyStudent>>(
                  future: _nearby,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return _StateMessage(
                          icon: Icons.error_outline,
                          message:
                              '${context.tr('Search failed:')} ${snapshot.error}');
                    }
                    if (!snapshot.hasData) {
                      return const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator()));
                    }
                    if (snapshot.data!.isEmpty) {
                      return _StateMessage(
                          icon: Icons.person_search_outlined,
                          message: context.tr(
                              'No matching profiles. Try other filters, or ask nearby users to make their profile discoverable.'));
                    }
                    return _students(snapshot.data!);
                  },
                ),
            ],
          ),
        ),
      );

  Widget _suggestedUsersMenu() => Card(
        child: ExpansionTile(
          leading: const Icon(Icons.people_alt_outlined),
          title: Text(context.tr('Suggested profiles')),
          subtitle: Text(
              context.tr('Suggested based on profile details and interests.')),
          onExpansionChanged: (expanded) {
            if (expanded && _suggested == null) {
              setState(() {
                _suggested = context.read<NearbyRepository>().findSuggested();
              });
            }
          },
          children: [
            if (_suggested == null)
              ListTile(
                  title: Text(context.tr('Buka untuk melihat rekomendasi.')))
            else
              FutureBuilder<List<NearbyStudent>>(
                future: _suggested,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return ListTile(
                      leading: const Icon(Icons.error_outline),
                      title: Text(context.tr('Rekomendasi gagal dimuat')),
                      subtitle: Text('${snapshot.error}'),
                    );
                  }
                  if (!snapshot.hasData) {
                    return ListTile(
                      title: Text(context.tr('Memuat rekomendasi...')),
                    );
                  }
                  if (snapshot.data!.isEmpty) {
                    return ListTile(
                      title: Text(context.tr('No profiles to recommend yet.')),
                      subtitle: Text(
                        context.tr(
                            'Ask people to make their profiles discoverable from Profile settings.'),
                      ),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.all(12),
                    child: _students(snapshot.data!),
                  );
                },
              ),
          ],
        ),
      );

  Widget _locationSharingCard() {
    final uid = context.read<AuthRepository>().currentUser!.uid;
    return StreamBuilder<StudentProfile?>(
      stream: context.read<ProfileRepository>().watchProfile(uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Card(
            child: ListTile(
              leading: const Icon(Icons.location_off_outlined),
              title: Text(context.tr('Approximate location unavailable')),
              subtitle: Text('${snapshot.error}'),
            ),
          );
        }
        if (!snapshot.hasData) {
          return Card(
            child: ListTile(
              leading: Icon(Icons.location_on_outlined),
              title: Text(context.tr('Loading location settings…')),
            ),
          );
        }
        return Card(
          child: SwitchListTile.adaptive(
            secondary: const Icon(Icons.location_on_outlined),
            title: Text(context.tr('Show my profile and approximate location')),
            subtitle: Text(context.tr(
              'Other users can find your profile. Only an approximate area (about 5 km) is shared, never exact coordinates.',
            )),
            value: snapshot.data?.locationSharingEnabled ?? false,
            onChanged: _settingLocation
                ? null
                : (enabled) => _setLocationSharing(uid, enabled),
          ),
        );
      },
    );
  }

  Widget _students(List<NearbyStudent> students) => Column(
        children: [
          for (final item in students)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: StudentResultCard(
                profile: item.profile,
                distanceKm: item.distanceKm,
                onMessage: () => _message(item.profile),
                onRequest: () =>
                    showTutoringRequestDialog(context, item.profile),
              ),
            ),
        ],
      );
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({required this.icon, required this.message});
  final IconData icon;
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 10),
        child: Column(children: [
          Icon(icon, size: 34),
          const SizedBox(height: 10),
          Text(message, textAlign: TextAlign.center)
        ]),
      );
}
