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
import 'package:fiber_app_spec/src/catalogue/checking/values/catalogue_value_checker.dart';
import 'package:fiber_app_spec/src/catalogue/checking/widgets/editable_facets_checker.dart';
import 'package:fiber_app_spec/src/catalogue/widgets/editable_facet.dart';
import 'package:fiber_app_spec/src/catalogue/widgets/family_widget.dart';
import 'package:fiber_app_spec/src/fields/field_spec.dart';
import 'package:fiber_app_spec/src/spec/problems/spec_problem_code.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:fiber_app_spec/src/theme/theme_part_spec.dart';
import 'package:fiber_app_spec/src/widgets/variants/widget_variants_spec.dart';
import 'package:fiber_app_spec/src/widgets/widget_spec.dart';
import 'package:meta/meta.dart';

part 'theme_values_rule.dart';
part 'widget_values_rule.dart';

/// One part of a catalogue checked against a description, such as its theme or its widgets.
///
/// The family is closed: `CatalogueChecker` runs each of its rules in their order, so that the problems come in the
/// order of the catalogue.
@internal
sealed class CatalogueRule {
  /// A rule.
  const CatalogueRule();

  /// Collects into [context] every problem of the catalogue this rule finds.
  void check(CatalogueContext context);
}
