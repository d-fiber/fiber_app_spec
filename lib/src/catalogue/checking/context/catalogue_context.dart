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

import 'package:fiber_app_spec/src/catalogue/widgets/family_widget.dart';
import 'package:fiber_app_spec/src/platforms/host_platform.dart';
import 'package:fiber_app_spec/src/platforms/platform_family.dart';
import 'package:fiber_app_spec/src/spec/checking/context/problem_sink.dart';
import 'package:fiber_app_spec/src/spec/checking/spec_checker.dart';
import 'package:fiber_app_spec/src/spec/problems/spec_problem_code.dart';
import 'package:fiber_app_spec/src/spec/spec.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:meta/meta.dart';

/// What one check of a catalogue works with: the description it is checked against, the catalogue and the problems
/// it collects, each once.
@internal
final class CatalogueContext {
  /// The description the catalogue is checked against.
  final Spec spec;

  /// The family of the catalogue.
  final PlatformFamily family;

  /// The values of the catalogue for the tokens of each part of the theme, by part, then by token.
  final Map<String, Map<String, StandardValue>> theme;

  /// The widgets of the catalogue, by name.
  final Map<String, FamilyWidget> widgets;

  /// The checker of [spec], which checks each standard value of the catalogue as a value of the description.
  final SpecChecker specChecker;

  /// The problems found so far, each once.
  final ProblemSink sink = ProblemSink(isEachOnce: true);

  /// A check of the [theme] and the [widgets] of the catalogue of [family] against [spec].
  CatalogueContext({required this.spec, required this.family, required this.theme, required this.widgets})
    : specChecker = spec.checker;

  /// The platforms each value of the catalogue is written for, none on the web.
  List<HostPlatform> get platforms => HostPlatform.keysOf(family);

  /// Collects a problem of [code] at [path], unless it is already collected.
  void add({required SpecProblemCode code, required String path, required String message}) =>
      sink.add(code: code, path: path, message: message);
}
