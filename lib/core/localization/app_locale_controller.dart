import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLocaleController extends ChangeNotifier {
  AppLocaleController() {
    _initialized = _load();
  }

  static const _preferenceKey = 'app_language';
  static const supportedLanguageCodes = ['id', 'en'];

  late final Future<void> _initialized;
  Locale _locale = const Locale('id');
  bool _languageSelected = false;

  Locale get locale => _locale;
  Future<void> get initialized => _initialized;

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    final languageCode = preferences.getString(_preferenceKey);
    if (!_languageSelected && supportedLanguageCodes.contains(languageCode)) {
      _locale = Locale(languageCode!);
      notifyListeners();
    }
  }

  Future<void> setLanguage(String languageCode) async {
    if (!supportedLanguageCodes.contains(languageCode)) {
      throw ArgumentError.value(languageCode, 'languageCode');
    }
    _languageSelected = true;
    _locale = Locale(languageCode);
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_preferenceKey, languageCode);
  }
}

extension AppLocalizedText on BuildContext {
  String tr(String text) {
    final languageCode = Provider.of<AppLocaleController>(this, listen: false)
        .locale
        .languageCode;
    if (languageCode == 'en') return _indonesianToEnglish[text] ?? text;
    return _englishToIndonesian[text] ?? text;
  }

  String profileDisplayName(String name) {
    for (final prefix in ['Mahasiswa #', 'Pengguna #', 'User #']) {
      if (name.startsWith(prefix)) {
        return '${tr('User')} #${name.substring(prefix.length)}';
      }
    }
    return name;
  }
}

const _indonesianToEnglish = <String, String>{
  'Beranda': 'Home',
  'Tersimpan': 'Saved',
  'Notifikasi': 'Notifications',
  'Profil': 'Profile',
  'Semua': 'All',
  'Kampus': 'General',
  'Komunitas': 'Community',
  'Pendidikan': 'Education',
  'KABAR PILIHAN HARI INI': "TODAY'S FEATURED UPDATES",
  'Info yang kamu butuhkan, tepat saat dibutuhkan.':
      'The information you need, right when you need it.',
  'Cari informasi untukmu...': 'Search information for you...',
  'Temukan teman belajar di sekitar': 'Find people nearby',
  'Cari mahasiswa berdasarkan lokasi GPS':
      'Find people by approximate location',
  'Jelajahi kategori': 'Explore categories',
  'Untuk kamu': 'For you',
  'Preferensi informasi': 'Information preferences',
  'Notifikasi informasi penting': 'Important information notifications',
  'Terima kabar yang perlu segera diketahui':
      'Get updates that you need to know promptly',
  'Info yang dipersonalisasi': 'Personalized updates',
  'Sesuaikan kabar dengan minatmu': 'Tailor updates to your interests',
  'Bahasa': 'Language',
  'Buat info': 'Create update',
  'Info tersimpan': 'Saved updates',
  'Belum ada info tersimpan': 'No saved updates yet',
  'Simpan informasi penting agar mudah ditemukan lagi.':
      'Save important updates to find them easily later.',
  'Belum ada info baru': 'No new updates yet',
  'Info terbaru akan muncul di sini.': 'The latest updates will appear here.',
  'Belum ada info yang cocok': 'No matching updates',
  'Coba kata kunci atau kategori yang berbeda.':
      'Try a different keyword or category.',
  'Info terbaru': 'Latest updates',
  'Profil pribadi': 'Personal profile',
  'Nama tampilan': 'Display name',
  'University': 'Organization or institution',
  'Major or study program': 'Area of interest',
  'Academic year': 'Level or experience',
  'Short bio': 'Short bio',
  'Subjects you can teach': 'Topics you can share',
  'Separate subjects with commas': 'Separate topics with commas',
  'Subjects you want to learn': 'Topics you are interested in',
  'Profile photo URL (optional)': 'Profile photo URL (optional)',
  'Account email': 'Account email',
  'Email ini terhubung ke akunmu dan tidak ditampilkan ke mahasiswa lain.':
      'Your email is private and is not shown to other users.',
  'Tutoring preference': 'Meeting preference',
  'Online': 'Online',
  'In person': 'In person',
  'Either': 'Either',
  'Show my profile in discovery': 'Show my profile to other users',
  'Allow signed-in students to find your profile.':
      'Allow signed-in users to find your profile.',
  'Simpan profil': 'Save profile',
  'Menyimpan…': 'Saving…',
  'Mahasiswa': 'Student',
  'Pengguna': 'User',
  'Dosen': 'Lecturer',
  'Guru': 'Teacher',
  'Tutor': 'Tutor',
  'Staf kampus': 'Campus staff',
  'Lainnya': 'Other',
  'Masukkan pekerjaan': 'Enter your occupation',
  'User yang disarankan': 'Suggested profiles',
  'Cocok berdasarkan kampus dan minat belajar':
      'Suggested based on profile details and interests.',
  'Buka untuk melihat rekomendasi.': 'Open to see recommendations.',
  'Rekomendasi gagal dimuat': 'Could not load suggestions',
  'Memuat rekomendasi...': 'Loading suggestions...',
  'Belum ada profil mahasiswa yang bisa disarankan.':
      'No profiles to recommend yet.',
  'Minta teman mengaktifkan tampil di Discover pada Profil.':
      'Ask people to make their profiles discoverable from Profile settings.',
  'Approximate location unavailable': 'Approximate location unavailable',
  'Loading location settings…': 'Loading location settings…',
  'Show my profile and approximate GPS area':
      'Show my profile and approximate location',
  'Students can find your profile. Only a broad area (about 5 km) is shared, never exact coordinates.':
      'Other users can find your profile. Only an approximate area (about 5 km) is shared, never exact coordinates.',
  'Gagal memuat chat:': 'Could not load chats:',
  'Temukan grup atau mulai percakapan': 'Find a group or start a conversation',
  'Buat': 'Create',
  'Grup tersedia': 'Available groups',
  'Grup saya': 'My groups',
  'Pribadi': 'Direct',
  'Belum bergabung dengan grup. Pilih grup di Grup tersedia.':
      'You have not joined a group. Choose one from Available groups.',
  'Buka': 'Open',
  'Gabung': 'Join',
  'Grup informasi': 'Information group',
  'Mulai diskusi grup': 'Start a group discussion',
  'Mulai percakapan': 'Start a conversation',
  'Cari mahasiswa untuk chat pribadi': 'Find a user for a private chat',
  'Mulai chat pribadi': 'Start a direct chat',
  'Cari mahasiswa': 'Search users',
  'Gagal mencari mahasiswa:': 'Could not search users:',
  'Tidak ada profil publik yang cocok.': 'No matching public profiles.',
  'Buat grup informasi': 'Create an information group',
  'Nama grup': 'Group name',
  'Contoh: Persiapan UAS': 'Example: Exam preparation',
  'Gagal mencari anggota:': 'Could not search members:',
  'Tidak ada mahasiswa yang ditemukan.': 'No users found.',
  'Anggota grup': 'Group member',
  'Membuat grup...': 'Creating group...',
  'Buat grup': 'Create group',
  'Message was not sent:': 'Message was not sent:',
  'Could not load messages:': 'Could not load messages:',
  'Say hello and start learning together.':
      'Say hello and start learning together.',
  'Write a message': 'Write a message',
  'Send message': 'Send message',
  'Add a photo': 'Add a photo',
  'Take a photo': 'Take a photo',
  'Choose from gallery': 'Choose from gallery',
  'Record voice': 'Record voice',
  'Stop recording': 'Stop recording',
  'Play voice recording': 'Play voice recording',
  'Pause voice recording': 'Pause voice recording',
  'Voice recording preview': 'Voice recording preview',
  'Remove photo preview': 'Remove photo preview',
  'Remove voice recording': 'Remove voice recording',
  'Media preview stays on this device and will not be sent.':
      'Media preview stays on this device and will not be sent.',
  'Photo is too large.': 'Photo is too large.',
  'Microphone permission was denied.': 'Microphone permission was denied.',
  'Could not open photo:': 'Could not open photo:',
  'Could not start recording:': 'Could not start recording:',
  'Could not finish recording:': 'Could not finish recording:',
  'Could not stop recording:': 'Could not stop recording:',
  'Could not play voice recording:': 'Could not play voice recording:',
  'Tap send to share this media in the conversation.':
      'Tap send to share this media in the conversation.',
  'Media service is not configured for sending.':
      'Media service is not configured for sending.',
  'Send photo': 'Send photo',
  'Send voice recording': 'Send voice recording',
  'Media sent.': 'Media sent.',
  'Could not send media:': 'Could not send media:',
  'Media service is not configured.': 'Media service is not configured.',
  'Could not load media:': 'Could not load media:',
  'Could not load media.': 'Could not load media.',
  'Unsupported media message.': 'Unsupported media message.',
  'Photo message': 'Photo message',
  'Voice message': 'Voice message',
  'Play voice message': 'Play voice message',
  'Pause voice message': 'Pause voice message',
  'Media must be 3 MB or smaller.': 'Media must be 3 MB or smaller.',
  'Could not remove voice recording:': 'Could not remove voice recording:',
  'Penting': 'Important',
  'Hapus dari tersimpan': 'Remove from saved',
  'Simpan info': 'Save update',
  'Buat info baru': 'Create a new update',
  'Bagikan kabar yang bermanfaat untuk orang-orang di sekitarmu.':
      'Share useful updates with people around you.',
  'Judul': 'Title',
  'Contoh: Jadwal kelas diperbarui': 'Example: Class schedule updated',
  'Detail': 'Details',
  'Tulis informasi selengkapnya...': 'Write more information...',
  'Terbitkan': 'Publish',
  'Email': 'Email',
  'Kata sandi': 'Password',
  'Tampilkan kata sandi': 'Show password',
  'Sembunyikan kata sandi': 'Hide password',
  'Masuk': 'Sign in',
  'Buat akun': 'Create account',
  'Lupa kata sandi?': 'Forgot password?',
  'Sudah punya akun? Masuk': 'Already have an account? Sign in',
  'Belum punya akun? Daftar': 'No account yet? Sign up',
  'Masukkan email yang valid terlebih dahulu.':
      'Enter a valid email address first.',
  'Masukkan alamat email yang valid.': 'Enter a valid email address.',
  'Kata sandi harus berisi minimal 6 karakter.':
      'Password must be at least 6 characters.',
  'Buat akun untuk berbagi informasi.': 'Create an account to share updates.',
  'Masuk untuk melihat informasi di sekitarmu.':
      'Sign in to see updates around you.',
  'Email reset kata sandi telah dikirim.': 'Password reset email sent.',
  'Gagal memuat info:': 'Could not load updates:',
  'Info berhasil diterbitkan.': 'Update published.',
  'Info gagal diterbitkan:': 'Could not publish update:',
  'Info gagal diperbarui:': 'Could not update saved items:',
  'Gagal memuat info tersimpan:': 'Could not load saved updates:',
  'Gagal memuat info terbaru:': 'Could not load latest updates:',
  'Gagal keluar:': 'Could not sign out:',
  'Profil awal gagal disiapkan:': 'Could not create the initial profile:',
  'Ketuk untuk mengubah nama profil.': 'Tap to edit your profile name.',
  'Atur kabar yang ingin kamu lihat': 'Choose which updates to see',
  'Atur preferensi': 'Set preferences',
  'Chat belum tersedia. Jalankan ulang aplikasi untuk memuat konfigurasi backend.':
      'Chat is unavailable. Restart the app to load the backend configuration.',
  'Belum ada chat pribadi. Cari mahasiswa untuk memulai.':
      'No direct chats yet. Search for a student to get started.',
  'Informasi Umum': 'General Information',
  'Berbagi informasi dan kabar bermanfaat.':
      'Share general and useful updates.',
  'Tanya Jawab': 'Questions & Answers',
  'Ajukan pertanyaan dan berbagi jawaban.': 'Ask questions and share answers.',
  'Peluang & Layanan': 'Opportunities & Services',
  'Berbagi peluang, kegiatan, dan layanan.':
      'Share opportunities, activities, and services.',
  'Informasi Kampus': 'General Information',
  'Tanya jawab dan berbagi kabar seputar kampus.':
      'Ask questions and share general updates.',
  'Belajar Bareng': 'Questions & Answers',
  'Diskusi materi kuliah dan saling bantu belajar.':
      'Ask questions and share answers.',
  'Beasiswa & Karier': 'Opportunities & Services',
  'Berbagi info beasiswa, magang, dan peluang karier.':
      'Share opportunities, activities, and services.',
  'Keluar': 'Sign out',
  'Akun RightTime': 'RightTime account',
  'Bahasa Indonesia': 'Indonesian',
  'Pengguna RightTime': 'RightTime user',
};

const _englishToIndonesian = <String, String>{
  'Home': 'Beranda',
  'Saved': 'Tersimpan',
  'Notifications': 'Notifikasi',
  'Profile': 'Profil',
  'All': 'Semua',
  'Campus': 'Umum',
  'Kampus': 'Umum',
  'Community': 'Komunitas',
  'Education': 'Pendidikan',
  "TODAY'S FEATURED UPDATES": 'KABAR PILIHAN HARI INI',
  'The information you need, right when you need it.':
      'Info yang kamu butuhkan, tepat saat dibutuhkan.',
  'Search information for you...': 'Cari informasi untukmu...',
  'Find study partners nearby': 'Temukan orang di sekitar',
  'Find students by GPS location': 'Temukan orang berdasarkan lokasi perkiraan',
  'Explore categories': 'Jelajahi kategori',
  'For you': 'Untuk kamu',
  'Information preferences': 'Preferensi informasi',
  'Important information notifications': 'Notifikasi informasi penting',
  'Get updates that you need to know promptly':
      'Terima kabar yang perlu segera diketahui',
  'Personalized updates': 'Info yang dipersonalisasi',
  'Tailor updates to your interests': 'Sesuaikan kabar dengan minatmu',
  'Language': 'Bahasa',
  'Create update': 'Buat info',
  'Saved updates': 'Info tersimpan',
  'No saved updates yet': 'Belum ada info tersimpan',
  'Save important updates to find them easily later.':
      'Simpan informasi penting agar mudah ditemukan lagi.',
  'No new updates yet': 'Belum ada info baru',
  'The latest updates will appear here.': 'Info terbaru akan muncul di sini.',
  'No matching updates': 'Belum ada info yang cocok',
  'Try a different keyword or category.':
      'Coba kata kunci atau kategori yang berbeda.',
  'Latest updates': 'Info terbaru',
  'Personal profile': 'Profil pribadi',
  'Display name': 'Nama tampilan',
  'Occupation': 'Pekerjaan',
  'Student': 'Mahasiswa',
  'Lecturer': 'Dosen',
  'Teacher': 'Guru',
  'Campus staff': 'Staf kampus',
  'Other': 'Lainnya',
  'Enter your occupation': 'Masukkan pekerjaan',
  'Discover students': 'Jelajahi pengguna',
  'Student, subject, or major': 'Nama, topik, atau bidang',
  'Subject offered': 'Topik atau keahlian',
  'Any format': 'Semua format',
  'Search students': 'Cari pengguna',
  'Find students near me': 'Temukan orang di sekitar',
  'Suggested users': 'Profil yang disarankan',
  'Suggested by campus and study interests':
      'Disarankan berdasarkan informasi profil dan minat.',
  'Open to see recommendations.': 'Buka untuk melihat rekomendasi.',
  'Could not load suggestions': 'Rekomendasi gagal dimuat',
  'Loading suggestions...': 'Memuat rekomendasi...',
  'No student profiles to suggest yet.': 'Belum ada profil untuk disarankan.',
  'Ask students to enable profile discovery.':
      'Minta pengguna menampilkan profilnya melalui pengaturan Profil.',
  'Available groups': 'Grup tersedia',
  'My groups': 'Grup saya',
  'Direct': 'Pribadi',
  'Create': 'Buat',
  'Open': 'Buka',
  'Join': 'Gabung',
  'Information group': 'Grup informasi',
  'Start a group discussion': 'Mulai diskusi grup',
  'Start a conversation': 'Mulai percakapan',
  'Find a student for a direct chat': 'Cari pengguna untuk chat pribadi',
  'Start a direct chat': 'Mulai chat pribadi',
  'Could not search students:': 'Gagal mencari pengguna:',
  'Could not search users:': 'Gagal mencari pengguna:',
  'No matching public profiles.': 'Tidak ada profil publik yang cocok.',
  'Create an information group': 'Buat grup informasi',
  'Group name': 'Nama grup',
  'Example: Exam preparation': 'Contoh: Persiapan UAS',
  'Could not search members:': 'Gagal mencari anggota:',
  'No students found.': 'Tidak ada pengguna yang ditemukan.',
  'Group member': 'Anggota grup',
  'Creating group...': 'Membuat grup...',
  'Create group': 'Buat grup',
  'Message was not sent:': 'Pesan gagal dikirim:',
  'Could not load messages:': 'Gagal memuat pesan:',
  'Say hello and start learning together.': 'Sapa dan mulai belajar bersama.',
  'Write a message': 'Tulis pesan',
  'Send message': 'Kirim pesan',
  'Add a photo': 'Tambah foto',
  'Take a photo': 'Ambil foto',
  'Choose from gallery': 'Pilih dari galeri',
  'Record voice': 'Rekam suara',
  'Stop recording': 'Hentikan rekaman',
  'Play voice recording': 'Putar rekaman suara',
  'Pause voice recording': 'Jeda rekaman suara',
  'Voice recording preview': 'Pratinjau rekaman suara',
  'Remove photo preview': 'Hapus pratinjau foto',
  'Remove voice recording': 'Hapus rekaman suara',
  'Media preview stays on this device and will not be sent.':
      'Pratinjau media hanya ada di perangkat ini dan tidak akan terkirim.',
  'Photo is too large.': 'Ukuran foto terlalu besar.',
  'Microphone permission was denied.': 'Izin mikrofon ditolak.',
  'Could not open photo:': 'Foto gagal dibuka:',
  'Could not start recording:': 'Perekaman gagal dimulai:',
  'Could not finish recording:': 'Rekaman gagal diselesaikan:',
  'Could not stop recording:': 'Rekaman gagal dihentikan:',
  'Could not play voice recording:': 'Rekaman suara gagal diputar:',
  'Tap send to share this media in the conversation.':
      'Ketuk kirim untuk membagikan media ini di percakapan.',
  'Media service is not configured for sending.':
      'Layanan media belum dikonfigurasi untuk pengiriman.',
  'Send photo': 'Kirim foto',
  'Send voice recording': 'Kirim rekaman suara',
  'Media sent.': 'Media terkirim.',
  'Could not send media:': 'Media gagal dikirim:',
  'Media service is not configured.': 'Layanan media belum dikonfigurasi.',
  'Could not load media:': 'Media gagal dimuat:',
  'Could not load media.': 'Media gagal dimuat.',
  'Unsupported media message.': 'Jenis pesan media tidak didukung.',
  'Photo message': 'Pesan foto',
  'Voice message': 'Pesan suara',
  'Play voice message': 'Putar pesan suara',
  'Pause voice message': 'Jeda pesan suara',
  'Media must be 3 MB or smaller.': 'Ukuran media maksimal 3 MB.',
  'Could not remove voice recording:': 'Rekaman suara gagal dihapus:',
  'Important': 'Penting',
  'Remove from saved': 'Hapus dari tersimpan',
  'Save update': 'Simpan info',
  'Create a new update': 'Buat info baru',
  'Share useful updates with people around you.':
      'Bagikan kabar yang bermanfaat untuk orang-orang di sekitarmu.',
  'Title': 'Judul',
  'Example: Class schedule updated': 'Contoh: Jadwal kelas diperbarui',
  'Details': 'Detail',
  'Write more information...': 'Tulis informasi selengkapnya...',
  'Publish': 'Terbitkan',
  'Password': 'Kata sandi',
  'Show password': 'Tampilkan kata sandi',
  'Hide password': 'Sembunyikan kata sandi',
  'Sign in': 'Masuk',
  'Create account': 'Buat akun',
  'Forgot password?': 'Lupa kata sandi?',
  'Already have an account? Sign in': 'Sudah punya akun? Masuk',
  'No account yet? Sign up': 'Belum punya akun? Daftar',
  'Enter a valid email address first.':
      'Masukkan email yang valid terlebih dahulu.',
  'Enter a valid email address.': 'Masukkan alamat email yang valid.',
  'Password must be at least 6 characters.':
      'Kata sandi harus berisi minimal 6 karakter.',
  'Create an account to share updates.': 'Buat akun untuk berbagi informasi.',
  'Sign in to see updates around you.':
      'Masuk untuk melihat informasi di sekitarmu.',
  'Password reset email sent.': 'Email reset kata sandi telah dikirim.',
  'Could not load chats:': 'Gagal memuat chat:',
  'Find a group or start a conversation': 'Temukan grup atau mulai percakapan',
  'You have not joined a group. Choose one from Available groups.':
      'Belum bergabung dengan grup. Pilih grup di Grup tersedia.',
  'Could not load updates:': 'Gagal memuat info:',
  'Update published.': 'Info berhasil diterbitkan.',
  'Could not publish update:': 'Info gagal diterbitkan:',
  'Could not update saved items:': 'Info gagal diperbarui:',
  'Could not load saved updates:': 'Gagal memuat info tersimpan:',
  'Could not load latest updates:': 'Gagal memuat info terbaru:',
  'Could not sign out:': 'Gagal keluar:',
  'Could not create the initial profile:': 'Profil awal gagal disiapkan:',
  'Tap to edit your profile name.': 'Ketuk untuk mengubah nama profil.',
  'Choose which updates to see': 'Atur kabar yang ingin kamu lihat',
  'Sign out': 'Keluar',
  'RightTime account': 'Akun RightTime',
  'Indonesian': 'Bahasa Indonesia',
  'English': 'English',
  'University': 'Organisasi atau institusi',
  'Major or study program': 'Bidang atau minat',
  'Academic year': 'Tingkat atau pengalaman',
  'Short bio': 'Bio singkat',
  'Subjects you can teach': 'Topik yang bisa dibagikan',
  'Separate subjects with commas': 'Pisahkan topik dengan koma',
  'Subjects you want to learn': 'Topik yang diminati',
  'Profile photo URL (optional)': 'URL foto profil (opsional)',
  'Account email': 'Email akun',
  'Tutoring preference': 'Preferensi pertemuan',
  'Show my profile in discovery': 'Tampilkan profil saya kepada pengguna lain',
  'Allow signed-in students to find your profile.':
      'Izinkan pengguna yang masuk untuk menemukan profilmu.',
  'This field is required.': 'Kolom ini wajib diisi.',
  'Could not save language:': 'Gagal menyimpan bahasa:',
  'Could not save profile:': 'Profil gagal disimpan:',
  'Profile unavailable:': 'Profil tidak tersedia:',
  'Could not load profile:': 'Gagal memuat profil:',
  'Set preferences': 'Atur preferensi',
  'Title is required.': 'Judul tidak boleh kosong.',
  'Details are required.': 'Detail tidak boleh kosong.',
  'Request a session with': 'Ajukan sesi dengan',
  'Subject': 'Topik',
  'Preferred time': 'Waktu yang diinginkan',
  'e.g. Tue afternoon': 'mis. Selasa sore',
  'Session format': 'Format pertemuan',
  'Cancel': 'Batal',
  'Send request': 'Kirim permintaan',
  'Tutoring request sent.': 'Permintaan sesi terkirim.',
  'Example student': 'Contoh profil',
  'Can help with': 'Topik yang dibagikan:',
  'Message': 'Hubungi',
  'Request': 'Ajukan sesi',
  'Location sharing could not be updated:': 'Berbagi lokasi gagal diperbarui:',
  'Search failed:': 'Pencarian gagal:',
  'Search by subject, university, or tutoring format.':
      'Cari berdasarkan nama, topik, organisasi, atau format pertemuan.',
  'No matching students. Try other filters, or ask students nearby to share their approximate location.':
      'Tidak ada profil yang cocok. Coba filter lain atau minta pengguna di sekitar menampilkan profilnya.',
  'Discover students who have chosen to show their profile.':
      'Temukan profil yang dibagikan oleh pengguna lain.',
  'Tutoring format': 'Format pertemuan',
  'Loading location settings…': 'Memuat pengaturan lokasi…',
  'Approximate location unavailable': 'Lokasi perkiraan tidak tersedia',
  'Show my profile and approximate GPS area':
      'Tampilkan profil dan lokasi perkiraan saya',
  'Students can find your profile. Only a broad area (about 5 km) is shared, never exact coordinates.':
      'Pengguna lain dapat menemukan profilmu. Hanya area perkiraan sekitar 5 km yang dibagikan, bukan koordinat tepat.',
  'Find people and information around you':
      'Temukan orang dan informasi di sekitar',
  'Browse profiles by approximate location':
      'Jelajahi profil berdasarkan lokasi perkiraan',
  'Discover users': 'Jelajahi pengguna',
  'Discover profiles shared by other users.':
      'Temukan profil yang dibagikan oleh pengguna lain.',
  'Name, topic, or field': 'Nama, topik, atau bidang',
  'Topic or expertise': 'Topik atau keahlian',
  'Organization or institution': 'Organisasi atau institusi',
  'Meeting format': 'Format pertemuan',
  'Search profiles': 'Cari profil',
  'Find people near me': 'Temukan orang di sekitar',
  'Search by name, topic, organization, or meeting format.':
      'Cari berdasarkan nama, topik, organisasi, atau format pertemuan.',
  'No matching profiles. Try other filters, or ask nearby users to make their profile discoverable.':
      'Tidak ada profil yang cocok. Coba filter lain atau minta pengguna di sekitar menampilkan profilnya.',
  'Suggested profiles': 'Profil yang disarankan',
  'Suggested based on profile details and interests.':
      'Disarankan berdasarkan informasi profil dan minat.',
  'No profiles to recommend yet.': 'Belum ada profil untuk disarankan.',
  'Ask people to make their profiles discoverable from Profile settings.':
      'Minta pengguna menampilkan profilnya melalui pengaturan Profil.',
  'Show my profile and approximate location':
      'Tampilkan profil dan lokasi perkiraan saya',
  'Other users can find your profile. Only an approximate area (about 5 km) is shared, never exact coordinates.':
      'Pengguna lain dapat menemukan profilmu. Hanya area perkiraan sekitar 5 km yang dibagikan, bukan koordinat tepat.',
  'Area of interest': 'Bidang atau minat',
  'Level or experience': 'Tingkat atau pengalaman',
  'Topics you can share': 'Topik yang bisa dibagikan',
  'Topics you are interested in': 'Topik yang diminati',
  'Separate topics with commas': 'Pisahkan topik dengan koma',
  'Your email is private and is not shown to other users.':
      'Emailmu bersifat pribadi dan tidak ditampilkan kepada pengguna lain.',
  'Meeting preference': 'Preferensi pertemuan',
  'Show my profile to other users':
      'Tampilkan profil saya kepada pengguna lain',
  'Allow signed-in users to find your profile.':
      'Izinkan pengguna yang masuk untuk menemukan profilmu.',
  'Find a user for a private chat': 'Cari pengguna untuk chat pribadi',
  'No direct chats yet. Search for a user to get started.':
      'Belum ada chat pribadi. Cari pengguna untuk memulai.',
  'Search users': 'Cari pengguna',
  'No users found.': 'Tidak ada pengguna yang ditemukan.',
  'User': 'Pengguna',
  'Example profile': 'Contoh profil',
  'Topics shared:': 'Topik yang dibagikan:',
  'Contact': 'Hubungi',
  'Request session': 'Ajukan sesi',
  'Topic': 'Topik',
  'Session request sent.': 'Permintaan sesi terkirim.',
  'General Information': 'Informasi Umum',
  'Share general and useful updates.':
      'Berbagi informasi dan kabar bermanfaat.',
  'Questions & Answers': 'Tanya Jawab',
  'Ask questions and share answers.': 'Ajukan pertanyaan dan berbagi jawaban.',
  'Opportunities & Services': 'Peluang & Layanan',
  'Share opportunities, activities, and services.':
      'Berbagi peluang, kegiatan, dan layanan.',
  'Informasi Kampus': 'Informasi Umum',
  'Belajar Bareng': 'Tanya Jawab',
  'Beasiswa & Karier': 'Peluang & Layanan',
};
