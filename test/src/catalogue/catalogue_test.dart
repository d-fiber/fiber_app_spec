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
import 'dart:convert';

import 'package:fiber_app_spec/fiber_app_spec.dart';
import 'package:test/test.dart';

import '../../support/catalogue_fixture.dart';

Catalogue _catalogue([void Function(Map<String, Object?> json)? change]) {
  final json = catalogueJson();
  change?.call(json);
  return Catalogue.fromJson(json);
}

SpecErrorCode? _errorOf(void Function(Map<String, Object?> json) change) {
  try {
    _catalogue(change);
    return null;
  } on SpecFormatException catch (error) {
    return error.code;
  }
}

void main() {
  group('Catalogue reading and writing', () {
    test('reads the theme, the widgets, their variants and their defaults', () {
      // Arrange
      final text = jsonEncode(catalogueJson());

      // Act
      final catalogue = Catalogue.parse(text);

      // Assert
      expect(catalogue.version, '2026.12.1');
      expect(catalogue.theme['spacing']!.valueOf('small', PlatformFamily.mobile), const NumberStandard(8));
      expect(catalogue.theme['spacing']!.valueOf('small', PlatformFamily.web), isNull);
      final button = catalogue.widgets['Button']!;
      expect(button.doc, 'The buttons of the app.');
      expect(button.variants.keys, <String>['primary', 'secondary']);
      expect(button.variants['secondary']!.extendsVariant, 'primary');
      expect(button.variants['primary']!.families[PlatformFamily.mobile]!.platforms.keys, <HostPlatform>[
        HostPlatform.ios,
      ]);
      expect(catalogue.widgets['Text']!.defaultsOf(HostPlatform.android)!.type, 'RawText');
    });

    test('writes back the JSON it read', () {
      // Arrange
      final text = '${const JsonEncoder.withIndent('  ').convert(catalogueJson())}\n';

      // Act
      final written = Catalogue.parse(text).toJsonText();

      // Assert
      expect(written, text);
    });

    test('refuses what does not fit the format', () {
      // Arrange
      final changes = <void Function(Map<String, Object?> json)>[
        (json) => json['version'] = '1.0.0',
        (json) => catalogueAt(json, <String>['theme', 'spacing'])['phone'] = <String, Object?>{},
        (json) => catalogueAt(json, <String>['widgets', 'Button', 'variants', 'primary', 'mobile'])['all'] = 1,
        (json) => catalogueAt(json, <String>['widgets', 'Button', 'variants', 'primary', 'mobile'])['tablet'] =
            catalogueButton(<String, Object?>{}),
      ];

      // Act
      final codes = <SpecErrorCode?>[for (final change in changes) _errorOf(change)];

      // Assert
      expect(codes, List<SpecErrorCode>.filled(4, SpecErrorCode.wrongType));
    });
  });

  group('CatalogueWidget.valuesOf', () {
    test('merges the variants it extends, then the values of the platform, field by field', () {
      // Arrange
      final button = _catalogue().widgets['Button']!;
      String source(ObjectStandard? values) =>
          values!.dartSource(tokens: Spec.current.tokenClassOf, isThemeStatic: true);

      // Act
      final ios = button.valuesOf(variant: 'secondary', platform: HostPlatform.ios);
      final android = button.valuesOf(variant: 'secondary', platform: HostPlatform.android);

      // Assert
      expect(source(ios), contains('gap: Theme.spacing.medium'));
      expect(source(android), contains('gap: Theme.spacing.small'));
      expect(source(android), contains('color: States(normal: Theme.colors.action.primary)'));
      expect(source(android), contains('MotionSpec.timing(duration: Theme.durations.fast)'));
    });

    test('lists the variants of a family and leaves out a family nobody writes', () {
      // Arrange
      final button = _catalogue().widgets['Button']!;

      // Act
      final mobile = button.variantsOf(PlatformFamily.mobile);
      final web = button.variantsOf(PlatformFamily.web);
      final desktop = button.variantsOf(PlatformFamily.desktop);

      // Assert
      expect(mobile, <String>['primary', 'secondary']);
      expect(web, <String>['primary', 'secondary']);
      expect(desktop, isEmpty);
    });

    test('gives nothing for a variant that comes back to itself', () {
      // Arrange
      final button = _catalogue(
        (json) => catalogueAt(json, <String>['widgets', 'Button', 'variants', 'primary'])['extends'] = 'secondary',
      ).widgets['Button']!;

      // Act
      final values = button.valuesOf(variant: 'secondary', platform: HostPlatform.ios);

      // Assert
      expect(button.isCircular('secondary'), isTrue);
      expect(values, isNull);
    });
  });

  group('Catalogue.problemsAgainst', () {
    test('finds nothing in a catalogue that fits the description', () {
      // Arrange
      final catalogue = _catalogue();

      // Act
      final problems = catalogue.problemsAgainst(Spec.current);

      // Assert
      expect(problems, isEmpty);
    });

    test('finds each value that does not fit', () {
      // Arrange
      final catalogue = _catalogue((json) {
        final spacing = catalogueAt(json, <String>['theme', 'spacing', 'mobile']);
        spacing
          ..remove('massive')
          ..['enormous'] = 64;
        spacing['icon.unknown'] = 1;
        catalogueAt(json, <String>['theme'])['buttons'] = <String, Object?>{'mobile': <String, Object?>{}};
        catalogueAt(json, <String>['theme'])['paddings'] = <String, Object?>{'mobile': <String, Object?>{}};
        final variants = catalogueAt(json, <String>['widgets', 'Button', 'variants']);
        variants['tertiary'] = <String, Object?>{
          'extends': 'quaternary',
          'mobile': <String, Object?>{
            'all': catalogueButton(<String, Object?>{
              'motion': catalogueObject('MotionFacet', <String, Object?>{
                'effects': catalogueObject('MotionSpec', <String, Object?>{
                  'duration': <String, Object?>{'milliseconds': 200},
                  'curve': <String, Object?>{'code': 'Cubic(0.2, 0, 0, 1)'},
                }, constructor: 'timing'),
              }),
              'spacing': catalogueObject('SpacingFacet', <String, Object?>{
                'gap': <String, Object?>{'code': 'const Spacing().small'},
                'width': catalogueToken('spacing.unknown'),
              }),
            }),
            'macos': catalogueButton(<String, Object?>{}),
          },
          'web': <String, Object?>{'all': catalogueObject('SurfaceStyle', <String, Object?>{})},
        };
        catalogueAt(json, <String>['widgets'])['Gap'] = <String, Object?>{
          'variants': <String, Object?>{'small': <String, Object?>{}},
        };
        catalogueAt(json, <String>['widgets'])['Pressable'] = <String, Object?>{
          'variants': <String, Object?>{'card': <String, Object?>{}},
        };
        catalogueAt(json, <String>['widgets'])['Card'] = <String, Object?>{};
      });

      // Act
      final problems = catalogue.problemsAgainst(Spec.current);

      // Assert
      expect(problems.map((problem) => '${problem.code.name} ${problem.path}'), <String>[
        'unknownMember theme[spacing].mobile[enormous]',
        'unknownMember theme[spacing].mobile[icon.unknown]',
        'missingValue theme[spacing].mobile',
        'unknownThemePart theme[buttons]',
        'unknownThemePart theme[paddings]',
        'unknownVariant widgets[Button].variants[tertiary].extends',
        'unknownToken widgets[Button].variants[tertiary].mobile.all',
        'unknownMember widgets[Button].variants[tertiary].mobile.all',
        'partInstance widgets[Button].variants[tertiary].mobile.all',
        'literalMotion widgets[Button].variants[tertiary].mobile.all',
        'literalMotion widgets[Button].variants[tertiary].mobile.all',
        'familyOutsideOwner widgets[Button].variants[tertiary].mobile.macos',
        'unknownType widgets[Button].variants[tertiary].web.all',
        'unknownVariant widgets[Gap].variants',
        'unknownVariant widgets[Pressable].variants',
        'unknownWidget widgets[Card]',
      ]);
    });
  });
}
