// Copyright (C) 2026 Fiber
//
// All rights reserved. This script, including its code and logic, is the
// exclusive property of Fiber. Redistribution, reproduction,
// or modification of any part of this script is strictly prohibited
// without prior written permission from Fiber.
//
// Conditions of use:
// - The code may not be copied, duplicated, or used, in whole or in part,
//   for any purpose without explicit authorization.
// - Redistribution of this code, with or without modification, is not
//   permitted unless expressly agreed upon by Fiber.
// - The name "Fiber" and any associated branding, logos, or
//   trademarks may not be used to endorse or promote derived products
//   or services without prior written approval.
//
// Disclaimer:
// THIS SCRIPT AND ITS CODE ARE PROVIDED "AS IS" WITHOUT WARRANTY OF ANY KIND,
// EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE, OR NON-INFRINGEMENT. IN NO EVENT SHALL
// Fiber BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL,
// EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING BUT NOT LIMITED TO LOSS OF USE,
// DATA, PROFITS, OR BUSINESS INTERRUPTION) ARISING OUT OF OR RELATED TO THE USE
// OR INABILITY TO USE THIS SCRIPT, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
//
// Unauthorized copying or reproduction of this script, in whole or in part,
// is a violation of applicable intellectual property laws and will result
// in legal action.

import 'package:fiber_app_spec/src/platforms/platform_family.dart';

/// A system a Fiber app runs on, named to say where a setting works and what each platform of a family is given.
///
/// The description uses platforms for availability, fallbacks, minimum versions and native targets, and the widget
/// catalogue of a family writes each of its values once per platform of the family:
///
/// ```dart
/// HostPlatform.android.family; // PlatformFamily.mobile
/// HostPlatform.of(PlatformFamily.desktop); // [macos, windows, linux]
/// ```
enum HostPlatform {
  /// iOS and iPadOS.
  ios(PlatformFamily.mobile),

  /// Android.
  android(PlatformFamily.mobile),

  /// macOS.
  macos(PlatformFamily.desktop),

  /// Windows.
  windows(PlatformFamily.desktop),

  /// Linux, on X11 or Wayland.
  linux(PlatformFamily.desktop),

  /// Chrome, Edge and the other browsers built on Chromium.
  chromium(PlatformFamily.web),

  /// Firefox.
  firefox(PlatformFamily.web),

  /// Safari.
  safari(PlatformFamily.web);

  /// The family the platform belongs to.
  final PlatformFamily family;

  const HostPlatform(this.family);

  /// The platforms of [family], in their order.
  static List<HostPlatform> of(PlatformFamily family) => <HostPlatform>[
    for (final platform in values)
      if (platform.family == family) platform,
  ];

  /// The platforms a widget catalogue of [family] writes each value for, in the order it writes them: `android` and
  /// `ios` for mobile, `macos`, `windows` and `linux` for desktop, and none for the web, whose values are written once.
  ///
  /// ```dart
  /// HostPlatform.keysOf(PlatformFamily.mobile); // [android, ios]
  /// ```
  static List<HostPlatform> keysOf(PlatformFamily family) => switch (family) {
    PlatformFamily.mobile => const <HostPlatform>[android, ios],
    PlatformFamily.desktop => const <HostPlatform>[macos, windows, linux],
    PlatformFamily.web => const <HostPlatform>[],
  };
}
