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

import '../../support/spec_fixture.dart';

SpecFormatException? _errorOf(void Function() read) {
  try {
    read();
  } on SpecFormatException catch (error) {
    return error;
  }
  return null;
}

Map<String, Object?> _fixtureWith(void Function(Map<String, Object?> json) change) {
  final json = specFixture();
  change(json);
  return json;
}

Map<String, Object?> _firstFacet(Map<String, Object?> json) =>
    (json['facets']! as List<Object?>).first! as Map<String, Object?>;

Map<String, Object?> _firstComponent(Map<String, Object?> json) =>
    (json['components']! as List<Object?>).first! as Map<String, Object?>;

Map<String, Object?> _tree(Map<String, Object?> json) => _firstComponent(json)['tree']! as Map<String, Object?>;

void main() {
  group('Spec.fromJson errors', () {
    test('names the root when it is not an object', () {
      // Arrange
      const json = <Object?>[];

      // Act
      final error = _errorOf(() => Spec.fromJson(json));

      // Assert
      expect(error?.code, SpecErrorCode.notAnObject);
      expect(error?.path, r'$');
      expect(error.toString(), r'SpecFormatException: $: expected an object.');
    });

    test('names a missing key', () {
      // Arrange
      final json = _fixtureWith((json) => json.remove('fiberApp'));

      // Act
      final error = _errorOf(() => Spec.fromJson(json));

      // Assert
      expect(error?.code, SpecErrorCode.missingKey);
      expect(error?.path, r'$.fiberApp');
    });

    test('names a value of the wrong type', () {
      // Arrange
      final json = _fixtureWith((json) => json['fiberApp'] = 2);

      // Act
      final error = _errorOf(() => Spec.fromJson(json));

      // Assert
      expect(error?.code, SpecErrorCode.wrongType);
      expect(error?.path, r'$.fiberApp');
    });

    test('names a key that is not a list', () {
      // Arrange
      final json = _fixtureWith((json) => json['facets'] = <String, Object?>{});

      // Act
      final error = _errorOf(() => Spec.fromJson(json));

      // Assert
      expect(error?.code, SpecErrorCode.notAList);
      expect(error?.path, r'$.facets');
    });

    test('names an item of a list that is not an object', () {
      // Arrange
      final json = _fixtureWith((json) => json['enums'] = <Object?>['StrokeStyle']);

      // Act
      final error = _errorOf(() => Spec.fromJson(json));

      // Assert
      expect(error?.code, SpecErrorCode.notAnObject);
      expect(error?.path, r'$.enums[0]');
    });

    test('names a text of a list that is not a text', () {
      // Arrange
      final json = _fixtureWith((json) => (json['states']! as Map<String, Object?>)['layers'] = <Object?>['error', 1]);

      // Act
      final error = _errorOf(() => Spec.fromJson(json));

      // Assert
      expect(error?.code, SpecErrorCode.wrongType);
      expect(error?.path, r'$.states.layers[1]');
    });

    test('skips a family and a unit a newer description may add', () {
      // Arrange
      final json = _fixtureWith((json) {
        final facet = _firstFacet(json)..['families'] = <String>['mobile', 'watch'];
        ((facet['fields']! as List<Object?>).first! as Map<String, Object?>)['unit'] = 'inches';
      });

      // Act
      final facet = Spec.fromJson(json).facets.first;

      // Assert
      expect(facet.families, <PlatformFamily>[PlatformFamily.mobile]);
      expect(facet.fields.first.unit, isNull);
    });

    test('reads a kind or an origin a newer description may add as external', () {
      // Arrange
      final json = _fixtureWith((json) {
        ((json['values']! as List<Object?>).first! as Map<String, Object?>)['kind'] = 'record';
        ((json['enums']! as List<Object?>).first! as Map<String, Object?>)['origin'] = 'plugin';
      });

      // Act
      final spec = Spec.fromJson(json);

      // Assert
      expect(spec.values.first, isA<ExternalValueSpec>());
      expect(spec.enums.first.origin, EnumOrigin.external);
    });

    test('names a type that is not a type', () {
      // Arrange
      final json = _fixtureWith((json) {
        final field = (_firstFacet(json)['fields']! as List<Object?>).first! as Map<String, Object?>;
        field['type'] = 'States<';
      });

      // Act
      final error = _errorOf(() => Spec.fromJson(json));

      // Assert
      expect(error?.code, SpecErrorCode.invalidType);
      expect(error?.path, r'$.facets[0].fields[0].type');
    });

    test('names a code default without its code', () {
      // Arrange
      final json = _fixtureWith((json) {
        final field = (_firstFacet(json)['fields']! as List<Object?>).first! as Map<String, Object?>;
        field['default'] = <String, Object?>{};
      });

      // Act
      final error = _errorOf(() => Spec.fromJson(json));

      // Assert
      expect(error?.code, SpecErrorCode.missingKey);
      expect(error?.path, r'$.facets[0].fields[0].default.code');
    });

    test('names a missing family list', () {
      // Arrange
      final json = _fixtureWith((json) => _firstFacet(json).remove('families'));

      // Act
      final error = _errorOf(() => Spec.fromJson(json));

      // Assert
      expect(error?.code, SpecErrorCode.missingKey);
      expect(error?.path, r'$.facets[0].families');
    });

    test('names a missing kind of value', () {
      // Arrange
      final json = _fixtureWith(
        (json) => ((json['values']! as List<Object?>).first! as Map<String, Object?>).remove('kind'),
      );

      // Act
      final error = _errorOf(() => Spec.fromJson(json));

      // Assert
      expect(error?.code, SpecErrorCode.missingKey);
      expect(error?.path, r'$.values[0].kind');
    });

    test('names a missing origin of an enum', () {
      // Arrange
      final json = _fixtureWith(
        (json) => ((json['enums']! as List<Object?>).first! as Map<String, Object?>).remove('origin'),
      );

      // Act
      final error = _errorOf(() => Spec.fromJson(json));

      // Assert
      expect(error?.code, SpecErrorCode.missingKey);
      expect(error?.path, r'$.enums[0].origin');
    });

    test('refuses another version of the format', () {
      // Arrange
      final json = _fixtureWith((json) => json['formatVersion'] = 2);

      // Act
      final error = _errorOf(() => Spec.fromJson(json));

      // Assert
      expect(error?.code, SpecErrorCode.unsupportedFormat);
      expect(error?.path, r'$.formatVersion');
    });

    test('refuses a text that is not JSON', () {
      // Arrange
      const text = '{';

      // Act
      final error = _errorOf(() => Spec.parse(text));

      // Assert
      expect(error?.code, SpecErrorCode.wrongType);
      expect(error?.path, r'$');
    });

    test('refuses a node that builds a widget and a component', () {
      // Arrange
      final json = _fixtureWith((json) => _tree(json)['component'] = 'SaveButton');

      // Act
      final error = _errorOf(() => Spec.fromJson(json));

      // Assert
      expect(error?.code, SpecErrorCode.conflictingKeys);
      expect(error?.path, r'$.components[0].tree.component');
    });

    test('names the widget of a node that builds nothing', () {
      // Arrange
      final json = _fixtureWith((json) => _tree(json).remove('widget'));

      // Act
      final error = _errorOf(() => Spec.fromJson(json));

      // Assert
      expect(error?.code, SpecErrorCode.missingKey);
      expect(error?.path, r'$.components[0].tree.widget');
    });

    test('names the parameter of variants taken from tokens or icons', () {
      // Arrange
      final sources = <Map<String, Object?>>[
        <String, Object?>{'source': 'tokens', 'tokens': 'fonts'},
        <String, Object?>{'source': 'icons'},
      ];

      // Act
      final errors = sources
          .map(
            (source) =>
                _errorOf(() => Spec.fromJson(_fixtureWith((json) => _firstComponent(json)['variants'] = source))),
          )
          .toList();

      // Assert
      expect(errors.map((error) => error?.code), <SpecErrorCode>[SpecErrorCode.missingKey, SpecErrorCode.missingKey]);
      expect(errors.map((error) => error?.path), <String>[
        r'$.components[0].variants.parameter',
        r'$.components[0].variants.parameter',
      ]);
    });
  });
}
