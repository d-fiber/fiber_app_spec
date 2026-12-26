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
import 'package:fiber_app_spec/src/platforms/platform_family.dart';
import 'package:fiber_app_spec/src/spec/problems/spec_problem_code.dart';
import 'package:fiber_app_spec/src/standards/standard_codes.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:meta/meta.dart';

/// Checks one value of a catalogue: how it is written per platform, what it names in the description, the parts of
/// the theme it builds and the motions it writes by hand.
@internal
final class CatalogueValueChecker {
  static final RegExp _partInstance = RegExp(r'\bconst\s+([A-Z][A-Za-z0-9]*)\s*\(\s*\)');
  static final RegExp _literalMotion = RegExp(r'\b(Duration|Cubic|SpringDescription)\s*\(');
  final CatalogueContext _context;

  /// A checker that collects into [_context].
  const CatalogueValueChecker(this._context);

  /// Checks [object], written at [path] where a [type] is expected.
  void object({required ObjectStandard object, required String path, required String type}) {
    if (object.type != type) {
      _context.add(
        code: SpecProblemCode.unknownType,
        path: path,
        message: 'builds ${object.type}, where $type is expected.',
      );
    }
    standard(value: object, path: path);
    _motion(value: object, path: path);
  }

  /// Checks [value], written at [path], as a value of the description, and finds the parts of the theme it builds.
  void standard({required StandardValue value, required String path}) {
    _context.specChecker
        .standardProblems(path: path, standard: value, families: <PlatformFamily>[_context.family])
        .forEach(_context.sink.addProblem);
    for (final code in codesOf(value)) {
      for (final match in _partInstance.allMatches(code)) {
        final className = match.group(1)!;
        if (_isPartClass(className)) {
          _context.add(
            code: SpecProblemCode.partInstance,
            path: path,
            message: 'builds $className in "$code": read the token through Theme.',
          );
        }
      }
    }
  }

  /// Finds each value under [path] not written once per platform of the family, around a value that is neither an
  /// object nor a list.
  void platformMaps({required StandardValue value, required String path}) {
    switch (value) {
      case ObjectStandard(:final positional, :final fields):
        for (var index = 0; index < positional.length; index++) {
          platformMaps(value: positional[index], path: '$path.positional[$index]');
        }
        for (final MapEntry(:key, :value) in fields.entries) {
          platformMaps(value: value, path: '$path.$key');
        }
      case ListStandard(:final items):
        for (var index = 0; index < items.length; index++) {
          platformMaps(value: items[index], path: '$path[$index]');
        }
      case PlatformMapStandard() when _context.family == PlatformFamily.web:
        _onWeb(path);
      case PlatformMapStandard(:final values):
        _platformMap(values: values, path: path);
      default:
        if (_context.platforms.isNotEmpty) {
          final names = _context.platforms.map((platform) => platform.name).join(', ');
          _context.add(
            code: SpecProblemCode.missingPlatformMap,
            path: path,
            message: 'is written once, where ${_context.family.name} takes it for $names.',
          );
        }
        _nestedMaps(value: value, path: path);
    }
  }

  void _platformMap({required Map<String, StandardValue> values, required String path}) {
    final platforms = _context.platforms;
    for (final platform in platforms) {
      if (!values.containsKey(platform.name)) {
        _context.add(
          code: SpecProblemCode.missingPlatform,
          path: path,
          message: 'gives no value for ${platform.name}.',
        );
      }
    }
    for (final MapEntry(:key, :value) in values.entries) {
      final platformPath = '$path.$key';
      if (!platforms.any((platform) => platform.name == key)) {
        _context.add(
          code: SpecProblemCode.unknownPlatform,
          path: platformPath,
          message: 'names "$key", which is not a platform of ${_context.family.name}.',
        );
        continue;
      }
      if (value is ObjectStandard || value is ListStandard) {
        _context.add(
          code: SpecProblemCode.platformMapOnStructure,
          path: platformPath,
          message: 'is an object or a list: write each of its values per platform instead.',
        );
        continue;
      }
      _nestedMaps(value: value, path: platformPath);
    }
  }

  void _nestedMaps({required StandardValue value, required String path}) {
    if (value is PlatformMapStandard) {
      if (_context.family == PlatformFamily.web) {
        _onWeb(path);
      } else {
        _context.add(
          code: SpecProblemCode.nestedPlatformMap,
          path: path,
          message: 'is written per platform inside a value: write it around it.',
        );
      }
      return;
    }
    for (final child in value.children) {
      _nestedMaps(value: child, path: path);
    }
  }

  void _onWeb(String path) => _context.add(
    code: SpecProblemCode.platformMapOnWeb,
    path: path,
    message: 'is written per platform, where the web takes one value.',
  );

  void _motion({required StandardValue value, required String path}) {
    switch (value) {
      case DurationStandard():
        _context.add(
          code: SpecProblemCode.literalMotion,
          path: path,
          message: 'writes a duration by hand: name a token of durations.',
        );
      case CubicStandard():
        _context.add(
          code: SpecProblemCode.literalMotion,
          path: path,
          message: 'writes a curve by hand: name a token of easings.',
        );
      case CodeStandard(:final code) when _literalMotion.hasMatch(code):
        _context.add(
          code: SpecProblemCode.literalMotion,
          path: path,
          message: 'writes a motion by hand in "$code": name a token of the theme.',
        );
      default:
        break;
    }
    for (final child in value.children) {
      _motion(value: child, path: path);
    }
  }

  bool _isPartClass(String className) {
    for (final part in _context.spec.themeParts) {
      if (part.className == className || part.baseClass == className) return true;
      for (final group in part.groups) {
        if (group.className == className || group.baseClass == className) return true;
      }
    }
    return false;
  }
}
