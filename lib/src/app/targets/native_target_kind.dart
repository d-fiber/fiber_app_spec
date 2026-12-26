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

/// How a native target is written, carried by `NativeTargetSpec.kind`.
enum NativeTargetKind {
  /// A key of a property list, such as `UILaunchScreen` in the `Info.plist` of iOS.
  plistKey,

  /// An attribute of an XML element, such as `android:screenOrientation` in the manifest of Android.
  xmlAttribute,

  /// An XML element, such as an `<item>` of a theme of Android.
  xmlElement,

  /// A key of a JSON file, such as `background_color` in the manifest of the web.
  jsonKey,

  /// A literal of C++ code, such as the size of the window in the runner of Windows.
  cppLiteral,

  /// A line of Swift or Kotlin code, such as `installSplashScreen()`.
  code,

  /// A set of an asset catalog of Apple systems, such as `AppIcon.appiconset`.
  assetSet,

  /// A whole file, such as an icon of Linux or an `.ico` of Windows.
  file,

  /// An element or an attribute of an HTML page, such as the loader of the web.
  htmlElement,

  /// A target of a kind this version does not know.
  other,
}
