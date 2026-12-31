import 'dart:isolate';
import 'package:flutter/services.dart';

import 'package:vellio/services/file_manager.dart';
import 'package:vellio/services/onboarding_data_manager.dart';

class BackgroundUpdates {
  void settingsData(List<dynamic> args) async {
    final SendPort sendPort = args[0] as SendPort;
    final RootIsolateToken token = args[1] as RootIsolateToken;
    BackgroundIsolateBinaryMessenger.ensureInitialized(token);
    final OnboardingDataManager dataManager = OnboardingDataManager();
    final FileManager fileManager = FileManager(
      fileName: "stn-dt",
      keyName: "stn-key",
    );
    while (true) {
      final Map<String, dynamic> settingsData =
          await fileManager.readFile() ?? {};
      Map<String, dynamic> userData = await dataManager.readFile() ?? {};
      final String payload =
          "${settingsData["currency_value"] ?? "standard"}--${userData["balance"] ?? 0.00}";
      sendPort.send(payload);
      await Future.delayed(Duration(seconds: 1));
    }
  }
}
