import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/localization/app_locale_controller.dart';
import '../../models/student_profile.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/profile_repository.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _university = TextEditingController();
  final _major = TextEditingController();
  final _year = TextEditingController();
  final _bio = TextEditingController();
  final _teach = TextEditingController();
  final _learn = TextEditingController();
  final _photo = TextEditingController();
  final _customOccupation = TextEditingController();
  bool _locationEnabled = false;
  bool _locationSharingEnabled = false;
  String _locationGeohash = '';
  String _preference = 'Online';
  String _occupation = 'student';
  bool _saving = false;
  bool _loaded = false;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _university,
      _major,
      _year,
      _bio,
      _teach,
      _learn,
      _photo,
      _customOccupation
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _load(StudentProfile? profile) {
    if (_loaded || profile == null) return;
    _name.text = context.profileDisplayName(profile.displayName);
    _university.text = profile.university;
    _major.text = profile.major;
    _year.text = profile.academicYear;
    _bio.text = profile.bio;
    _teach.text = profile.subjectsToTeach.join(', ');
    _learn.text = profile.subjectsToLearn.join(', ');
    _photo.text = profile.photoUrl;
    _occupation = const {
      'student',
      'lecturer',
      'teacher',
      'tutor',
      'campus_staff',
      'other',
    }.contains(profile.occupation)
        ? profile.occupation
        : 'student';
    _customOccupation.text = profile.customOccupation;
    _locationEnabled = profile.locationEnabled;
    _locationSharingEnabled = profile.locationSharingEnabled;
    _locationGeohash = profile.locationGeohash;
    _preference = profile.tutoringPreference;
    _loaded = true;
  }

  List<String> _split(String value) => value
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toSet()
      .toList();

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? context.tr('This field is required.')
      : null;

  Future<void> _save(StudentProfile current) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final profile = StudentProfile(
        uid: current.uid,
        email: current.email,
        displayName: _name.text,
        university: _university.text,
        major: _major.text,
        academicYear: _year.text,
        occupation: _occupation,
        customOccupation:
            _occupation == 'other' ? _customOccupation.text.trim() : '',
        bio: _bio.text,
        photoUrl: _photo.text,
        subjectsToTeach: _split(_teach.text),
        subjectsToLearn: _split(_learn.text),
        tutoringPreference: _preference,
        locationEnabled: _locationEnabled,
        locationSharingEnabled: _locationSharingEnabled,
        locationGeohash: _locationGeohash,
      );
      final repository = context.read<ProfileRepository>();
      await repository.saveProfile(profile);
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('${context.tr('Could not save profile:')} $error')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authUser = context.read<AuthRepository>().currentUser!;
    final uid = authUser.uid;
    return StreamBuilder<StudentProfile?>(
      stream: context.read<ProfileRepository>().watchProfile(uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
              body: Center(
                  child: Text(
                      '${context.tr('Profile unavailable:')} ${snapshot.error}')));
        }
        if (!snapshot.hasData) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        final shortId = uid.length <= 6 ? uid : uid.substring(0, 6);
        final profile = snapshot.data ??
            StudentProfile(
              uid: uid,
              displayName: 'Pengguna #$shortId',
              email: authUser.email,
              locationEnabled: true,
            );
        _load(snapshot.data ?? profile);
        return Scaffold(
          appBar: AppBar(title: Text(context.tr('Profil pribadi'))),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  TextFormField(
                      controller: _name,
                      decoration: InputDecoration(
                          labelText: context.tr('Nama tampilan')),
                      validator: _required),
                  const SizedBox(height: 12),
                  TextFormField(
                      controller: _university,
                      decoration: InputDecoration(
                          labelText: context.tr('Organization or institution')),
                      validator: _required),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _occupation,
                    decoration:
                        InputDecoration(labelText: context.tr('Occupation')),
                    items: [
                      DropdownMenuItem(
                          value: 'student',
                          child: Text(context.tr('Mahasiswa'))),
                      DropdownMenuItem(
                          value: 'lecturer', child: Text(context.tr('Dosen'))),
                      DropdownMenuItem(
                          value: 'teacher', child: Text(context.tr('Guru'))),
                      DropdownMenuItem(
                          value: 'tutor', child: Text(context.tr('Tutor'))),
                      DropdownMenuItem(
                          value: 'campus_staff',
                          child: Text(context.tr('Staf kampus'))),
                      DropdownMenuItem(
                          value: 'other', child: Text(context.tr('Lainnya'))),
                    ],
                    onChanged: (value) =>
                        setState(() => _occupation = value ?? 'student'),
                  ),
                  if (_occupation == 'other') ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _customOccupation,
                      maxLength: 60,
                      decoration: InputDecoration(
                          labelText: context.tr('Masukkan pekerjaan')),
                      validator: _required,
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextFormField(
                      controller: _major,
                      decoration: InputDecoration(
                          labelText: context.tr('Area of interest'))),
                  const SizedBox(height: 12),
                  TextFormField(
                      controller: _year,
                      decoration: InputDecoration(
                          labelText: context.tr('Level or experience'))),
                  const SizedBox(height: 12),
                  TextFormField(
                      controller: _bio,
                      maxLines: 3,
                      maxLength: 300,
                      decoration:
                          InputDecoration(labelText: context.tr('Short bio'))),
                  const SizedBox(height: 12),
                  TextFormField(
                      controller: _teach,
                      decoration: InputDecoration(
                          labelText: context.tr('Topics you can share'),
                          helperText:
                              context.tr('Separate topics with commas'))),
                  const SizedBox(height: 12),
                  TextFormField(
                      controller: _learn,
                      decoration: InputDecoration(
                          labelText: context.tr('Topics you are interested in'),
                          helperText:
                              context.tr('Separate topics with commas'))),
                  const SizedBox(height: 12),
                  TextFormField(
                      controller: _photo,
                      keyboardType: TextInputType.url,
                      decoration: InputDecoration(
                          labelText:
                              context.tr('Profile photo URL (optional)'))),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.email_outlined),
                    title: Text(context.tr('Account email')),
                    subtitle: Text(
                      authUser.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(context.tr(
                    'Your email is private and is not shown to other users.',
                  )),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _preference,
                    decoration: InputDecoration(
                        labelText: context.tr('Meeting preference')),
                    items: [
                      DropdownMenuItem(
                          value: 'Online', child: Text(context.tr('Online'))),
                      DropdownMenuItem(
                          value: 'In person',
                          child: Text(context.tr('In person'))),
                      DropdownMenuItem(
                          value: 'Either', child: Text(context.tr('Either')))
                    ],
                    onChanged: (value) =>
                        setState(() => _preference = value ?? 'Online'),
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.tr('Show my profile to other users')),
                    subtitle: Text(context
                        .tr('Allow signed-in users to find your profile.')),
                    value: _locationEnabled,
                    onChanged: (value) =>
                        setState(() => _locationEnabled = value),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _saving ? null : () => _save(profile),
                    icon: _saving
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.save_outlined),
                    label: Text(_saving
                        ? context.tr('Menyimpan…')
                        : context.tr('Simpan profil')),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
