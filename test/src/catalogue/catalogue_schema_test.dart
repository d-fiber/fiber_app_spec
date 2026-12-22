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

import '../../support/catalogue_fixture.dart';

void main() {
  group('The schema of the catalogue', () {
    final schema = JsonSchema.create(jsonDecode(File('lib/spec/catalogue.schema.json').readAsStringSync()) as Object);

    test('takes a catalogue the reader takes', () {
      // Arrange
      final json = catalogueJson();

      // Act
      final result = schema.validate(json);

      // Assert
      expect(result.errors, isEmpty);
    });

    test('takes the facets a widget lists by family, and refuses a family it does not know', () {
      // Arrange
      final listed = catalogueJson();
      catalogueAt(listed, <String>['widgets', 'Button'])['facets'] = <String, Object?>{
        'mobile': <Object?>[
          <String, Object?>{'name': 'background', 'group': 'Fill'},
          <String, Object?>{'name': 'track.shape'},
        ],
      };
      final tablet = catalogueJson();
      catalogueAt(tablet, <String>['widgets', 'Button'])['facets'] = <String, Object?>{'tablet': <Object?>[]};

      // Act
      final results = <bool>[schema.validate(listed).isValid, schema.validate(tablet).isValid];

      // Assert
      expect(results, <bool>[true, false]);
    });

    test('refuses a platform of the web and a key a variant does not have', () {
      // Arrange
      final web = catalogueJson();
      catalogueAt(web, <String>['widgets', 'Button', 'variants', 'primary', 'web'])['chromium'] = catalogueButton(
        <String, Object?>{},
      );
      final key = catalogueJson();
      catalogueAt(key, <String>['widgets', 'Button', 'variants', 'primary'])['tablet'] = <String, Object?>{};

      // Act
      final results = <bool>[schema.validate(web).isValid, schema.validate(key).isValid];

      // Assert
      expect(results, <bool>[false, false]);
    });
  });
}
