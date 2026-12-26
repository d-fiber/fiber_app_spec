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

import 'package:fiber_app_spec/src/spec/checking/context/problem_sink.dart';
import 'package:fiber_app_spec/src/spec/checking/context/spec_index.dart';
import 'package:fiber_app_spec/src/spec/problems/spec_problem_code.dart';
import 'package:meta/meta.dart';

/// What one check of a description works with: the content it reads and the problems it collects.
@internal
final class CheckContext {
  /// The content of the description.
  final SpecIndex index;

  /// The problems found so far.
  final ProblemSink sink;

  /// A check of [index] that collects into [sink].
  const CheckContext({required this.index, required this.sink});

  /// Collects a problem of [code] at [path].
  void add({required SpecProblemCode code, required String path, required String message}) =>
      sink.add(code: code, path: path, message: message);

  /// Collects a [SpecProblemCode.duplicateName] at [path] for each name of [names] written a second time.
  void unique({required Iterable<String> names, required String path}) => sink.unique(names: names, path: path);
}
