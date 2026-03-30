import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/services/secure_storage_service.dart';
import 'data/services/auth_service.dart';
import 'data/repositories/vault_repository.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/passwords/providers/passwords_provider.dart';
import 'features/notes/providers/notes_provider.dart';
import 'features/cards/providers/cards_provider.dart';
import 'features/settings/providers/settings_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF1A2733),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final storage = SecureStorageService();
  final authService = AuthService(storage);
  final repository = VaultRepository(storage);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authService, storage),
        ),
        ChangeNotifierProvider.value(value: repository),
        ChangeNotifierProvider(create: (_) => PasswordsProvider(repository)),
        ChangeNotifierProvider(create: (_) => NotesProvider(repository)),
        ChangeNotifierProvider(create: (_) => CardsProvider(repository)),
        ChangeNotifierProvider(create: (_) => SettingsProvider(storage)),
      ],
      child: const VaultApp(),
    ),
  );
}
