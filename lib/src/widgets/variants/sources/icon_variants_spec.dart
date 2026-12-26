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

part of '../widget_variants_spec.dart';

/// One constructor per icon of the family, which sets the raw widget's [parameter] to the icon:
///
/// ```dart
/// const IconVariantsSpec(parameter: 'icon'); // Icon.checkmark(...) for FamilyIcons.checkmark
/// ```
final class IconVariantsSpec extends WidgetVariantsSpec {
  /// The parameter of the raw widget each variant sets, such as `icon` for `RawIcon`.
  final String parameter;

  /// One variant per icon of the family, each setting [parameter].
  const IconVariantsSpec({required this.parameter, super.unnamed, super.axes});

  @override
  String get sourceName => 'icons';

  @override
  Map<String, Object?> get _sourceJson => <String, Object?>{'parameter': parameter};

  @override
  void props(ParityProps props) {
    super.props(props);
    props.value(name: 'parameter', value: parameter);
  }
}
