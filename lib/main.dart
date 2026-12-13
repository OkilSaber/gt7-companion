import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'providers/app_provider.dart';
import 'screens/collection_screen.dart';
import 'screens/dealer_cars_screen.dart';
import 'screens/pit_board_screen.dart';
import 'services/background_service.dart';
import 'services/notification_service.dart';
import 'theme/hud_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Hud.background,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  _registerFontLicenses();

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider()..init(),
      child: const GT7App(),
    ),
  );

  // Platform setup runs after runApp so a slow or failing plugin can't leave
  // the user staring at a blank screen. Both calls swallow their own errors.
  unawaited(_initPlatformServices());
}

/// The bundled fonts are OFL: surface their licenses on the licenses page.
void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (pkg, file) in const [
      ('Chakra Petch', 'assets/licenses/ChakraPetch-OFL.txt'),
      ('JetBrains Mono', 'assets/licenses/JetBrainsMono-OFL.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([pkg], await rootBundle.loadString(file));
    }
  });
}

Future<void> _initPlatformServices() async {
  try {
    await NotificationService.init();
  } catch (e) {
    debugPrint('GT7 notification init failed: $e');
  }
  await BackgroundService.init();
}

class GT7App extends StatelessWidget {
  const GT7App({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.select<AppProvider, Locale?>((p) => p.locale);
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: Hud.theme,
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const MainScaffold(),
    );
  }
}

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> with WidgetsBindingObserver {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Ask for notification permission once the UI is visible, so the OS
    // dialog appears over the app rather than over a blank startup screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(NotificationService.requestPermission());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(context.read<AppProvider>().onResume());
    }
  }

  static const _screens = [
    PitBoardScreen(),
    DealerCarsScreen(section: DealerSection.used),
    DealerCarsScreen(section: DealerSection.legend),
    CollectionScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: HudNavBar(
        selectedIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        items: [
          (Icons.speed_rounded, l10n.navPitBoard),
          (Icons.directions_car_outlined, l10n.navUsed),
          (Icons.workspace_premium_outlined, l10n.navLegend),
          (Icons.garage_outlined, l10n.navGarage),
        ],
      ),
    );
  }
}

/// Flat bottom bar: hairline on top, lime for the selected tab only.
class HudNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final List<(IconData, String)> items;

  const HudNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Hud.background,
        border: Border(top: BorderSide(color: Hud.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavButton(
                    icon: items[i].$1,
                    label: items[i].$2,
                    selected: i == selectedIndex,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? Hud.accent : Hud.muted;
    final duration = Hud.motion(context, 180);
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        highlightShape: BoxShape.rectangle,
        containedInkWell: true,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: color),
              duration: duration,
              builder: (_, c, __) => Icon(icon, size: 22, color: c),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: duration,
              style: Theme.of(context).textTheme.labelSmall!.copyWith(
                fontSize: 11,
                color: color,
                letterSpacing: 0.2,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}
