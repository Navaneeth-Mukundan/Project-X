import 'package:flutter/material.dart';
import 'core/theme/theme.dart';
import 'features/gallery/gallery_screen.dart';

class ProjectXApp extends StatelessWidget {
  const ProjectXApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Project X',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        themeMode: ThemeMode.dark,
        darkTheme: buildTheme(),
        home: const GalleryScreen(),
      );
}
