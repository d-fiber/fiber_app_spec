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

import 'package:fiber_app_spec/src/fields/field_spec.dart';
import 'package:fiber_app_spec/src/platforms/platform_family.dart';
import 'package:fiber_app_spec/src/spec/checking/context/check_context.dart';
import 'package:fiber_app_spec/src/spec/checking/fields/field_checker.dart';
import 'package:fiber_app_spec/src/spec/problems/spec_problem_code.dart';
import 'package:fiber_app_spec/src/widgets/slot_spec.dart';
import 'package:fiber_app_spec/src/widgets/variants/variant_source.dart';
import 'package:fiber_app_spec/src/widgets/variants/widget_variants_spec.dart';
import 'package:meta/meta.dart';

/// Checks what a widget and a component both declare: their variants, slots, content and parameters.
@internal
final class BuildableChecker {
  final CheckContext _context;

  /// A checker that collects into [_context].
  const BuildableChecker(this._context);

  /// Checks [variants], written at [path]: where they come from and their axes.
  void variants(WidgetVariantsSpec? variants, {required String path}) {
    if (variants == null) return;
    _source(variants, path: path);
    _context.unique(variants.axes.map((axis) => axis.name), path: '$path.variants.axes');
    for (final axis in variants.axes) {
      _context.unique(axis.values, path: '$path.variants.axes[${axis.name}].values');
      if (axis.defaultValue case final value? when !axis.values.contains(value)) {
        _context.add(
          SpecProblemCode.unknownMember,
          path: '$path.variants.axes[${axis.name}]',
          message: 'takes "$value" by default, not one of its values.',
        );
      }
    }
  }

  /// Checks the [slots], [content] and [parameters] written at [path] by an owner written for [families].
  void parameters({
    required String path,
    required List<PlatformFamily> families,
    required List<SlotSpec> slots,
    required List<FieldSpec> content,
    required List<FieldSpec> parameters,
  }) {
    _context.unique(<String>[
      for (final slot in slots) slot.name,
      for (final field in content) field.name,
      for (final field in parameters) field.name,
    ], path: '$path.parameters');
    for (final slot in slots) {
      for (final name in slot.accepts) {
        if (!_context.index.isBuildable(name)) {
          _context.add(
            SpecProblemCode.unknownWidget,
            path: '$path.slots[${slot.name}]',
            message: 'accepts an unknown widget, "$name".',
          );
        }
      }
    }
    final fields = FieldChecker(_context);
    fields.check(content, path: '$path.content', owner: families, isUniqueChecked: false);
    fields.check(parameters, path: '$path.parameters', owner: families, isUniqueChecked: false);
  }

  void _source(WidgetVariantsSpec variants, {required String path}) {
    switch (variants.source) {
      case VariantSource.tokens:
        final tokens = variants.tokens;
        if (tokens == null || !_context.index.isTokenGroup(tokens)) {
          _context.add(
            SpecProblemCode.unknownToken,
            path: '$path.variants',
            message: 'takes its variants from no part or group of the theme.',
          );
        }
        if (variants.parameter == null) {
          _context.add(
            SpecProblemCode.unknownMember,
            path: '$path.variants',
            message: 'names no parameter its tokens set.',
          );
        }
      case VariantSource.icons:
        if (variants.parameter == null) {
          _context.add(
            SpecProblemCode.unknownMember,
            path: '$path.variants',
            message: 'names no parameter its icons set.',
          );
        }
      case VariantSource.catalogue:
        break;
    }
  }
}
