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

void main() {
  group('The schema of the file of a family', () {
    final schema = JsonSchema.create(
      jsonDecode(File('lib/spec/catalogue_family.schema.json').readAsStringSync()) as Object,
    );

    test('takes the files the reader takes', () {
      // Arrange
      final files = <Map<String, Object?>>[mobileJson(), webJson()];

      // Act
      final errors = <Object?>[for (final file in files) ...schema.validate(file).errors];

      // Assert
      expect(errors, isEmpty);
    });

    test('refuses a platform of another family, and a platform of the web', () {
      // Arrange
      final mobile = mobileJson();
      catalogueAt(mobile, <String>['widgets', 'Button', 'variants', 'primary'])['macos'] = catalogueButton(
        <String, Object?>{},
      );
      final desktop = mobileJson()..['family'] = 'desktop';
      final web = webJson();
      catalogueAt(web, <String>['widgets', 'Button'])['defaults'] = <String, Object?>{
        'ios': catalogueButton(<String, Object?>{}),
      };

      // Act
      final results = <bool>[
        for (final file in <Object>[mobile, desktop, web]) schema.validate(file).isValid,
      ];

      // Assert
      expect(results, <bool>[false, false, false]);
    });

    test('refuses a file without a family, a facet without a name and a key a variant does not have', () {
      // Arrange
      final family = mobileJson()..remove('family');
      final facet = mobileJson();
      catalogueAt(facet, <String>['widgets', 'Button'])['facets'] = <Object?>[
        <String, Object?>{'group': 'Fill'},
      ];
      final key = mobileJson();
      catalogueAt(key, <String>['widgets', 'Button', 'variants', 'primary'])['mobile'] = <String, Object?>{};

      // Act
      final results = <bool>[
        for (final file in <Object>[family, facet, key]) schema.validate(file).isValid,
      ];

      // Assert
      expect(results, <bool>[false, false, false]);
    });
  });
}
