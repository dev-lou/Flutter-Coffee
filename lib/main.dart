import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://fxroyjikzszqdcucggah.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZ4cm95amlrenN6cWRjdWNnZ2FoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ2Njk3NjYsImV4cCI6MjA5MDI0NTc2Nn0.yNkQAheNF3nB7PEzM5sXwFx_uFwLSbx7NryxXhtO17U',
  );

  runApp(const ProviderScope(child: BrewAndCo()));
}

class BrewAndCo extends StatelessWidget {
  const BrewAndCo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'LOU.',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: appRouter,
    );
  }
}
