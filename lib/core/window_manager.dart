import 'dart:io';
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

/// Handles stable desktop window lifecycle management using only the official window_manager.
class AppWindowManager {
  /// Initializes the primary monitor's window attributes (min size, title, etc.)
  static Future<void> initializeMainWindow() async {
    await windowManager.ensureInitialized();

    WindowOptions windowOptions = const WindowOptions(
      size: Size(1280, 800),
      minimumSize: Size(1024, 768),
      center: true,
      title: "Invigilator Exam Control Dashboard",
    );

    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  /// Spawns a completely isolated secondary instance of the application
  /// dedicated to the Classroom TV display.
  static Future<void> spawnClassroomWindow() async {
    // Get the path to the currently running executable (invigilator_2026.exe)
    final String executablePath = Platform.resolvedExecutable;

    // Launch a brand new process of the exact same app, passing 'multi_window'
    // as an argument so main.dart knows to boot it straight to the classroom screen!
    await Process.start(
      executablePath,
      ['multi_window', 'classroom_view'],
      mode: ProcessStartMode
          .detached, // Runs independently so closing dashboard doesn't crash it instantly
    );
  }

  /// Sets up specific layout rules for the Classroom Window when it boots
  static Future<void> configureClassroomWindowAesthetics() async {
    await windowManager.ensureInitialized();
    await windowManager.setTitle("Classroom Exam Display");

    // For V1, center it. In V2, we can instruct it to automatically
    // project directly onto the coordinates of Monitor 2!
    await windowManager.setSize(const Size(1024, 768));
    await windowManager.center();
    await windowManager.show();
  }
}
