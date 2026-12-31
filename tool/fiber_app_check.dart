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

import 'package:fiber_app_spec/fiber_app_spec.dart';

import 'src/fiber_app_reader.dart';
import 'src/flutter_enums.dart';
import 'src/source_index.dart';
import 'src/spec_builder.dart';
import 'src/spec_diff.dart';
import 'src/theme_check.dart';

/// Checks that `lib/spec/fiber_app_spec.json` describes exactly what a checkout of fiber_app exposes.
///
/// ```sh
/// dart run tool/fiber_app_check.dart --fiber-app ../hub/targets/app
/// ```
///
/// The description is the source: fiber_app follows it, and this check is the guard that tells when the two drift.
/// `--write --flutter <sdk>` only starts a description from fiber_app, keeping what fiber_app does not say.
Future<void> main(List<String> arguments) async {
  final options = _Options.parse(arguments);
  if (options == null) {
    stderr.writeln('usage: dart run tool/fiber_app_check.dart --fiber-app <path> [--write --flutter <sdk>]');
    exitCode = 64;
    return;
  }
  final file = File('lib/spec/fiber_app_spec.json');
  final described = Spec.parse(file.readAsStringSync());
  final builder = SpecBuilder(
    fiberApp: options.fiberApp,
    curated: described,
    flutter: switch (options.flutter) {
      final String root => FlutterEnums.read(root),
      null => null,
    },
  );
  final exposed = builder.build();
  builder.faults.map((fault) => 'fiber_app: $fault').forEach(stderr.writeln);
  if (options.isWritten) {
    file.writeAsStringSync(exposed.toJsonText());
    stdout.writeln('Wrote ${file.path} from fiber_app ${exposed.fiberApp}.');
    exposed.problems.forEach(stderr.writeln);
    return;
  }
  final lines = <String>[
    ...specDifferences(described: described, exposed: exposed),
    ...themeProblems(
      spec: described,
      reader: FiberAppReader(index: SourceIndex.read(options.fiberApp)),
    ),
    for (final problem in described.problems) '$problem',
  ];
  lines.forEach(stdout.writeln);
  if (lines.isEmpty && builder.faults.isEmpty) {
    stdout.writeln('The description matches fiber_app ${exposed.fiberApp}.');
  } else {
    stdout.writeln('${lines.length + builder.faults.length} differences with fiber_app ${exposed.fiberApp}.');
    exitCode = 1;
  }
}

final class _Options {
  final String fiberApp;
  final String? flutter;
  final bool isWritten;

  const _Options({required this.fiberApp, required this.flutter, required this.isWritten});

  static _Options? parse(List<String> arguments) {
    String? fiberApp;
    String? flutter;
    var isWritten = false;
    for (var index = 0; index < arguments.length; index++) {
      final argument = arguments[index];
      final isValueGiven = index + 1 < arguments.length;
      if (argument == '--fiber-app' && isValueGiven) {
        fiberApp = arguments[++index];
      } else if (argument == '--flutter' && isValueGiven) {
        flutter = arguments[++index];
      } else if (argument == '--write') {
        isWritten = true;
      } else {
        return null;
      }
    }
    if (fiberApp == null || (isWritten && flutter == null)) return null;
    return _Options(fiberApp: fiberApp, flutter: flutter, isWritten: isWritten);
  }
}
