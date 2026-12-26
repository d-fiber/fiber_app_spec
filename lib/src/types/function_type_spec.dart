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

part of 'type_spec.dart';

/// The type of a function, such as `FutureOr<void> Function()?`, kept with its parameters as written.
final class FunctionTypeSpec extends TypeSpec {
  /// The type the function returns.
  final TypeSpec returnType;

  /// The parameters between the parentheses, as written, such as `bool value`.
  final String parameters;

  @override
  final bool isNullable;

  /// A function that returns [returnType] and takes [parameters].
  const FunctionTypeSpec({required this.returnType, this.parameters = '', this.isNullable = false});

  @override
  String get source => '${returnType.source} Function($parameters)${isNullable ? '?' : ''}';

  @override
  List<String> get names => returnType.names;

  @override
  bool get isPerState => false;

  @override
  void props(ParityProps props) => props
    ..value(name: 'returnType', value: returnType)
    ..value(name: 'parameters', value: parameters)
    ..value(name: 'isNullable', value: isNullable);
}
