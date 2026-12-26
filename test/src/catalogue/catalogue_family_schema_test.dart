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
@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:json_schema/json_schema.dart';
import 'package:test/test.dart';

import '../../support/catalogue_family_fixture.dart';
import '../../support/catalogue_fixture.dart';

Map<String, Object?> _fields(Map<String, Object?> object) =>
    (object['object']! as Map<String, Object?>)['fields']! as Map<String, Object?>;

Map<String, Object?> _changed(void Function(Map<String, Object?> json) change) {
  final json = mobileJson();
  change(json);
  return json;
}

void main() {
  group('The schema of the file of a family', () {
    final schema = JsonSchema.create(
      jsonDecode(File('lib/spec/catalogue_family.schema.json').readAsStringSync()) as Object,
    );

    test('takes the catalogues the reader takes', () {
      // Arrange
      final files = <Map<String, Object?>>[mobileJson(), desktopJson(), webJson()];

      // Act
      final errors = <Object?>[for (final file in files) ...schema.validate(file).errors];

      // Assert
      expect(errors, isEmpty);
    });

    test('refuses each value not written once per platform of its family', () {
      // Arrange
      Map<String, Object?> spacing(Map<String, Object?> json) =>
          catalogueAt(json: json, keys: <String>['theme', 'spacing']);
      Map<String, Object?> gap(Map<String, Object?> json) => _fields(
        _fields(catalogueAt(json: json, keys: <String>['widgets', 'Button', 'variants', 'primary']))['spacing']!
            as Map<String, Object?>,
      );
      final changes = <void Function(Map<String, Object?> json)>[
        (json) => spacing(json)['small'] = 8,
        (json) => spacing(json)['small'] = <String, Object?>{'android': 8},
        (json) => spacing(json)['small'] = <String, Object?>{'all': 8, 'android': 8, 'ios': 8},
        (json) => spacing(json)['small'] = <String, Object?>{'android': 8, 'ios': 8, 'macos': 8},
        (json) => spacing(json)['small'] = onMobile(onMobile(8)),
        (json) => gap(json)['gap'] = onMobile(catalogueObject(type: 'Gap', fields: <String, Object?>{})),
        (json) => json['platforms'] = <Object?>['ios', 'android'],
        (json) => json.remove('platforms'),
      ];

      // Act
      final results = changes.map((change) => schema.validate(_changed(change)).isValid).toList();

      // Assert
      expect(results, everyElement(isFalse));
    });

    test('refuses a platform map on the web, and a platform of mobile on desktop', () {
      // Arrange
      final web = webJson();
      final background = _fields(catalogueAt(json: web, keys: <String>['widgets', 'Button', 'variants', 'primary']));
      background['background'] = familyFill(onMobile(catalogueToken('colors.action.primary')));
      final desktop = desktopJson();
      final fill = _fields(catalogueAt(json: desktop, keys: <String>['widgets', 'Button', 'variants', 'primary']));
      fill['background'] = familyFill(onMobile(catalogueToken('colors.action.primary')));

      // Act
      final results = <Object>[web, desktop].map((file) => schema.validate(file).isValid).toList();

      // Assert
      expect(results, <bool>[false, false]);
    });

    test('refuses a facet without a name and the former all of a variant', () {
      // Arrange
      final facet = mobileJson();
      catalogueAt(json: facet, keys: <String>['widgets', 'Button'])['facets'] = <Object?>[
        <String, Object?>{'group': 'Fill'},
      ];
      final all = mobileJson();
      catalogueAt(json: all, keys: <String>['widgets', 'Button', 'variants'])['primary'] = <String, Object?>{
        'all': catalogueButton(<String, Object?>{}),
      };

      // Act
      final results = <Object>[facet, all].map((file) => schema.validate(file).isValid).toList();

      // Assert
      expect(results, <bool>[false, false]);
    });
  });
}
