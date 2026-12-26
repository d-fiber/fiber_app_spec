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

import 'package:fiber_app_spec/src/spec/problems/spec_problem.dart';
import 'package:fiber_app_spec/src/spec/problems/spec_problem_code.dart';
import 'package:meta/meta.dart';

/// Collects the problems a check finds, in the order it finds them.
@internal
final class ProblemSink {
  /// Whether a problem already collected is skipped, as a catalogue value written the same for each platform finds
  /// the same problem once per platform.
  final bool isEachOnce;
  final List<SpecProblem> _problems = <SpecProblem>[];

  /// A sink that keeps every problem, or each problem once when [isEachOnce].
  ProblemSink({this.isEachOnce = false});

  /// The problems found so far, in their order.
  List<SpecProblem> get problems => List<SpecProblem>.unmodifiable(_problems);

  /// Collects a problem of [code] at [path].
  void add({required SpecProblemCode code, required String path, required String message}) =>
      addProblem(SpecProblem(code: code, path: path, message: message));

  /// Collects [problem].
  void addProblem(SpecProblem problem) {
    if (isEachOnce && _problems.contains(problem)) return;
    _problems.add(problem);
  }

  /// Collects a [SpecProblemCode.duplicateName] at [path] for each name of [names] written a second time.
  void unique({required Iterable<String> names, required String path}) {
    final seen = <String>[];
    for (final name in names) {
      if (seen.contains(name)) {
        add(code: SpecProblemCode.duplicateName, path: path, message: '"$name" is written twice.');
      } else {
        seen.add(name);
      }
    }
  }
}
