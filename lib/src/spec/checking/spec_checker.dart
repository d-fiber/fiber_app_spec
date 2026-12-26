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

import 'package:fiber_app_spec/src/app/app_spec.dart';
import 'package:fiber_app_spec/src/platforms/platform_family.dart';
import 'package:fiber_app_spec/src/spec/checking/context/check_context.dart';
import 'package:fiber_app_spec/src/spec/checking/context/problem_sink.dart';
import 'package:fiber_app_spec/src/spec/checking/context/spec_index.dart';
import 'package:fiber_app_spec/src/spec/checking/rules/spec_rule.dart';
import 'package:fiber_app_spec/src/spec/checking/standards/standard_checker.dart';
import 'package:fiber_app_spec/src/spec/problems/spec_problem.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:fiber_app_spec/src/theme/theme_part_spec.dart';
import 'package:fiber_app_spec/src/values/enums/enum_spec.dart';
import 'package:fiber_app_spec/src/values/value_spec.dart';
import 'package:fiber_app_spec/src/widgets/components/component_spec.dart';
import 'package:fiber_app_spec/src/widgets/facets/facet_spec.dart';
import 'package:fiber_app_spec/src/widgets/styles/style_spec.dart';
import 'package:fiber_app_spec/src/widgets/widget_spec.dart';
import 'package:meta/meta.dart';

/// Finds what does not hold together in the content of a description, one rule after the other.
@internal
final class SpecChecker {
  /// The rules a description is checked for, in the order their problems are reported.
  static const List<SpecRule> rules = <SpecRule>[
    UniqueNamesRule(),
    FacetsRule(),
    ValuesRule(),
    EnumsRule(),
    StylesRule(),
    WidgetsRule(),
    ThemePartsRule(),
    ComponentsRule(),
    AppRule(),
  ];
  final SpecIndex _index;

  /// A checker of the given content.
  SpecChecker({
    required List<FacetSpec> facets,
    required List<StyleSpec> styles,
    required List<WidgetSpec> widgets,
    required List<ThemePartSpec> themeParts,
    required List<ValueSpec> values,
    required List<EnumSpec> enums,
    List<ComponentSpec> components = const <ComponentSpec>[],
    List<String> states = const <String>[],
    AppSpec app = const AppSpec(),
  }) : _index = SpecIndex(
         facets: facets,
         styles: styles,
         widgets: widgets,
         themeParts: themeParts,
         values: values,
         enums: enums,
         components: components,
         states: states,
         app: app,
       );

  /// Every problem of the content, in the order of the description.
  List<SpecProblem> check() {
    final context = _newContext();
    for (final rule in rules) {
      rule.check(context);
    }
    return context.sink.problems;
  }

  /// The problems of [standard], written at [path] for [families]: the tokens it names, the types it builds and the
  /// fields it gives them, as for a standard value of the description.
  List<SpecProblem> standardProblems({
    required String path,
    required StandardValue standard,
    List<PlatformFamily> families = const <PlatformFamily>[],
  }) {
    final context = _newContext();
    StandardChecker(context).check(standard: standard, path: path, families: families);
    return context.sink.problems;
  }

  CheckContext _newContext() => CheckContext(index: _index, sink: ProblemSink());
}
