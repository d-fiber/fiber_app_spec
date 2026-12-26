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

/// A type named by a class, an enum or a type parameter, with its type arguments, such as `List<Edge>?`.
final class NamedTypeSpec extends TypeSpec {
  /// The name of the type, such as `List`.
  final String name;

  /// The type arguments between angle brackets, empty when there are none.
  final List<TypeSpec> arguments;
  @override
  final bool isNullable;

  /// The type [name] with [arguments].
  const NamedTypeSpec({required this.name, this.arguments = const <TypeSpec>[], this.isNullable = false});

  @override
  String get source =>
      '$name${arguments.isEmpty ? '' : '<${arguments.map((argument) => argument.source).join(', ')}>'}'
      '${isNullable ? '?' : ''}';

  @override
  List<String> get names => <String>[name, for (final argument in arguments) ...argument.names];

  @override
  bool get isPerState => switch (name) {
    'States' || 'StateValues' => true,
    'Responsive' => arguments.any((argument) => argument.isPerState),
    _ => false,
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'name', value: name)
    ..value(name: 'arguments', value: arguments)
    ..value(name: 'isNullable', value: isNullable);
}
