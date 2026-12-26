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

import 'package:fiber_app_spec/src/catalogue/checking/context/catalogue_context.dart';
import 'package:fiber_app_spec/src/catalogue/checking/rules/catalogue_rule.dart';
import 'package:fiber_app_spec/src/catalogue/widgets/family_widget.dart';
import 'package:fiber_app_spec/src/platforms/platform_family.dart';
import 'package:fiber_app_spec/src/spec/problems/spec_problem.dart';
import 'package:fiber_app_spec/src/spec/spec.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:meta/meta.dart';

/// Finds what does not fit a description in the catalogue of one family, one rule after the other.
@internal
final class CatalogueChecker {
  /// The rules a catalogue is checked for, in the order their problems are reported: its theme first, then its
  /// widgets.
  static const List<CatalogueRule> rules = <CatalogueRule>[ThemeValuesRule(), WidgetValuesRule()];

  final Spec _spec;
  final PlatformFamily _family;
  final Map<String, Map<String, StandardValue>> _theme;
  final Map<String, FamilyWidget> _widgets;

  /// A checker of [_theme] and [_widgets], the catalogue of [_family], against [_spec].
  const CatalogueChecker({required this._spec, required this._family, required this._theme, required this._widgets});

  /// Every problem of the catalogue, its theme first, then its widgets in their order.
  List<SpecProblem> check() {
    final context = CatalogueContext(spec: _spec, family: _family, theme: _theme, widgets: _widgets);
    for (final rule in rules) {
      rule.check(context);
    }
    return context.sink.problems;
  }
}
