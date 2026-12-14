import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:campus_peer_tutoring/app.dart';
import 'package:campus_peer_tutoring/repositories/auth_repository.dart';
import 'package:campus_peer_tutoring/repositories/chat_repository.dart';
import 'package:campus_peer_tutoring/repositories/profile_repository.dart';
import 'package:campus_peer_tutoring/repositories/righttime_repository.dart';

void main() {
  testWidgets('language preference updates the home UI', (tester) async {
    final (auth, firestore) = await _seedBackend();
    await _pumpApp(tester, auth, firestore);

    await tester.tap(find.byTooltip('Atur preferensi'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text("TODAY'S FEATURED UPDATES"), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    auth.dispose();
  });

  testWidgets('filters, saves, opens, and publishes Firestore announcements',
      (tester) async {
    final (auth, firestore) = await _seedBackend();
    await _pumpApp(tester, auth, firestore);

    expect(find.text('RightTime'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Ruang rapat dipindahkan'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, 600));
    await tester.pumpAndSettle();
    final educationFilter = find.widgetWithText(ChoiceChip, 'Pendidikan');
    await tester.ensureVisible(educationFilter);
    await tester.tap(educationFilter);
    await tester.pumpAndSettle();
    expect(find.text('Materi kelas baru tersedia'), findsOneWidget);
    expect(find.text('Ruang rapat dipindahkan'), findsNothing);

    final allFilter = find.widgetWithText(ChoiceChip, 'Semua');
    await tester.tap(allFilter);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Ruang rapat dipindahkan'));
    await tester.tap(find.text('Ruang rapat dipindahkan'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Rapat komunitas sore ini pindah'),
      findsWidgets,
    );

    await tester.tap(find.text('Simpan info'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tersimpan'));
    await tester.pumpAndSettle();
    expect(find.text('Ruang rapat dipindahkan'), findsOneWidget);

    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Buat info'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Jadwal baru');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Kegiatan dimulai pukul sembilan.',
    );
    await tester.tap(find.text('Terbitkan'));
    await tester.pumpAndSettle();
    expect(find.text('Jadwal baru'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    auth.dispose();
  });

  testWidgets('authenticated home layout fits a narrow mobile screen',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    final (auth, firestore) = await _seedBackend();
    await _pumpApp(tester, auth, firestore);

    expect(tester.takeException(), isNull);
    expect(find.text('RightTime'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    final discoverEntry = find.text('Temukan orang dan informasi di sekitar');
    await tester.ensureVisible(discoverEntry);
    await tester.tap(discoverEntry);
    await tester.pumpAndSettle();
    expect(find.text('Jelajahi pengguna'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    auth.dispose();
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('student can open their profile linked to their email',
      (tester) async {
    final (auth, firestore) = await _seedBackend();
    await firestore.collection('users').doc('student-1').set({
      'uid': 'student-1',
      'email': 'student@example.com',
      'displayName': '',
    });
    await _pumpApp(tester, auth, firestore);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.textContaining('student@example.com'), findsOneWidget);
    await tester.tap(find.textContaining('student@example.com'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Profil pribadi'), findsOneWidget);
    expect(find.text('Nama tampilan'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    auth.dispose();
  });

  testWidgets('profile supports a custom occupation', (tester) async {
    final (auth, firestore) = await _seedBackend();
    await _pumpApp(tester, auth, firestore);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('student@example.com'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.byType(TextFormField).at(1), 'Campus University');
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lainnya').last);
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byType(TextFormField).at(2), 'Research assistant');

    final occupationDropdown = tester.widget<DropdownButtonFormField<String>>(
      find.byType(DropdownButtonFormField<String>).first,
    );
    expect(occupationDropdown.initialValue, 'other');
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).at(2))
          .controller
          ?.text,
      'Research assistant',
    );

    await tester.pumpWidget(const SizedBox.shrink());
    auth.dispose();
  });

  testWidgets('new account gets a discoverable profile automatically',
      (tester) async {
    final (auth, firestore) = await _seedBackend();
    await _pumpApp(tester, auth, firestore);

    final user = await firestore.collection('users').doc('student-1').get();
    final directory =
        await firestore.collection('directory').doc('student-1').get();
    expect(user.data()?['displayName'], 'Pengguna #studen');
    expect(directory.data()?['locationEnabled'], isTrue);
    expect(directory.data()?.containsKey('email'), isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    auth.dispose();
  });

  testWidgets('Discover shows profiles available for recommendations',
      (tester) async {
    final (auth, firestore) = await _seedBackend();
    await firestore.collection('users').doc('student-1').set({
      'uid': 'student-1',
      'university': 'Campus University',
    });
    await firestore.collection('directory').doc('student-2').set({
      'uid': 'student-2',
      'displayName': 'Rani Student',
      'university': 'Campus University',
      'locationEnabled': true,
    });
    await _pumpApp(tester, auth, firestore);

    await tester.tap(find.text('Temukan orang dan informasi di sekitar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil yang disarankan'));
    await tester.pumpAndSettle();

    expect(find.text('Rani Student'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    auth.dispose();
  });

  testWidgets('chat offers ready groups and starts private conversations',
      (tester) async {
    final (auth, firestore) = await _seedBackend();
    await firestore.collection('directory').doc('student-2').set({
      'uid': 'student-2',
      'displayName': 'Rani Student',
      'university': 'Campus University',
      'major': 'Mathematics',
      'locationEnabled': true,
    });
    await _pumpApp(tester, auth, firestore);

    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();
    expect(find.text('Grup tersedia'), findsOneWidget);
    expect(find.text('Informasi Umum'), findsOneWidget);
    expect(find.text('Gabung'), findsNWidgets(3));

    await tester.tap(find.widgetWithText(ChoiceChip, 'Pribadi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cari pengguna untuk chat pribadi'));
    await tester.pumpAndSettle();
    expect(find.text('Rani Student'), findsOneWidget);

    await tester.tap(find.text('Rani Student'));
    await tester.pumpAndSettle();
    expect(find.text('Tulis pesan'), findsOneWidget);
    await tester.tap(find.byTooltip('Tambah foto'));
    await tester.pumpAndSettle();
    expect(find.text('Ambil foto'), findsOneWidget);
    expect(find.text('Pilih dari galeri'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    auth.dispose();
  });
}

Future<(AuthRepository, FakeFirebaseFirestore)> _seedBackend() async {
  final firestore = FakeFirebaseFirestore();
  final now = DateTime.now();
  final items = [
    {
      'id': 'room-change',
      'title': 'Ruang rapat dipindahkan',
      'details':
          'Rapat komunitas sore ini pindah ke Ruang Diskusi 2, Gedung Student Center, lantai 1. Jadwal tetap pukul 16.00. Sampai bertemu!',
      'category': 'Kampus',
      'isImportant': true,
    },
    {
      'id': 'volunteer',
      'title': 'Pendaftaran relawan dibuka',
      'details': 'Pendaftaran relawan dibuka sampai Jumat.',
      'category': 'Komunitas',
      'isImportant': false,
    },
    {
      'id': 'class-material',
      'title': 'Materi kelas baru tersedia',
      'details': 'Materi kelas sudah tersedia.',
      'category': 'Pendidikan',
      'isImportant': false,
    },
  ];
  for (var index = 0; index < items.length; index++) {
    final item = items[index];
    final id = item.remove('id') as String;
    await firestore.collection('announcements').doc(id).set({
      ...item,
      'authorId': 'student-1',
      'status': 'published',
      'createdAt': now.subtract(Duration(minutes: index)),
    });
  }

  final auth = AuthRepository(
    MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'student-1', email: 'student@example.com'),
    ),
  );
  await auth.restoreSession();
  return (auth, firestore);
}

Future<void> _pumpApp(
  WidgetTester tester,
  AuthRepository auth,
  FakeFirebaseFirestore firestore,
) async {
  SharedPreferences.setMockInitialValues({});
  await (await SharedPreferences.getInstance()).remove('app_language');
  await tester.pumpWidget(
    RightTimeApp(
      authRepository: auth,
      rightTimeRepository: RightTimeRepository(firestore, auth),
      chatRepository: ChatRepository(firestore, auth),
      profileRepository: ProfileRepository(firestore),
    ),
  );
  await tester.pumpAndSettle();
}
