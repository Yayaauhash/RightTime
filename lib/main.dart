import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'repositories/auth_repository.dart';
import 'repositories/chat_repository.dart';
import 'repositories/chat_media_repository.dart';
import 'repositories/profile_repository.dart';
import 'repositories/righttime_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AuthRepository? authRepository;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    authRepository = AuthRepository(FirebaseAuth.instance);
    await authRepository.restoreSession();
    final firestore = FirebaseFirestore.instance;
    final chatRepository = ChatRepository(firestore, authRepository);
    final profileRepository = ProfileRepository(firestore);
    final supabaseUrl = const String.fromEnvironment('SUPABASE_URL');
    final supabasePublishableKey =
        const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
    final chatMediaRepository =
        supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty
            ? ChatMediaRepository(
                authRepository: authRepository,
                supabaseUrl: supabaseUrl,
                publishableKey: supabasePublishableKey,
              )
            : null;
    runApp(
      RightTimeApp(
        authRepository: authRepository,
        rightTimeRepository: RightTimeRepository(
          firestore,
          authRepository,
        ),
        chatRepository: chatRepository,
        chatMediaRepository: chatMediaRepository,
        profileRepository: profileRepository,
      ),
    );
  } on StateError catch (error) {
    authRepository?.dispose();
    runApp(_StartupErrorApp(message: error.message.toString()));
  } on UnsupportedError catch (error) {
    authRepository?.dispose();
    runApp(_StartupErrorApp(message: error.message.toString()));
  } on FirebaseException catch (error) {
    authRepository?.dispose();
    runApp(
      _StartupErrorApp(
        message: error.message ?? 'Firebase gagal diinisialisasi.',
      ),
    );
  } catch (error) {
    authRepository?.dispose();
    runApp(
      _StartupErrorApp(
        message: 'Firebase gagal diinisialisasi: $error',
      ),
    );
  }
}

class _StartupErrorApp extends StatelessWidget {
  const _StartupErrorApp({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'RightTime',
        theme: AppTheme.light,
        home: Scaffold(
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.cloud_off_outlined,
                        size: 42,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Backend belum siap',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$message\n\nJalankan flutterfire configure, aktifkan '
                        'Email/Password Authentication, lalu deploy '
                        'firestore.rules.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        debugShowCheckedModeBanner: false,
      );
}
