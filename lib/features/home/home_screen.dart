import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/localization/app_locale_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/chat_repository.dart';
import '../../repositories/profile_repository.dart';
import '../../repositories/righttime_repository.dart';
import '../chat/chat_screen.dart';
import '../nearby/nearby_screen.dart';
import '../profile/profile_screen.dart';
import 'announcement.dart';
import 'widgets/announcement_card.dart';
import 'widgets/create_announcement_sheet.dart';
import 'widgets/home_header.dart';
import 'widgets/welcome_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.authRepository,
    required this.repository,
    this.chatRepository,
    this.profileRepository,
    super.key,
  });

  final AuthRepository authRepository;
  final RightTimeRepository repository;
  final ChatRepository? chatRepository;
  final ProfileRepository? profileRepository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _categories = ['Semua', 'Kampus', 'Komunitas', 'Pendidikan'];
  static const _destinations = [
    (Icons.home_rounded, Icons.home_outlined, 'Beranda'),
    (Icons.bookmark_rounded, Icons.bookmark_border_rounded, 'Tersimpan'),
    (Icons.forum_rounded, Icons.forum_outlined, 'Chat'),
    (
      Icons.notifications_rounded,
      Icons.notifications_none_rounded,
      'Notifikasi'
    ),
    (Icons.person_rounded, Icons.person_outline_rounded, 'Profil'),
  ];

  final _searchController = TextEditingController();
  late final StreamSubscription<List<Announcement>> _announcementsSubscription;
  late final StreamSubscription<Set<String>> _savedSubscription;
  List<Announcement> _announcements = const [];
  Set<String> _savedIds = const {};
  bool _loadingAnnouncements = true;
  bool _loadingSavedIds = true;
  Object? _announcementsError;
  Object? _savedError;
  String _selectedCategory = 'Semua';
  String _query = '';
  int _selectedTab = 0;
  bool _notificationsEnabled = true;
  bool _personalizedEnabled = true;

  @override
  void initState() {
    super.initState();
    _announcementsSubscription = widget.repository
        .watchAnnouncements()
        .listen(_setAnnouncements, onError: _setAnnouncementsError);
    _savedSubscription = widget.repository
        .watchSavedAnnouncementIds()
        .listen(_setSavedIds, onError: _setSavedError);
    unawaited(_ensureInitialProfile());
  }

  Future<void> _ensureInitialProfile() async {
    final profileRepository = widget.profileRepository;
    final user = widget.authRepository.currentUser;
    if (profileRepository == null || user == null) return;

    try {
      await profileRepository.createInitialProfile(user);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('${context.tr('Profil awal gagal disiapkan:')} $error')),
        );
      }
    }
  }

  void _setAnnouncements(List<Announcement> announcements) {
    if (!mounted) return;
    setState(() {
      _announcements = announcements;
      _loadingAnnouncements = false;
      _announcementsError = null;
    });
  }

  void _setAnnouncementsError(Object error) {
    if (!mounted) return;
    setState(() {
      _loadingAnnouncements = false;
      _announcementsError = error;
    });
  }

  void _setSavedIds(Set<String> ids) {
    if (!mounted) return;
    setState(() {
      _savedIds = ids;
      _loadingSavedIds = false;
      _savedError = null;
    });
  }

  void _setSavedError(Object error) {
    if (!mounted) return;
    setState(() {
      _loadingSavedIds = false;
      _savedError = error;
    });
  }

  @override
  void dispose() {
    unawaited(_announcementsSubscription.cancel());
    unawaited(_savedSubscription.cancel());
    _searchController.dispose();
    super.dispose();
  }

  List<Announcement> get _visibleAnnouncements {
    Iterable<Announcement> results = _announcements;
    if (_selectedTab == 1) {
      results = results.where((item) => _savedIds.contains(item.id));
    }
    if (_selectedTab == 0 && _selectedCategory != 'Semua') {
      results = results.where((item) => item.category == _selectedCategory);
    }
    final term = _query.trim().toLowerCase();
    if (term.isNotEmpty) {
      results = results.where((item) =>
          item.title.toLowerCase().contains(term) ||
          item.details.toLowerCase().contains(term) ||
          item.category.toLowerCase().contains(term));
    }
    return results.toList();
  }

  Future<void> _toggleSaved(Announcement announcement) async {
    final isSaved = !_savedIds.contains(announcement.id);
    try {
      await widget.repository.setAnnouncementSaved(
        announcement.id,
        isSaved: isSaved,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('${context.tr('Info gagal diperbarui:')} $error')),
        );
      }
    }
  }

  Future<void> _createAnnouncement() async {
    final draft = await showModalBottomSheet<AnnouncementDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => const CreateAnnouncementSheet(),
    );
    if (draft == null || !mounted) return;
    try {
      await widget.repository.createAnnouncement(
        title: draft.title,
        details: draft.details,
      );
      if (!mounted) return;
      setState(() {
        _selectedTab = 0;
        _selectedCategory = 'Semua';
        _query = '';
        _searchController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Info berhasil diterbitkan.'))),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('${context.tr('Info gagal diterbitkan:')} $error')),
        );
      }
    }
  }

  Future<void> _showDetails(Announcement announcement) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) => _AnnouncementDetailsSheet(
        announcement: announcement,
        isSaved: _savedIds.contains(announcement.id),
        onSave: () {
          unawaited(_toggleSaved(announcement));
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showPreferences() {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, updateSheet) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                context.tr('Preferensi informasi'),
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.tr('Notifikasi informasi penting')),
                subtitle: Text(
                    context.tr('Terima kabar yang perlu segera diketahui')),
                value: _notificationsEnabled,
                onChanged: (value) {
                  setState(() => _notificationsEnabled = value);
                  updateSheet(() {});
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.tr('Info yang dipersonalisasi')),
                subtitle: Text(context.tr('Sesuaikan kabar dengan minatmu')),
                value: _personalizedEnabled,
                onChanged: (value) {
                  setState(() => _personalizedEnabled = value);
                  updateSheet(() {});
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.tr('Bahasa')),
                trailing: DropdownButton<String>(
                  value:
                      context.watch<AppLocaleController>().locale.languageCode,
                  underline: const SizedBox.shrink(),
                  items: [
                    DropdownMenuItem(
                        value: 'id',
                        child: Text(context.tr('Bahasa Indonesia'))),
                    DropdownMenuItem(
                        value: 'en', child: Text(context.tr('English'))),
                  ],
                  onChanged: (languageCode) async {
                    if (languageCode == null) return;
                    try {
                      await context
                          .read<AppLocaleController>()
                          .setLanguage(languageCode);
                    } catch (error) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(
                                  '${context.tr('Could not save language:')} $error')),
                        );
                      }
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHome = _selectedTab == 0;

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 16, 14),
                  child: HomeHeader(onPreferences: _showPreferences),
                ),
                Expanded(
                  child: isHome ? _buildHomeContent() : _buildOtherContent(),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: isHome
          ? FloatingActionButton.extended(
              onPressed: _createAnnouncement,
              icon: const Icon(Icons.add_rounded),
              label: Text(context.tr('Buat info')),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() {
          _selectedTab = index;
          _query = '';
          _searchController.clear();
        }),
        destinations: [
          for (final item in _destinations)
            NavigationDestination(
              icon: Icon(item.$2),
              selectedIcon: Icon(item.$1),
              label: context.tr(item.$3),
            ),
        ],
      ),
    );
  }

  Widget _buildHomeContent() => ListView(
        key: const PageStorageKey<String>('righttime-home'),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
        children: [
          WelcomeCard(
            controller: _searchController,
            onSearchChanged: (value) => setState(() => _query = value),
          ),
          if (widget.chatRepository != null &&
              widget.profileRepository != null) ...[
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.location_searching_outlined),
                title:
                    Text(context.tr('Find people and information around you')),
                subtitle:
                    Text(context.tr('Browse profiles by approximate location')),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NearbyScreen(),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 22),
          Text(
            context.tr('Jelajahi kategori'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in _categories)
                ChoiceChip(
                  label: Text(context.tr(category)),
                  selected: category == _selectedCategory,
                  onSelected: (_) =>
                      setState(() => _selectedCategory = category),
                  showCheckmark: false,
                  labelStyle: TextStyle(
                    fontWeight: category == _selectedCategory
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: category == _selectedCategory
                        ? Colors.white
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  backgroundColor: Colors.white,
                  selectedColor: AppTheme.forest,
                  side: BorderSide(
                    color: category == _selectedCategory
                        ? AppTheme.forest
                        : Theme.of(context).colorScheme.outlineVariant,
                  ),
                  shape: const StadiumBorder(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                ),
            ],
          ),
          const SizedBox(height: 22),
          if (_loadingAnnouncements)
            const Padding(
              padding: EdgeInsets.all(28),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_announcementsError != null)
            _buildErrorPanel(
                '${context.tr('Gagal memuat info:')} $_announcementsError')
          else ...[
            _buildSectionTitle(
              context.tr('Untuk kamu'),
              _announcementCount(_visibleAnnouncements.length),
            ),
            const SizedBox(height: 12),
            _buildAnnouncementList(_visibleAnnouncements),
          ],
        ],
      );

  Widget _buildOtherContent() {
    if (_selectedTab == 1) {
      if (_loadingSavedIds || _loadingAnnouncements) {
        return const Center(child: CircularProgressIndicator());
      }
      if (_savedError != null) {
        return _buildErrorPanel(
            '${context.tr('Gagal memuat info tersimpan:')} $_savedError');
      }
      if (_announcementsError != null) {
        return _buildErrorPanel(
            '${context.tr('Gagal memuat info:')} $_announcementsError');
      }
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          _buildSectionTitle(context.tr('Info tersimpan'),
              _announcementCount(_visibleAnnouncements.length)),
          const SizedBox(height: 14),
          _buildAnnouncementList(_visibleAnnouncements),
        ],
      );
    }
    if (_selectedTab == 2) {
      if (widget.chatRepository == null || widget.profileRepository == null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              context.tr(
                  'Chat belum tersedia. Jalankan ulang aplikasi untuk memuat konfigurasi backend.'),
              textAlign: TextAlign.center,
            ),
          ),
        );
      }
      return ChatScreen(
        chatRepository: widget.chatRepository!,
        profileRepository: widget.profileRepository!,
      );
    }
    if (_selectedTab == 3) return _buildNotifications();
    return _buildProfile();
  }

  Widget _buildSectionTitle(String title, String subtitle) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
            ),
          ),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      );

  String _announcementCount(int count) {
    if (context.watch<AppLocaleController>().locale.languageCode == 'en') {
      return '$count ${count == 1 ? 'update' : 'updates'}';
    }
    return '$count info';
  }

  Widget _buildErrorPanel(String message) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message, textAlign: TextAlign.center),
        ),
      );

  Widget _buildAnnouncementList(List<Announcement> announcements) {
    if (announcements.isEmpty) {
      return Container(
        padding: const EdgeInsets.fromLTRB(22, 30, 22, 32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border:
              Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: Column(
          children: [
            Icon(
              _selectedTab == 1
                  ? Icons.bookmark_border_rounded
                  : _selectedTab == 2
                      ? Icons.notifications_none_rounded
                      : Icons.search_off_rounded,
              size: 34,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 10),
            Text(
              _selectedTab == 1
                  ? context.tr('Belum ada info tersimpan')
                  : _selectedTab == 2
                      ? context.tr('Belum ada info baru')
                      : context.tr('Belum ada info yang cocok'),
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              _selectedTab == 1
                  ? context
                      .tr('Simpan informasi penting agar mudah ditemukan lagi.')
                  : _selectedTab == 2
                      ? context.tr('Info terbaru akan muncul di sini.')
                      : context
                          .tr('Coba kata kunci atau kategori yang berbeda.'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        for (var index = 0; index < announcements.length; index++) ...[
          AnnouncementCard(
            key: ValueKey(announcements[index].id),
            announcement: announcements[index],
            isSaved: _savedIds.contains(announcements[index].id),
            onTap: () => _showDetails(announcements[index]),
            onSave: () => unawaited(_toggleSaved(announcements[index])),
          ),
          if (index != announcements.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildNotifications() {
    if (_loadingAnnouncements) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_announcementsError != null) {
      return _buildErrorPanel(
          '${context.tr('Gagal memuat info terbaru:')} $_announcementsError');
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        _buildSectionTitle(context.tr('Info terbaru'),
            _announcementCount(_announcements.length)),
        const SizedBox(height: 14),
        _buildAnnouncementList(_announcements),
      ],
    );
  }

  Widget _buildProfile() {
    final user = widget.authRepository.currentUser;
    final repository = widget.profileRepository;
    if (user == null || repository == null) {
      return _profileContent(
        displayName: context.tr('Pengguna RightTime'),
        email: user?.email ?? '',
      );
    }

    return StreamBuilder(
      stream: repository.watchProfile(user.uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _buildErrorPanel(
              '${context.tr('Could not load profile:')} ${snapshot.error}');
        }
        final displayName = snapshot.data?.displayName.trim() ?? '';
        final shortId =
            user.uid.length <= 6 ? user.uid : user.uid.substring(0, 6);
        return _profileContent(
          displayName: context.profileDisplayName(
              displayName.isEmpty ? 'Pengguna #$shortId' : displayName),
          email: user.email,
        );
      },
    );
  }

  Widget _profileContent({
    required String displayName,
    required String email,
  }) =>
      ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          _buildSectionTitle(
              context.tr('Profil'), context.tr('Akun RightTime')),
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                radius: 28,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(
                  Icons.person_rounded,
                  color: Theme.of(context).colorScheme.primary,
                  size: 28,
                ),
              ),
              title: Text(
                displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '$email\n${context.tr('Ketuk untuk mengubah nama profil.')}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ProfileScreen(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              leading: const Icon(Icons.tune_rounded),
              title: Text(context.tr('Preferensi informasi')),
              subtitle: Text(context.tr('Atur kabar yang ingin kamu lihat')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: _showPreferences,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.logout_rounded),
              title: Text(context.tr('Keluar')),
              onTap: _signOut,
            ),
          ),
        ],
      );

  Future<void> _signOut() async {
    try {
      await widget.authRepository.signOut();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${context.tr('Gagal keluar:')} $error')),
        );
      }
    }
  }
}

class _AnnouncementDetailsSheet extends StatelessWidget {
  const _AnnouncementDetailsSheet({
    required this.announcement,
    required this.isSaved,
    required this.onSave,
  });

  final Announcement announcement;
  final bool isSaved;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Icon(
                      announcement.icon,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      context.tr(announcement.category),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const Spacer(),
                    Text(
                      announcement.publishedAt,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
                if (announcement.isImportant) ...[
                  const SizedBox(height: 14),
                  Chip(
                    avatar: Icon(Icons.priority_high_rounded, size: 17),
                    label: Text(context.tr('Penting')),
                    backgroundColor: Color(0xFFFFF1E8),
                    labelStyle: TextStyle(
                      color: Color(0xFF93370D),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  announcement.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                ),
                const SizedBox(height: 12),
                Text(
                  announcement.details,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.6,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: isSaved
                      ? OutlinedButton.icon(
                          onPressed: onSave,
                          icon: const Icon(Icons.bookmark_remove_outlined),
                          label: Text(context.tr('Hapus dari tersimpan')),
                        )
                      : FilledButton.icon(
                          onPressed: onSave,
                          icon: const Icon(Icons.bookmark_add_outlined),
                          label: Text(context.tr('Simpan info')),
                        ),
                ),
              ],
            ),
          ),
        ),
      );
}
