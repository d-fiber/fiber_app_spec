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

import 'package:fiber_app_spec/src/fields/defaults/spec_default.dart';
import 'package:fiber_app_spec/src/fields/field_spec.dart';
import 'package:fiber_app_spec/src/platforms/availability.dart';
import 'package:fiber_app_spec/src/platforms/host_platform.dart';
import 'package:fiber_app_spec/src/platforms/platform_family.dart';
import 'package:fiber_app_spec/src/spec/checking/context/check_context.dart';
import 'package:fiber_app_spec/src/spec/problems/spec_problem_code.dart';
import 'package:fiber_app_spec/src/types/type_spec.dart';
import 'package:meta/meta.dart';

/// Checks fields wherever they are written: their type, default, bounds, tokens and families.
@internal
final class FieldChecker {
  static const List<String> _numberTypes = <String>['int', 'double', 'num'];
  static const List<String> _wrapperTypes = <String>['States', 'StateValues', 'Responsive', 'List'];
  final CheckContext _context;

  /// A checker that collects into [_context].
  const FieldChecker(this._context);

  /// Checks [fields], written at [path] by an owner written for [owner] that declares [typeParameters].
  ///
  /// Their names are checked unique unless [isUniqueChecked] is false, for a place that checks them with other names.
  void check({
    required List<FieldSpec> fields,
    required String path,
    required List<PlatformFamily> owner,
    List<String> typeParameters = const <String>[],
    bool isUniqueChecked = true,
  }) {
    if (isUniqueChecked) _context.unique(names: fields.map((field) => field.name), path: '$path.fields');
    for (final field in fields) {
      final fieldPath = '$path.fields[${field.name}]';
      type(type: field.type, path: '$fieldPath.type', typeParameters: typeParameters);
      _default(field: field, path: fieldPath);
      _bounds(field: field, path: fieldPath);
      _tokens(field: field, path: fieldPath);
      _families(field: field, path: fieldPath, owner: owner);
    }
  }

  /// Checks that every name [type], written at [path], is made of is a known type or one of [typeParameters].
  void type({required TypeSpec type, required String path, List<String> typeParameters = const <String>[]}) {
    for (final name in type.names) {
      if (!_context.index.knownTypes.contains(name) && !typeParameters.contains(name)) {
        _context.add(
          code: SpecProblemCode.unknownType,
          path: path,
          message: '"${type.source}" names an unknown type, "$name".',
        );
      }
    }
  }

  /// Checks that each platform of [availability] where a setting does not fully work says what happens in [fallback].
  void availability({
    required String path,
    required Map<HostPlatform, Availability> availability,
    required Map<HostPlatform, String> fallback,
  }) {
    for (final MapEntry(key: platform, value: kind) in availability.entries) {
      if (kind != Availability.full && !fallback.containsKey(platform)) {
        _context.add(
          code: SpecProblemCode.missingFallback,
          path: '$path.fallback',
          message: 'does not say what happens on ${platform.name}, where it is ${kind.name}.',
        );
      }
    }
  }

  void _default({required FieldSpec field, required String path}) {
    final type = field.type;
    final name = type is NamedTypeSpec ? type.name : '';
    final reason = switch (field.defaultValue) {
      BoolDefault() when name != 'bool' => 'true or false',
      NumberDefault() when !_numberTypes.contains(name) => 'a number',
      EnumDefault(:final value) => _enumDefaultProblem(value: value, typeName: name),
      _ => null,
    };
    if (reason != null) {
      _context.add(
        code: SpecProblemCode.defaultMismatch,
        path: '$path.default',
        message: 'is $reason, which does not fit "${type.source}".',
      );
    }
  }

  String? _enumDefaultProblem({required String value, required String typeName}) =>
      switch (_context.index.enumNamed(typeName)) {
        null => 'the name "$value"',
        final type when type.valueNames.contains(value) => null,
        _ => '"$value", not a value of $typeName,',
      };

  void _bounds({required FieldSpec field, required String path}) {
    final isBounded = field.min != null || field.max != null || field.unit != null;
    if (!isBounded) return;
    if (!_isNumber(field.type)) {
      _context.add(
        code: SpecProblemCode.invalidBounds,
        path: path,
        message: 'has bounds or a unit, but "${field.type.source}" holds no number.',
      );
    }
    if (field case FieldSpec(:final num min, :final num max) when min > max) {
      _context.add(
        code: SpecProblemCode.invalidBounds,
        path: path,
        message: 'has a minimum of $min above its maximum of $max.',
      );
    }
  }

  bool _isNumber(TypeSpec type) {
    if (type is! NamedTypeSpec) return false;
    if (_numberTypes.contains(type.name)) return true;
    return _wrapperTypes.contains(type.name) && type.arguments.length == 1 && _isNumber(type.arguments.single);
  }

  void _tokens({required FieldSpec field, required String path}) {
    for (final token in field.tokens) {
      if (!_context.index.isTokenGroup(token)) {
        _context.add(
          code: SpecProblemCode.unknownToken,
          path: '$path.tokens',
          message: 'names an unknown part or group, "$token".',
        );
      }
    }
  }

  void _families({required FieldSpec field, required String path, required List<PlatformFamily> owner}) {
    for (final family in field.families ?? const <PlatformFamily>[]) {
      if (!owner.contains(family)) {
        _context.add(
          code: SpecProblemCode.familyOutsideOwner,
          path: '$path.families',
          message: 'names ${family.name}, which its owner is not written for.',
        );
      }
    }
  }
}
