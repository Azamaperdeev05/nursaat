import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/app_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/tasbih_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();

  final appProvider = AppProvider();
  await appProvider.init();

  final chatProvider = ChatProvider();
  await chatProvider.init();

  final tasbihProvider = TasbihProvider();
  await tasbihProvider.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appProvider),
        ChangeNotifierProvider.value(value: chatProvider),
        ChangeNotifierProvider.value(value: tasbihProvider),
      ],
      child: const NurSaatApp(),
    ),
  );
}
