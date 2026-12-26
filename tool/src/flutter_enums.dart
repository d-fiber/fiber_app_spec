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

import 'dart:io';

import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:fiber_app_spec/fiber_app_spec.dart';

import 'fiber_app_reader.dart';

/// The enums of Flutter and of `dart:ui`, read from a Flutter SDK, so that the description lists the values of the
/// enums fiber_app takes from them, such as `Axis`.
final class FlutterEnums {
  /// The enums by name.
  final Map<String, EnumSpec> enums;

  const FlutterEnums._(this.enums);

  /// Reads the enums of the Flutter SDK at [root], the folder that holds `packages/flutter`.
  factory FlutterEnums.read(String root) {
    final folders = <String>['$root/packages/flutter/lib/src', '$root/bin/cache/pkg/sky_engine/lib/ui'];
    final enums = <String, EnumSpec>{};
    for (final path in folders) {
      final folder = Directory(path);
      if (!folder.existsSync()) throw ArgumentError.value(root, 'root', 'holds no $path');
      final files = folder.listSync(recursive: true).whereType<File>().where((file) => file.path.endsWith('.dart'));
      for (final file in files) {
        final unit = parseFile(path: file.absolute.path, featureSet: FeatureSet.latestLanguageVersion()).unit;
        for (final member in unit.declarations) {
          if (member is! EnumDeclaration) continue;
          final name = member.namePart.typeName.lexeme;
          if (name.startsWith('_')) continue;
          enums.putIfAbsent(
            name,
            () => EnumSpec(
              name: name,
              origin: EnumOrigin.external,
              doc: FiberAppReader.docOf(member.documentationComment),
              values: member.body.constants
                  .map(
                    (constant) => EnumValueSpec(
                      name: constant.name.lexeme,
                      doc: FiberAppReader.docOf(constant.documentationComment),
                    ),
                  )
                  .toList(),
            ),
          );
        }
      }
    }
    return FlutterEnums._(enums);
  }
}
