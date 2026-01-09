import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_config.dart';
import 'ui/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );

  runApp(const LuiansBloodApp()); //root
}

class LuiansBloodApp extends StatelessWidget {
  const LuiansBloodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "LuiansBlood",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.red,
      ),
      home: const AuthGate(),
    );
  }
}
