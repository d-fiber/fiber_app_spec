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

import 'package:fiber_app_spec/src/format/errors/spec_error_code.dart';
import 'package:fiber_app_spec/src/format/errors/spec_format_exception.dart';
import 'package:fiber_parity/fiber_parity.dart';

part 'function_type_spec.dart';
part 'named_type_spec.dart';
part 'type_parser.dart';

/// The type of a field, read from the way Dart writes it, such as `States<Fill>?`.
///
/// A description writes each type as text, and this class gives its parts, so that a tool never splits the text
/// itself:
///
/// ```dart
/// final type = TypeSpec.parse(source: 'States<Fill>?');
/// type.isNullable; // true
/// type.isPerState; // true
/// type.names; // ['States', 'Fill']
/// ```
sealed class TypeSpec with Parity {
  /// A type.
  const TypeSpec();

  /// The type written as [source], such as `List<Edge>?` or `VoidCallback?`.
  ///
  /// Throws a [SpecFormatException] with [SpecErrorCode.invalidType] at [path] when [source] is not a type.
  factory TypeSpec.parse({required String source, String path = r'$'}) =>
      _TypeParser(source: source, path: path)._parse();

  /// Whether the type accepts null, written with a trailing `?`.
  bool get isNullable;

  /// The type written as Dart writes it.
  String get source;

  /// Every name of a type this type is made of, outer first, such as `States` and `Fill` for `States<Fill>?`.
  List<String> get names;

  /// Whether a value of this type changes with the state of the widget, such as `States<Color>?` or
  /// `Responsive<States<LabelVisibility>>?`.
  bool get isPerState;

  @override
  String toString() => source;
}
