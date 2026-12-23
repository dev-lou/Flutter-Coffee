import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'widgets/editorial_backdrop.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: BrewAndCo()));
}

class BrewAndCo extends StatelessWidget {
  const BrewAndCo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'LOU.',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
      // Shared textured canvas + centered app shell capped at 640px so the
      // layout stays phone-proportioned on tablets and desktops.
      builder: (context, child) => EditorialBackdrop(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
