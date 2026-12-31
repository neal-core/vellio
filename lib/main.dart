// import "package:flutter/material.dart";
import 'package:material_ui/material_ui.dart';
import "package:flutter_windowmanager_plus/flutter_windowmanager_plus.dart";
import "package:local_auth/local_auth.dart";
import "package:vellio/screens/dashboard_screen.dart";
import "package:vellio/screens/lock_screen.dart";
import "package:vellio/screens/name_input_screen.dart";
import "package:vellio/services/file_manager.dart";
import "package:vellio/services/onboarding_data_manager.dart";
import "package:vellio/themes/themes.dart";

final LocalAuthentication auth = LocalAuthentication();
Future<bool> authenticateUser() async {
  final bool biom = await auth.canCheckBiometrics;
  final canAuth = biom || await auth.isDeviceSupported();
  if (!canAuth) return true;
  try {
    return await auth.authenticate(
      localizedReason: "Authenticate to open Vellio",
      biometricOnly: false,
      sensitiveTransaction: true,
    );
  } catch (e) {
    return false;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final OnboardingDataManager datamanager = OnboardingDataManager();
  final userdata = await datamanager.readFile();
  final FileManager fileManager = FileManager(
    fileName: "stn-dt",
    keyName: "stn-key",
  );
  final Map<String, dynamic>? res = await fileManager.readFile();
  final data = res ?? {};
  late bool privacyMode = data['privacy_mode'] ?? false;
  bool syncComplete = userdata != null ? true : false;
  /*  if (syncComplete) {
    await SmsExecutor.initialize();
  }*/
  await FlutterWindowManagerPlus.setSecure(privacyMode);
  await FlutterWindowManagerPlus.addFlags(
    FlutterWindowManagerPlus.FLAG_KEEP_SCREEN_ON,
  );
  late bool appLock = data["app_lock"] ?? false;
  if (appLock) {
    bool authenticated = await authenticateUser();
    if (!authenticated) return;
  }

  runApp(MainScreen(syncComplete: syncComplete));
}

class MainScreen extends StatefulWidget {
  final bool syncComplete;
  const MainScreen({super.key, required this.syncComplete});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  bool _isAuthenticating = false;
  bool _isLocked = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.paused) {
      final FileManager fileManager = FileManager(
        fileName: "stn-dt",
        keyName: "stn-key",
      );
      final Map<String, dynamic> data = await fileManager.readFile();
      bool appLock = data["app_lock"] ?? false;
      if (appLock) {
        setState(() => _isLocked = true);
      }
    }
    if (state == AppLifecycleState.resumed && _isLocked && !_isAuthenticating) {
      _triggerReAuth();
    }
  }

  Future<void> _triggerReAuth() async {
    _isAuthenticating = true;
    bool authenticated = await authenticateUser();
    _isAuthenticating = false;
    if (authenticated) {
      setState(() => _isLocked = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotif,
      builder: (context, currentMode, child) {
        return MaterialApp(
          title: "Vellio",
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: currentMode,
          home: widget.syncComplete ? const Dashboard() : const NameInput(),
          initialRoute: '/',
          builder: (context, child) {
            return Stack(
              children: [
                child!,
                if (_isLocked)
                  Positioned.fill(child: LockScreen(onUnlock: _triggerReAuth)),
              ],
            );
          },
        );
      },
    );
  }
}
