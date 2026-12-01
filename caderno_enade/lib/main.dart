import 'package:flutter/material.dart';

import 'data/question_bank.dart';
import 'screens/home_screen.dart';
import 'state/attempt_store.dart';
import 'state/history_store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final bank = await QuestionBank.load();
  final store = AttemptStore();
  await store.load();
  final history = HistoryStore();
  await history.load();

  runApp(CadernoEnadeApp(store: store, bank: bank, history: history));
}

class CadernoEnadeApp extends StatelessWidget {
  final AttemptStore store;
  final QuestionBank bank;
  final HistoryStore history;

  const CadernoEnadeApp({
    super.key,
    required this.store,
    required this.bank,
    required this.history,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Caderno Enade',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: HomeScreen(store: store, bank: bank, history: history),
    );
  }
}
