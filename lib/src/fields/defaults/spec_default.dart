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

import 'package:fiber_parity/fiber_parity.dart';

part 'bool_default.dart';
part 'code_default.dart';
part 'enum_default.dart';
part 'number_default.dart';
part 'string_default.dart';

/// The value a field takes when it is not given, as the constructor of its class writes it.
///
/// A field of a facet has none: null means "not set", and Fiber or the system decide. A widget parameter or a field
/// of a value often has one:
///
/// ```dart
/// switch (field.defaultValue) {
///   BoolDefault(:final value) => print(value),
///   NumberDefault(:final value) => print(value),
///   StringDefault(:final value) => print(value),
///   EnumDefault(:final value) => print(value),
///   CodeDefault(:final code) => print(code),
///   null => print('no default'),
/// }
/// ```
sealed class SpecDefault with Parity {
  /// A default value.
  const SpecDefault();

  /// The value as Dart writes it in a constructor, for a field of type [typeName] when it is an enum.
  String dartSource({required String typeName});

  /// The value as the JSON of a description writes it.
  Object toJson();
}
