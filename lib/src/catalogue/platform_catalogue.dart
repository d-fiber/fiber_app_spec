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
import 'package:fiber_app_spec/src/catalogue/widgets/family_widget.dart';
import 'package:fiber_app_spec/src/platforms/host_platform.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:fiber_parity/fiber_parity.dart';

/// The widget catalogue of a family as one of its platforms takes it: each value written per platform replaced by
/// the one of [platform], so that its theme and its widgets hold plain values, ready to be written as Dart.
///
/// `FamilyCatalogue.resolvedFor` gives it. A tool that generates the theme and the widgets of an app resolves the
/// catalogue once per platform of the family, and writes one piece of code for the platforms whose values are equal:
///
/// ```dart
/// final mobile = FamilyCatalogue.parse(mobileText);
/// final android = mobile.resolvedFor(HostPlatform.android);
/// final ios = mobile.resolvedFor(HostPlatform.ios);
/// android.widgets['Button'] == ios.widgets['Button']; // true when both platforms give the same values
/// ```
final class PlatformCatalogue with Parity {
  /// The version of the catalogue it comes from, such as `2026.12.1`.
  final String version;

  /// The platform whose values it holds.
  final HostPlatform platform;

  /// The values of the parts of the theme on [platform], by the name of their part, then by their path in the part.
  final Map<String, Map<String, StandardValue>> theme;

  /// The generated widgets with the values of [platform], by their name, in the order their files are written.
  final Map<String, FamilyWidget> widgets;

  /// The catalogue of [platform] at [version].
  const PlatformCatalogue({
    required this.version,
    required this.platform,
    this.theme = const <String, Map<String, StandardValue>>{},
    this.widgets = const <String, FamilyWidget>{},
  });

  @override
  void props(ParityProps props) => props
    ..value(name: 'version', value: version)
    ..value(name: 'platform', value: platform)
    ..value(name: 'theme', value: theme)
    ..value(name: 'widgets', value: widgets);
}
