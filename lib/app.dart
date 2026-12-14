import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/localization/app_locale_controller.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_screen.dart';
import 'features/home/home_screen.dart';
import 'repositories/auth_repository.dart';
import 'repositories/chat_repository.dart';
import 'repositories/chat_media_repository.dart';
import 'repositories/nearby_repository.dart';
import 'repositories/profile_repository.dart';
import 'repositories/righttime_repository.dart';

class RightTimeApp extends StatelessWidget {
  const RightTimeApp({
    required this.authRepository,
    required this.rightTimeRepository,
    this.chatRepository,
    this.chatMediaRepository,
    this.profileRepository,
    super.key,
  });

  final AuthRepository authRepository;
  final RightTimeRepository rightTimeRepository;
  final ChatRepository? chatRepository;
  final ChatMediaRepository? chatMediaRepository;
  final ProfileRepository? profileRepository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppLocaleController()),
        ChangeNotifierProvider<AuthRepository>.value(value: authRepository),
        Provider<RightTimeRepository>.value(value: rightTimeRepository),
        if (chatRepository != null)
          Provider<ChatRepository>.value(value: chatRepository!),
        Provider<ChatMediaRepository?>.value(value: chatMediaRepository),
        if (profileRepository != null)
          Provider<ProfileRepository>.value(value: profileRepository!),
        if (profileRepository != null)
          Provider<NearbyRepository>.value(
            value: NearbyRepository(profileRepository!, authRepository),
          ),
      ],
      child: Consumer<AppLocaleController>(
        builder: (context, localeController, _) => MaterialApp(
          title: 'RightTime',
          locale: localeController.locale,
          supportedLocales: const [Locale('id'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          home: AnimatedBuilder(
            animation: authRepository,
            builder: (context, _) => authRepository.currentUser == null
                ? AuthScreen(authRepository: authRepository)
                : HomeScreen(
                    authRepository: authRepository,
                    repository: rightTimeRepository,
                    chatRepository: chatRepository,
                    profileRepository: profileRepository,
                  ),
          ),
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}
