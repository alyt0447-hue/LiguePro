import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/auth/auth_controller.dart';
import 'core/router/app_router.dart';
import 'core/supabase/supabase_client.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize(); // no-op si clés absentes
  runApp(const LigueProApp());
}

class LigueProApp extends StatelessWidget {
  const LigueProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthController()..init(),
      child: const _LigueProMaterialApp(),
    );
  }
}

class _LigueProMaterialApp extends StatelessWidget {
  const _LigueProMaterialApp();

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthController>();
    final router = AppRouter(auth).router;

    return MaterialApp.router(
      title: 'LiguePro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      routerConfig: router,
    );
  }
}
