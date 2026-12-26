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

import 'package:fiber_app_spec/src/spec/problems/spec_problem_code.dart';
import 'package:fiber_parity/fiber_parity.dart';

/// One thing that does not hold together in a description, found by `Spec.problems`.
///
/// The [path] names each step by its name, so that it reads like the code it describes:
///
/// ```dart
/// for (final problem in spec.problems) {
///   print(problem); // facets[border].fields[sides].type: "States<Side>?" names an unknown type, "Side".
/// }
/// ```
final class SpecProblem with Parity {
  /// What is wrong.
  final SpecProblemCode code;

  /// Where it is, such as `facets[border].fields[sides].type`.
  final String path;

  /// What is wrong, in a sentence.
  final String message;

  /// A problem of [code] at [path].
  const SpecProblem({required this.code, required this.path, required this.message});

  @override
  void props(ParityProps props) => props
    ..value(name: 'code', value: code)
    ..value(name: 'path', value: path)
    ..value(name: 'message', value: message);

  @override
  String toString() => '$path: $message';
}
