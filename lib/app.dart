import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/products/presentation/screens/product_list_screen.dart';
import 'features/theme/presentation/providers/theme_provider.dart';

class MiniShopApp extends StatelessWidget {
  const MiniShopApp({super.key});

  @override
  Widget build(BuildContext context) => Consumer<ThemeProvider>(
        builder: (_, theme, __) => MaterialApp(
          title: 'Mini Shop',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: theme.dark ? ThemeMode.dark : ThemeMode.light,
          home: const ProductListScreen(),
        ),
      );
}
