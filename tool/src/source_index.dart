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

/// A declaration of a class, an enum or a mixin found in the sources of fiber_app.
final class SourceDeclaration {
  /// The name of the declaration.
  final String name;

  /// The file that holds it, from `lib/`, such as `src/values/design/stroke/stroke_side.dart`.
  final String file;

  /// The node of the declaration.
  final CompilationUnitMember node;

  /// A declaration [name] in [file].
  const SourceDeclaration({required this.name, required this.file, required this.node});
}

/// Every public class, enum and mixin of `lib/src` of a checkout of fiber_app, read without resolving anything.
final class SourceIndex {
  /// The declarations by name; a name declared in several files, such as `BaseFonts`, has several.
  final Map<String, List<SourceDeclaration>> declarations;

  /// The parsed files, from `lib/`.
  final Map<String, CompilationUnit> units;

  SourceIndex._({required this.declarations, required this.units});

  /// Reads every Dart file under `lib/src` of the fiber_app checkout at [root].
  factory SourceIndex.read(String root) {
    final declarations = <String, List<SourceDeclaration>>{};
    final units = <String, CompilationUnit>{};
    final lib = Directory('$root/lib');
    if (!lib.existsSync()) throw ArgumentError.value(root, 'root', 'holds no lib folder');
    final files = lib.listSync(recursive: true).whereType<File>().where((file) => file.path.endsWith('.dart')).toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    for (final file in files) {
      final relative = file.path.substring(lib.path.length + 1).replaceAll(r'\', '/');
      if (!relative.startsWith('src/') || relative.endsWith('.g.dart')) continue;
      final unit = parseFile(path: file.absolute.path, featureSet: FeatureSet.latestLanguageVersion()).unit;
      units[relative] = unit;
      for (final member in unit.declarations) {
        final name = nameOf(member);
        if (name == null || name.startsWith('_')) continue;
        declarations
            .putIfAbsent(name, () => <SourceDeclaration>[])
            .add(SourceDeclaration(name: name, file: relative, node: member));
      }
    }
    return SourceIndex._(declarations: declarations, units: units);
  }

  /// The only declaration named [name], or null when there is none or several.
  SourceDeclaration? single(String name) {
    final found = declarations[name];
    return found != null && found.length == 1 ? found.single : null;
  }

  /// The name a class, an enum or a mixin declares, or null for any other member.
  static String? nameOf(CompilationUnitMember member) => switch (member) {
    ClassDeclaration(:final namePart) => namePart.typeName.lexeme,
    EnumDeclaration(:final namePart) => namePart.typeName.lexeme,
    MixinDeclaration(:final name) => name.lexeme,
    _ => null,
  };
}
