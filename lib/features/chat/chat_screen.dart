import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';

import '../../core/localization/app_locale_controller.dart';
import '../../models/chat_message.dart';
import '../../models/chat_conversation.dart';
import '../../models/student_profile.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/chat_repository.dart';
import '../../repositories/chat_media_repository.dart';
import '../../repositories/profile_repository.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    this.chatRepository,
    this.profileRepository,
    super.key,
  });

  final ChatRepository? chatRepository;
  final ProfileRepository? profileRepository;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  int _section = 0;

  ChatRepository _chatRepository(BuildContext context) =>
      widget.chatRepository ?? context.read<ChatRepository>();

  ProfileRepository _profileRepository(BuildContext context) =>
      widget.profileRepository ?? context.read<ProfileRepository>();

  Future<void> _showCreateGroup(BuildContext context) async {
    final repository = _chatRepository(context);
    final profiles = _profileRepository(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CreateGroupSheet(
        chatRepository: repository,
        profileRepository: profiles,
      ),
    );
  }

  Future<void> _showStudentSearch(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (_) => _FindStudentSheet(
        chatRepository: _chatRepository(context),
        profileRepository: _profileRepository(context),
      ),
    );
  }

  Future<void> _joinGroup(
    BuildContext context,
    ({String id, String name, String description}) group,
  ) async {
    try {
      final conversationId =
          await _chatRepository(context).joinAvailableGroup(group.id);
      if (!context.mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ChatThreadScreen(
            conversationId: conversationId,
            peerId: '',
            peerName: context.tr(group.name),
          ),
        ),
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<ChatConversation>>(
        stream: _chatRepository(context).watchConversations(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                    '${context.tr('Gagal memuat chat:')} ${snapshot.error}',
                    textAlign: TextAlign.center),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final conversations = snapshot.data!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.tr('Temukan grup atau mulai percakapan'),
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: () => _showCreateGroup(context),
                      icon: const Icon(Icons.group_add_outlined),
                      label: Text(context.tr('Buat')),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  children: [
                    _sectionChip('Grup tersedia', 0),
                    _sectionChip('Grup saya', 1),
                    _sectionChip('Pribadi', 2),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: switch (_section) {
                  0 => _buildAvailableGroups(context, conversations),
                  1 => _buildConversationList(
                      conversations
                          .where((conversation) => conversation.type == 'group')
                          .toList(),
                      context.tr(
                          'Belum bergabung dengan grup. Pilih grup di Grup tersedia.'),
                      context,
                    ),
                  _ => _buildDirectMessages(context, conversations),
                },
              ),
            ],
          );
        },
      );

  Widget _sectionChip(String label, int section) => ChoiceChip(
        label: Text(context.tr(label)),
        selected: _section == section,
        onSelected: (_) => setState(() => _section = section),
        showCheckmark: false,
        selectedColor: Theme.of(context).colorScheme.primary,
        labelStyle: TextStyle(
          color: _section == section
              ? Theme.of(context).colorScheme.onPrimary
              : Theme.of(context).colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      );

  Widget _buildAvailableGroups(
    BuildContext context,
    List<ChatConversation> conversations,
  ) {
    final currentUid = context.read<AuthRepository>().currentUser?.uid ?? '';
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: ChatRepository.availableGroups.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final group = ChatRepository.availableGroups[index];
        final matching = conversations.where((item) => item.id == group.id);
        final conversation = matching.isEmpty ? null : matching.first;
        final joined =
            conversation?.participantIds.contains(currentUid) ?? false;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  child: const Icon(Icons.groups_rounded),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr(group.name),
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(context.tr(group.description)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => joined
                      ? Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ChatThreadScreen(
                              conversationId: group.id,
                              peerId: '',
                              peerName: context.tr(group.name),
                            ),
                          ),
                        )
                      : _joinGroup(context, group),
                  child: Text(context.tr(joined ? 'Buka' : 'Gabung')),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildConversationList(
    List<ChatConversation> conversations,
    String emptyMessage,
    BuildContext context,
  ) {
    if (conversations.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(context.tr(emptyMessage), textAlign: TextAlign.center),
        ),
      );
    }
    final currentUid = context.read<AuthRepository>().currentUser?.uid ?? '';
    final profiles = _profileRepository(context);
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 28),
      itemCount: conversations.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final conversation = conversations[index];
        final isGroup = conversation.type == 'group';
        final peer = isGroup
            ? ''
            : conversation.participantIds
                .firstWhere((id) => id != currentUid, orElse: () => '');
        if (isGroup) {
          return _ConversationTile(
            title: conversation.name.isEmpty
                ? context.tr('Grup informasi')
                : context.tr(conversation.name),
            subtitle: conversation.lastMessage.isEmpty
                ? context.tr('Mulai diskusi grup')
                : context.tr(conversation.lastMessage),
            icon: Icons.groups_rounded,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ChatThreadScreen(
                  conversationId: conversation.id,
                  peerId: '',
                  peerName: context.tr(conversation.name),
                ),
              ),
            ),
          );
        }
        return FutureBuilder<StudentProfile?>(
          future: profiles.getPublicProfile(peer),
          builder: (context, profileSnapshot) {
            final name = context.profileDisplayName(
                profileSnapshot.data?.displayName ?? context.tr('User'));
            return _ConversationTile(
              title: name,
              subtitle: conversation.lastMessage.isEmpty
                  ? context.tr('Mulai percakapan')
                  : context.tr(conversation.lastMessage),
              icon: Icons.person_outline_rounded,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ChatThreadScreen(
                    conversationId: conversation.id,
                    peerId: peer,
                    peerName: name,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDirectMessages(
    BuildContext context,
    List<ChatConversation> conversations,
  ) {
    final directConversations = conversations
        .where((conversation) => conversation.type != 'group')
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: OutlinedButton.icon(
            onPressed: () => _showStudentSearch(context),
            icon: const Icon(Icons.person_search_outlined),
            label: Text(context.tr('Find a user for a private chat')),
          ),
        ),
        Expanded(
          child: _buildConversationList(
            directConversations,
            context
                .tr('No direct chats yet. Search for a user to get started.'),
            context,
          ),
        ),
      ],
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: colorScheme.primaryContainer,
                foregroundColor: colorScheme.onPrimaryContainer,
                child: Icon(icon),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _FindStudentSheet extends StatefulWidget {
  const _FindStudentSheet({
    required this.chatRepository,
    required this.profileRepository,
  });

  final ChatRepository chatRepository;
  final ProfileRepository profileRepository;

  @override
  State<_FindStudentSheet> createState() => _FindStudentSheetState();
}

class _FindStudentSheetState extends State<_FindStudentSheet> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _startChat(StudentProfile profile) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final conversationId =
          await widget.chatRepository.startConversation(profile.uid);
      if (!mounted) return;
      navigator.pop();
      navigator.push(
        MaterialPageRoute(
          builder: (_) => ChatThreadScreen(
            conversationId: conversationId,
            peerId: profile.uid,
            peerName: context.profileDisplayName(profile.displayName),
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = context.read<AuthRepository>().currentUser?.uid ?? '';
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 620),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr('Mulai chat pribadi'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: context.tr('Search users'),
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: StreamBuilder<List<StudentProfile>>(
                stream: widget.profileRepository.searchDirectory(_search.text),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                          '${context.tr('Could not search users:')} ${snapshot.error}',
                          textAlign: TextAlign.center),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final students = snapshot.data!
                      .where((student) => student.uid != currentUid)
                      .toList();
                  if (students.isEmpty) {
                    return Center(
                      child: Text(
                        context.tr('Tidak ada profil publik yang cocok.'),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final student = students[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              Theme.of(context).colorScheme.primaryContainer,
                          foregroundColor:
                              Theme.of(context).colorScheme.onPrimaryContainer,
                          child: const Icon(Icons.person_outline_rounded),
                        ),
                        title: Text(context.profileDisplayName(
                            student.displayName.isEmpty
                                ? context.tr('User')
                                : student.displayName)),
                        subtitle: Text(
                          [
                            if (student.major.isNotEmpty) student.major,
                            if (student.university.isNotEmpty)
                              student.university,
                          ].join(' • '),
                        ),
                        trailing: const Icon(Icons.chat_bubble_outline_rounded),
                        onTap: () => _startChat(student),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateGroupSheet extends StatefulWidget {
  const _CreateGroupSheet({
    required this.chatRepository,
    required this.profileRepository,
  });

  final ChatRepository chatRepository;
  final ProfileRepository profileRepository;

  @override
  State<_CreateGroupSheet> createState() => _CreateGroupSheetState();
}

class _CreateGroupSheetState extends State<_CreateGroupSheet> {
  final _name = TextEditingController();
  final _search = TextEditingController();
  final Set<String> _selectedIds = {};
  bool _creating = false;

  @override
  void dispose() {
    _name.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_creating) return;
    setState(() => _creating = true);
    try {
      await widget.chatRepository.createGroup(
        name: _name.text,
        memberIds: _selectedIds.toList(),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$error')),
        );
      }
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = context.read<AuthRepository>().currentUser?.uid ?? '';
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 620),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr('Buat grup informasi'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _name,
              decoration: InputDecoration(
                labelText: context.tr('Nama grup'),
                hintText: context.tr('Contoh: Persiapan UAS'),
                prefixIcon: Icon(Icons.group_outlined),
              ),
              maxLength: 60,
            ),
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: context.tr('Search users'),
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 10),
            Flexible(
              child: StreamBuilder<List<StudentProfile>>(
                stream: widget.profileRepository.searchDirectory(_search.text),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Text(
                        '${context.tr('Gagal mencari anggota:')} ${snapshot.error}');
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final profiles = snapshot.data!
                      .where((profile) => profile.uid != currentUid)
                      .toList();
                  if (profiles.isEmpty) {
                    return Center(
                      child: Text(context.tr('No users found.'),
                          textAlign: TextAlign.center),
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    itemCount: profiles.length,
                    itemBuilder: (context, index) {
                      final profile = profiles[index];
                      final selected = _selectedIds.contains(profile.uid);
                      return CheckboxListTile(
                        value: selected,
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        title: Text(context.profileDisplayName(
                            profile.displayName.isEmpty
                                ? context.tr('User')
                                : profile.displayName)),
                        subtitle: Text(
                          [
                            if (profile.major.isNotEmpty) profile.major,
                            if (profile.university.isNotEmpty)
                              profile.university,
                          ].join(' - ').isEmpty
                              ? context.tr('Anggota grup')
                              : [
                                  if (profile.major.isNotEmpty) profile.major,
                                  if (profile.university.isNotEmpty)
                                    profile.university,
                                ].join(' - '),
                        ),
                        onChanged: (value) => setState(() {
                          if (value == true) {
                            _selectedIds.add(profile.uid);
                          } else {
                            _selectedIds.remove(profile.uid);
                          }
                        }),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _creating ? null : _create,
              child: Text(_creating
                  ? context.tr('Membuat grup...')
                  : '${context.tr('Buat grup')} (${_selectedIds.length + 1})'),
            ),
          ],
        ),
      ),
    );
  }
}

class ChatThreadScreen extends StatefulWidget {
  const ChatThreadScreen(
      {required this.conversationId,
      required this.peerId,
      required this.peerName,
      super.key});
  final String conversationId;
  final String peerId;
  final String peerName;

  @override
  State<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends State<ChatThreadScreen> {
  final _text = TextEditingController();
  final _imagePicker = ImagePicker();
  AudioRecorder? _audioRecorder;
  AudioPlayer? _audioPlayer;
  Uint8List? _photoDraft;
  String? _audioDraftPath;
  bool _sending = false;
  bool _sendingMedia = false;
  bool _recording = false;
  bool _mediaBusy = false;

  AudioRecorder get _recorder => _audioRecorder ??= AudioRecorder();
  AudioPlayer get _player => _audioPlayer ??= AudioPlayer();

  @override
  void dispose() {
    _text.dispose();
    final recorder = _audioRecorder;
    final player = _audioPlayer;
    if (recorder != null) unawaited(recorder.dispose());
    if (player != null) unawaited(player.dispose());
    super.dispose();
  }

  Future<void> _showPhotoOptions() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(sheetContext.tr('Take a photo')),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(sheetContext.tr('Choose from gallery')),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    try {
      final photo = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (photo == null) return;
      final bytes = await photo.readAsBytes();
      if (bytes.length > ChatMediaRepository.maxFileSizeBytes) {
        if (mounted) {
          _showMediaMessage(context.tr('Media must be 3 MB or smaller.'));
        }
        return;
      }
      if (mounted) setState(() => _photoDraft = bytes);
    } catch (error) {
      if (mounted) {
        _showMediaError(context.tr('Could not open photo:'), error);
      }
    }
  }

  Future<void> _toggleRecording() async {
    if (_mediaBusy) return;
    if (_recording) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    setState(() => _mediaBusy = true);
    try {
      if (!await _recorder.hasPermission()) {
        if (mounted) {
          _showMediaMessage(context.tr('Microphone permission was denied.'));
        }
        return;
      }
      final directory = await getTemporaryDirectory();
      final path =
          '${directory.path}/righttime_voice_${DateTime.now().microsecondsSinceEpoch}.m4a';
      final player = _audioPlayer;
      if (player != null) await player.pause();
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 64000,
          sampleRate: 24000,
          numChannels: 1,
        ),
        path: path,
      );
      if (!mounted) {
        await _recorder.cancel();
        return;
      }
      setState(() => _recording = true);
    } catch (error) {
      if (mounted) {
        _showMediaError(context.tr('Could not start recording:'), error);
      }
    } finally {
      if (mounted) setState(() => _mediaBusy = false);
    }
  }

  Future<void> _stopRecording() async {
    setState(() => _mediaBusy = true);
    var stopped = false;
    try {
      final path = await _recorder.stop();
      stopped = true;
      if (path == null) throw StateError('No audio file was created.');
      await _player.setFilePath(path);
      if (mounted) setState(() => _audioDraftPath = path);
    } catch (error) {
      if (!stopped) {
        try {
          await _recorder.cancel();
        } catch (cancelError) {
          if (mounted) {
            _showMediaError(
                context.tr('Could not stop recording:'), cancelError);
          }
        }
      }
      if (mounted) {
        _showMediaError(context.tr('Could not finish recording:'), error);
      }
    } finally {
      if (mounted) {
        setState(() {
          _recording = false;
          _mediaBusy = false;
        });
      }
    }
  }

  Future<void> _togglePlayback() async {
    try {
      final player = _player;
      final state = player.playerState;
      if (state.playing) {
        await player.pause();
      } else {
        if (state.processingState == ProcessingState.completed) {
          await player.seek(Duration.zero);
        }
        await player.play();
      }
    } catch (error) {
      if (mounted) {
        _showMediaError(context.tr('Could not play voice recording:'), error);
      }
    }
  }

  Future<void> _sendPhoto() async {
    final photo = _photoDraft;
    if (photo == null) return;
    await _sendMedia(type: 'image', loadBytes: () async => photo);
  }

  Future<void> _sendAudio() async {
    final path = _audioDraftPath;
    if (path == null) return;
    await _sendMedia(
      type: 'audio',
      loadBytes: () => XFile(path).readAsBytes(),
    );
  }

  Future<void> _removeAudioDraft() async {
    try {
      await _audioPlayer?.stop();
      if (mounted) setState(() => _audioDraftPath = null);
    } catch (error) {
      if (mounted) {
        _showMediaError(context.tr('Could not remove voice recording:'), error);
      }
    }
  }

  Future<void> _sendMedia({
    required String type,
    required Future<Uint8List> Function() loadBytes,
  }) async {
    if (_sendingMedia) return;
    final mediaRepository = context.read<ChatMediaRepository?>();
    if (mediaRepository == null) {
      _showMediaMessage(
        context.tr('Media service is not configured for sending.'),
      );
      return;
    }
    final chatRepository = context.read<ChatRepository>();
    setState(() => _sendingMedia = true);
    String? uploadedPath;
    try {
      if (type == 'audio' && _audioPlayer != null) {
        await _audioPlayer!.stop();
      }
      final bytes = await loadBytes();
      if (bytes.length > ChatMediaRepository.maxFileSizeBytes) {
        if (mounted) {
          _showMediaMessage(context.tr('Media must be 3 MB or smaller.'));
        }
        return;
      }
      uploadedPath = await mediaRepository.uploadChatMedia(
        conversationId: widget.conversationId,
        type: type,
        bytes: bytes,
      );
      await chatRepository.sendMediaMessage(
        conversationId: widget.conversationId,
        type: type,
        storagePath: uploadedPath,
      );
      if (!mounted) return;
      setState(() {
        if (type == 'image') {
          _photoDraft = null;
        } else {
          _audioDraftPath = null;
        }
      });
      _showMediaMessage(context.tr('Media sent.'));
    } catch (error) {
      Object reportedError = error;
      if (uploadedPath != null) {
        try {
          await mediaRepository.deleteUploadedMedia(
            conversationId: widget.conversationId,
            path: uploadedPath,
          );
        } catch (cleanupError) {
          reportedError = StateError(
            '$error; uploaded media cleanup failed: $cleanupError',
          );
        }
      }
      if (mounted) {
        _showMediaError(context.tr('Could not send media:'), reportedError);
      }
    } finally {
      if (mounted) setState(() => _sendingMedia = false);
    }
  }

  void _showMediaMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showMediaError(String prefix, Object error) {
    _showMediaMessage('$prefix $error');
  }

  Widget _buildMediaDraft() {
    final photo = _photoDraft;
    final audioPath = _audioDraftPath;
    if (photo == null && audioPath == null) return const SizedBox.shrink();
    final mediaConfigured = context.read<ChatMediaRepository?>() != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr(mediaConfigured
                ? 'Tap send to share this media in the conversation.'
                : 'Media service is not configured for sending.')),
            if (photo != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Stack(
                    alignment: Alignment.topRight,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          photo,
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: context.tr('Remove photo preview'),
                        onPressed: _sendingMedia
                            ? null
                            : () => setState(() => _photoDraft = null),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  FilledButton.icon(
                    onPressed:
                        mediaConfigured && !_sendingMedia ? _sendPhoto : null,
                    icon: _sendingMedia
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_outlined),
                    label: Text(context.tr('Send photo')),
                  ),
                ],
              ),
            if (audioPath != null)
              Row(
                children: [
                  StreamBuilder<PlayerState>(
                    stream: _player.playerStateStream,
                    builder: (context, snapshot) {
                      final playing = snapshot.data?.playing ?? false;
                      return IconButton(
                        tooltip: context.tr(playing
                            ? 'Pause voice recording'
                            : 'Play voice recording'),
                        onPressed: _togglePlayback,
                        icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                      );
                    },
                  ),
                  Expanded(child: Text(context.tr('Voice recording preview'))),
                  IconButton(
                    tooltip: context.tr('Remove voice recording'),
                    onPressed: _sendingMedia ? null : _removeAudioDraft,
                    icon: const Icon(Icons.close),
                  ),
                  IconButton.filledTonal(
                    tooltip: context.tr('Send voice recording'),
                    onPressed:
                        mediaConfigured && !_sendingMedia ? _sendAudio : null,
                    icon: _sendingMedia
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_outlined),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _send() async {
    if (_sending || _text.text.trim().isEmpty) return;
    final value = _text.text;
    _text.clear();
    setState(() => _sending = true);
    try {
      await context
          .read<ChatRepository>()
          .sendMessage(widget.conversationId, value);
    } catch (error) {
      _text.text = value;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('${context.tr('Message was not sent:')} $error')));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthRepository>().currentUser!.uid;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr(widget.peerName))),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: context
                  .read<ChatRepository>()
                  .watchMessages(widget.conversationId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                      child: Text(
                          '${context.tr('Could not load messages:')} ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.data!.isEmpty) {
                  return Center(
                      child: Text(context
                          .tr('Say hello and start learning together.')));
                }
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final message = snapshot.data![index];
                    final mine = message.senderId == uid;
                    return Align(
                      alignment:
                          mine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                            maxWidth: MediaQuery.sizeOf(context).width * 0.78),
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: mine
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: message.type == 'text'
                            ? Text(
                                message.text,
                                style: TextStyle(
                                  color: mine
                                      ? Theme.of(context).colorScheme.onPrimary
                                      : Theme.of(context).colorScheme.onSurface,
                                ),
                              )
                            : _ChatMediaBubble(
                                message: message,
                                conversationId: widget.conversationId,
                                mediaRepository:
                                    context.read<ChatMediaRepository?>(),
                                key: ValueKey(message.id),
                              ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildMediaDraft(),
                Row(children: [
                  IconButton(
                    tooltip: context.tr('Add a photo'),
                    onPressed:
                        _mediaBusy || _sendingMedia ? null : _showPhotoOptions,
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                  ),
                  IconButton(
                    tooltip: context
                        .tr(_recording ? 'Stop recording' : 'Record voice'),
                    onPressed: _mediaBusy || _sending || _sendingMedia
                        ? null
                        : _toggleRecording,
                    icon: Icon(_recording ? Icons.stop : Icons.mic_none),
                  ),
                  Expanded(
                      child: TextField(
                          controller: _text,
                          textCapitalization: TextCapitalization.sentences,
                          minLines: 1,
                          maxLines: 4,
                          maxLength: 4000,
                          decoration: InputDecoration(
                              hintText: context.tr('Write a message'),
                              counterText: ''))),
                  const SizedBox(width: 8),
                  IconButton.filled(
                      tooltip: context.tr('Send message'),
                      onPressed: _sending || _sendingMedia ? null : _send,
                      icon: const Icon(Icons.send_outlined)),
                ]),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _ChatMediaBubble extends StatefulWidget {
  const _ChatMediaBubble({
    required this.message,
    required this.conversationId,
    required this.mediaRepository,
    super.key,
  });

  final ChatMessage message;
  final String conversationId;
  final ChatMediaRepository? mediaRepository;

  @override
  State<_ChatMediaBubble> createState() => _ChatMediaBubbleState();
}

class _ChatMediaBubbleState extends State<_ChatMediaBubble> {
  late final Future<Uri>? _signedUrl;

  @override
  void initState() {
    super.initState();
    final path = widget.message.mediaPath;
    final repository = widget.mediaRepository;
    _signedUrl = path == null || repository == null
        ? null
        : repository.createSignedUrl(
            conversationId: widget.conversationId,
            path: path,
          );
  }

  @override
  Widget build(BuildContext context) {
    final signedUrl = _signedUrl;
    if (signedUrl == null) {
      return Text(context.tr('Media service is not configured.'));
    }
    return FutureBuilder<Uri>(
      future: signedUrl,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(
            '${context.tr('Could not load media:')} ${snapshot.error}',
          );
        }
        if (!snapshot.hasData) {
          return const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(),
          );
        }
        final url = snapshot.data!.toString();
        if (widget.message.type == 'image') {
          return ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              url,
              width: 240,
              height: 240,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Text(
                context.tr('Could not load media.'),
              ),
            ),
          );
        }
        if (widget.message.type == 'audio') {
          return _RemoteAudioPlayer(
            key: ValueKey(url),
            url: url,
          );
        }
        return Text(context.tr('Unsupported media message.'));
      },
    );
  }
}

class _RemoteAudioPlayer extends StatefulWidget {
  const _RemoteAudioPlayer({required this.url, super.key});

  final String url;

  @override
  State<_RemoteAudioPlayer> createState() => _RemoteAudioPlayerState();
}

class _RemoteAudioPlayerState extends State<_RemoteAudioPlayer> {
  late final AudioPlayer _player;
  Object? _loadError;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      await _player.setUrl(widget.url);
      if (mounted) setState(() => _ready = true);
    } catch (error) {
      if (mounted) setState(() => _loadError = error);
    }
  }

  Future<void> _togglePlayback() async {
    try {
      final state = _player.playerState;
      if (state.playing) {
        await _player.pause();
      } else {
        if (state.processingState == ProcessingState.completed) {
          await _player.seek(Duration.zero);
        }
        await _player.play();
      }
    } catch (error) {
      if (mounted) setState(() => _loadError = error);
    }
  }

  @override
  void dispose() {
    unawaited(_player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          StreamBuilder<PlayerState>(
            stream: _player.playerStateStream,
            builder: (context, snapshot) {
              final playing = snapshot.data?.playing ?? false;
              return IconButton(
                tooltip: context
                    .tr(playing ? 'Pause voice message' : 'Play voice message'),
                onPressed:
                    _ready && _loadError == null ? _togglePlayback : null,
                icon: Icon(playing ? Icons.pause : Icons.play_arrow),
              );
            },
          ),
          Flexible(
            child: Text(
              _loadError == null
                  ? context.tr('Voice message')
                  : context.tr('Could not load media.'),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
}
