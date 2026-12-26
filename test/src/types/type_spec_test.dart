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

import 'package:fiber_app_spec/fiber_app_spec.dart';
import 'package:test/test.dart';

void main() {
  group('TypeSpec.parse', () {
    test('reads a plain nullable type', () {
      // Arrange
      const source = 'double?';

      // Act
      final type = TypeSpec.parse(source: source);

      // Assert
      expect(type, const NamedTypeSpec(name: 'double', isNullable: true));
      expect(type.source, source);
      expect(type.toString(), source);
    });

    test('reads nested type arguments', () {
      // Arrange
      const source = 'Responsive<States<LabelVisibility>>?';

      // Act
      final type = TypeSpec.parse(source: source);

      // Assert
      expect(type.names, <String>['Responsive', 'States', 'LabelVisibility']);
      expect(type.isNullable, isTrue);
      expect(type.source, source);
    });

    test('reads several type arguments and spaces', () {
      // Arrange
      const source = 'Map< String ,  List<int?> >';

      // Act
      final type = TypeSpec.parse(source: source);

      // Assert
      expect(type.source, 'Map<String, List<int?>>');
      expect(type.isNullable, isFalse);
    });

    test('reads a function type with its parameters', () {
      // Arrange
      const source = 'FutureOr<void> Function(bool value, int count)?';

      // Act
      final type = TypeSpec.parse(source: source);

      // Assert
      expect(
        type,
        const FunctionTypeSpec(
          returnType: NamedTypeSpec(
            name: 'FutureOr',
            arguments: <TypeSpec>[NamedTypeSpec(name: 'void')],
          ),
          parameters: 'bool value, int count',
          isNullable: true,
        ),
      );
      expect(type.source, source);
      expect(type.names, <String>['FutureOr', 'void']);
      expect(type.isPerState, isFalse);
    });

    test('reads a function type with nested parentheses', () {
      // Arrange
      const source = 'void Function(void Function() inner)';

      // Act
      final type = TypeSpec.parse(source: source) as FunctionTypeSpec;

      // Assert
      expect(type.parameters, 'void Function() inner');
      expect(type.isNullable, isFalse);
    });

    for (final source in <String>['', 'List<', 'List<int', 'int>', 'void Function', 'void Function(', '?']) {
      test('refuses "$source"', () {
        // Arrange
        const path = r'$.type';

        // Act
        SpecFormatException? error;
        try {
          TypeSpec.parse(source: source, path: path);
        } on SpecFormatException catch (caught) {
          error = caught;
        }

        // Assert
        expect(error?.code, SpecErrorCode.invalidType);
        expect(error?.path, path);
      });
    }
  });

  group('TypeSpec.isPerState', () {
    final cases = <String, bool>{
      'States<Color>?': true,
      'StateValues<Color>': true,
      'Responsive<States<int>>?': true,
      'Responsive<int>?': false,
      'List<States<int>>?': false,
      'double?': false,
    };
    for (final MapEntry(key: source, value: isPerState) in cases.entries) {
      test('is $isPerState for $source', () {
        // Arrange
        final type = TypeSpec.parse(source: source);

        // Act
        final isResultPerState = type.isPerState;

        // Assert
        expect(isResultPerState, isPerState);
      });
    }
  });
}
