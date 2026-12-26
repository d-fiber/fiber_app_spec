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

import 'package:fiber_app_spec/src/app/settings/setting_spec.dart';
import 'package:fiber_app_spec/src/platforms/platform_family.dart';
import 'package:fiber_app_spec/src/spec/checking/context/check_context.dart';
import 'package:fiber_app_spec/src/spec/checking/documents/buildable_checker.dart';
import 'package:fiber_app_spec/src/spec/checking/documents/node_checker.dart';
import 'package:fiber_app_spec/src/spec/checking/fields/field_checker.dart';
import 'package:fiber_app_spec/src/spec/problems/spec_problem_code.dart';
import 'package:fiber_app_spec/src/values/value_spec.dart';
import 'package:meta/meta.dart';

part 'app_rule.dart';
part 'components_rule.dart';
part 'enums_rule.dart';
part 'facets_rule.dart';
part 'styles_rule.dart';
part 'theme_parts_rule.dart';
part 'unique_names_rule.dart';
part 'values_rule.dart';
part 'widgets_rule.dart';

/// One concern a description is checked for, such as its styles or its theme parts.
///
/// The family is closed: `SpecChecker` runs each of its rules in their order, so that the problems come in the order
/// of the description.
@internal
sealed class SpecRule {
  /// A rule.
  const SpecRule();

  /// Collects into [context] every problem of the description this rule finds.
  void check(CheckContext context);
}
