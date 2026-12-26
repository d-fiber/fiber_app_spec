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

/// The type of a field, read from the way Dart writes it, such as `States<Fill>?`.
///
/// A description writes each type as text, and this class gives its parts, so that a tool never splits the text
/// itself:
///
/// ```dart
/// final type = TypeSpec.parse('States<Fill>?');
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
  factory TypeSpec.parse(String source, {String path = r'$'}) => _TypeParser(source, path).parseAll();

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

/// A type named by a class, an enum or a type parameter, with its type arguments, such as `List<Edge>?`.
final class NamedTypeSpec extends TypeSpec {
  /// The name of the type, such as `List`.
  final String name;

  /// The type arguments between angle brackets, empty when there are none.
  final List<TypeSpec> arguments;

  @override
  final bool isNullable;

  /// The type [name] with [arguments].
  const NamedTypeSpec(this.name, {this.arguments = const <TypeSpec>[], this.isNullable = false});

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
    ..value('name', name)
    ..value('arguments', arguments)
    ..value('isNullable', isNullable);
}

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
    ..value('returnType', returnType)
    ..value('parameters', parameters)
    ..value('isNullable', isNullable);
}

final class _TypeParser {
  final String _source;
  final String _path;
  int _index = 0;

  _TypeParser(this._source, this._path);

  TypeSpec parseAll() {
    final type = _type();
    _skipSpaces();
    if (_index != _source.length) throw _error('unexpected "${_source.substring(_index)}"');
    return type;
  }

  TypeSpec _type() {
    final named = _named();
    _skipSpaces();
    if (!_source.startsWith('Function', _index)) return named;
    _index += 'Function'.length;
    _skipSpaces();
    final parameters = _parameters();
    return FunctionTypeSpec(returnType: named, parameters: parameters, isNullable: _question());
  }

  NamedTypeSpec _named() {
    _skipSpaces();
    final start = _index;
    while (_index < _source.length && _isNamePart(_source.codeUnitAt(_index))) {
      _index++;
    }
    if (start == _index) throw _error('expected the name of a type');
    final name = _source.substring(start, _index);
    final arguments = <TypeSpec>[];
    _skipSpaces();
    if (_peek('<')) {
      _index++;
      arguments.add(_type());
      _skipSpaces();
      while (_peek(',')) {
        _index++;
        arguments.add(_type());
        _skipSpaces();
      }
      if (!_peek('>')) throw _error('expected ">"');
      _index++;
    }
    return NamedTypeSpec(name, arguments: arguments, isNullable: _question());
  }

  String _parameters() {
    if (!_peek('(')) throw _error('expected "(" after Function');
    final start = ++_index;
    var depth = 1;
    while (_index < _source.length) {
      final char = _source[_index];
      if (char == '(') depth++;
      if (char == ')' && --depth == 0) {
        return _source.substring(start, _index++).trim();
      }
      _index++;
    }
    throw _error('expected ")"');
  }

  bool _question() {
    _skipSpaces();
    if (!_peek('?')) return false;
    _index++;
    return true;
  }

  bool _peek(String char) => _index < _source.length && _source[_index] == char;

  void _skipSpaces() {
    while (_peek(' ')) {
      _index++;
    }
  }

  static bool _isNamePart(int code) =>
      (code >= 0x30 && code <= 0x39) ||
      (code >= 0x41 && code <= 0x5A) ||
      (code >= 0x61 && code <= 0x7A) ||
      code == 0x5F ||
      code == 0x24 ||
      code == 0x2E;

  SpecFormatException _error(String reason) => SpecFormatException(
    code: SpecErrorCode.invalidType,
    path: _path,
    message: '"$_source" is not a type: $reason at ${_index + 1}.',
  );
}
