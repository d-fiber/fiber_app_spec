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

import '../../support/catalogue_family_fixture.dart';
import '../../support/catalogue_fixture.dart';

FamilyCatalogue _mobile([void Function(Map<String, Object?> json)? change]) {
  final json = mobileJson();
  change?.call(json);
  return FamilyCatalogue.fromJson(json);
}

FamilyCatalogue _web([void Function(Map<String, Object?> json)? change]) {
  final json = webJson();
  change?.call(json);
  return FamilyCatalogue.fromJson(json);
}

SpecErrorCode? _errorOf(void Function(Map<String, Object?> json) change) {
  try {
    _mobile(change);
    return null;
  } on SpecFormatException catch (error) {
    return error.code;
  }
}

List<String> _codes(List<SpecProblem> problems) => <String>[
  for (final problem in problems) '${problem.code.name} ${problem.path}',
];

String _source(ObjectStandard? values) => values!.dartSource(tokens: Spec.current.tokenClassOf, isThemeStatic: true);

void main() {
  group('FamilyCatalogue reading and writing', () {
    test('reads the family, the theme, the widgets, their facets, variants and defaults', () {
      // Arrange
      final text = jsonEncode(mobileJson());

      // Act
      final mobile = FamilyCatalogue.parse(text);

      // Assert
      expect(mobile.version, '2026.12.1');
      expect(mobile.family, PlatformFamily.mobile);
      expect(mobile.theme['spacing']!['small'], const NumberStandard(8));
      final button = mobile.widgets['Button']!;
      expect(button.doc, 'The buttons of the app.');
      expect(button.facetNames, <String>['spacing', 'background', 'motion']);
      expect(button.editableFacets[1], const EditableFacet('background', group: 'Fill'));
      expect(button.variants.keys, <String>['primary', 'secondary']);
      expect(button.variants['secondary']!.extendsVariant, 'primary');
      expect(button.variants['primary']!.values.platforms.keys, <HostPlatform>[HostPlatform.ios]);
      expect(mobile.widgets['Text']!.defaultsOf(HostPlatform.android)!.type, 'RawText');
    });

    test('writes back the JSON it read', () {
      // Arrange
      final texts = <String>[
        for (final json in <Map<String, Object?>>[mobileJson(), webJson()])
          '${const JsonEncoder.withIndent('  ').convert(json)}\n',
      ];

      // Act
      final written = <String>[for (final text in texts) FamilyCatalogue.parse(text).toJsonText()];

      // Assert
      expect(written, texts);
    });

    test('refuses what does not fit the format', () {
      // Arrange
      final changes = <void Function(Map<String, Object?> json)>[
        (json) => json['version'] = '1.0.0',
        (json) => json['family'] = 'tablet',
        (json) => json.remove('family'),
        (json) => catalogueAt(json, <String>['widgets', 'Button'])['facets'] = <String, Object?>{},
        (json) => catalogueAt(json, <String>['widgets', 'Button'])['facets'] = <Object?>[<String, Object?>{}],
        (json) => catalogueAt(json, <String>['widgets', 'Button', 'variants', 'primary'])['all'] = 1,
        (json) => catalogueAt(json, <String>['widgets', 'Button', 'variants', 'primary'])['tablet'] = catalogueButton(
          <String, Object?>{},
        ),
      ];

      // Act
      final codes = <SpecErrorCode?>[for (final change in changes) _errorOf(change)];

      // Assert
      expect(codes, <SpecErrorCode>[
        SpecErrorCode.wrongType,
        SpecErrorCode.wrongType,
        SpecErrorCode.missingKey,
        SpecErrorCode.notAList,
        SpecErrorCode.missingKey,
        SpecErrorCode.wrongType,
        SpecErrorCode.wrongType,
      ]);
    });

    test('equals a file read from the same JSON, and differs from another one', () {
      // Arrange
      final text = jsonEncode(mobileJson());

      // Act
      final first = FamilyCatalogue.parse(text);
      final second = FamilyCatalogue.parse(text);

      // Assert
      expect(first, second);
      expect(first.hashCode, second.hashCode);
      expect(first, isNot(_web()));
    });

    test('refuses a text that is not JSON', () {
      // Arrange
      const text = '{';

      // Act
      SpecErrorCode? read() {
        try {
          FamilyCatalogue.parse(text);
          return null;
        } on SpecFormatException catch (error) {
          return error.code;
        }
      }

      // Assert
      expect(read(), SpecErrorCode.wrongType);
    });
  });

  group('FamilyWidget.valuesOf', () {
    test('merges the variants it extends, then the values of the platform, field by field', () {
      // Arrange
      final button = _mobile().widgets['Button']!;

      // Act
      final ios = button.valuesOf(variant: 'secondary', platform: HostPlatform.ios);
      final android = button.valuesOf(variant: 'secondary', platform: HostPlatform.android);

      // Assert
      expect(_source(ios), contains('gap: Theme.spacing.medium'));
      expect(_source(android), contains('gap: Theme.spacing.small'));
      expect(_source(android), contains('Fill.color(Theme.colors.action.onPrimary)'));
      expect(_source(android), contains('MotionSpec.timing(duration: Theme.durations.fast)'));
    });

    test('gives the values a catalogue of every family gives for the same widget', () {
      // Arrange
      final button = _mobile().widgets['Button']!;
      final joined = button.toCatalogueWidget(PlatformFamily.mobile);

      // Act
      final values = button.valuesOf(variant: 'secondary', platform: HostPlatform.ios);

      // Assert
      expect(values, joined.valuesOf(variant: 'secondary', platform: HostPlatform.ios));
      expect(joined.editableFacets[PlatformFamily.mobile], button.editableFacets);
      expect(button.valuesOf(variant: 'tertiary', platform: HostPlatform.ios), isNull);
    });
  });

  group('FamilyCatalogue.problemsAgainst', () {
    test('finds nothing in files that fit the description', () {
      // Arrange
      final files = <FamilyCatalogue>[
        _mobile(),
        _web(
          (json) => catalogueAt(json, <String>['widgets', 'Button'])['facets'] = <Object?>[
            familyFacet('background'),
            familyFacet('pointer'),
          ],
        ),
      ];

      // Act
      final problems = <List<SpecProblem>>[for (final file in files) file.problemsAgainst(Spec.current)];

      // Assert
      expect(problems, <List<SpecProblem>>[<SpecProblem>[], <SpecProblem>[]]);
    });

    test('finds each facet a widget cannot list, and each value on a facet it does not list', () {
      // Arrange
      final mobile = _mobile((json) {
        catalogueAt(json, <String>['widgets', 'Button'])['facets'] = <Object?>[
          familyFacet('spacing'),
          familyFacet('spacing'),
          familyFacet('gaps'),
          familyFacet('pointer'),
          familyFacet('thumb.shape'),
        ];
        catalogueAt(json, <String>['widgets', 'Switch'])['facets'] = <Object?>[familyFacet('track.shape')];
        catalogueAt(json, <String>['widgets', 'Text'])['facets'] = <Object?>[familyFacet('colour')];
        catalogueAt(json, <String>['widgets', 'Button', 'variants', 'secondary'])['macos'] = catalogueButton(
          <String, Object?>{},
        );
      });

      // Act
      final problems = mobile.problemsAgainst(Spec.current);

      // Assert
      expect(_codes(problems), <String>[
        'duplicateName widgets[Button].facets[1]',
        'unknownFacet widgets[Button].facets[2]',
        'familyOutsideOwner widgets[Button].facets[3]',
        'unknownFacet widgets[Button].facets[4]',
        'unlistedFacet widgets[Button].variants[primary].all',
        'unlistedFacet widgets[Button].variants[primary].all',
        'unlistedFacet widgets[Button].variants[secondary].all',
        'familyOutsideOwner widgets[Button].variants[secondary].macos',
        'unlistedFacet widgets[Switch].variants[standard].all',
        'unknownFacet widgets[Text].facets[0]',
        'unlistedFacet widgets[Text].defaults.all',
      ]);
      expect(problems[4].message, 'sets background, which Button does not list in its facets.');
      expect(problems[8].message, 'sets track.background, which Switch does not list in its facets.');
      expect(problems[9].message, 'lists colour, which is not a parameter of RawText.');
    });

    test('takes a widget without facets as one the user cannot edit', () {
      // Arrange
      final web = _web((json) => catalogueAt(json, <String>['widgets', 'Button']).remove('facets'));

      // Act
      final problems = web.problemsAgainst(Spec.current);

      // Assert
      expect(_codes(problems), <String>['unlistedFacet widgets[Button].variants[primary].all']);
    });

    test('finds a widget and a theme part the description does not write for the family', () {
      // Arrange
      final json = jsonDecode(jsonEncode(Spec.current.toJson())) as Map<String, Object?>;
      for (final widget in json['widgets']! as List<Object?>) {
        final map = widget! as Map<String, Object?>;
        if (map['name'] == 'Button') map['families'] = <Object?>['mobile'];
      }
      final spec = Spec.fromJson(json);
      final spacing = <String, Object?>{
        ...catalogueAt(mobileJson(), <String>['theme', 'spacing']),
        'enormous': 1,
      }..remove('massive');
      final web = _web((json) => json['theme'] = <String, Object?>{'spacing': spacing, 'unknown': <String, Object?>{}});

      // Act
      final problems = web.problemsAgainst(spec);

      // Assert
      expect(_codes(problems), <String>[
        'unknownMember theme[spacing][enormous]',
        'missingValue theme[spacing]',
        'unknownThemePart theme[unknown]',
        'familyOutsideOwner widgets[Button].facets',
        'familyOutsideOwner widgets[Button].variants[primary]',
      ]);
    });
  });

  group('Catalogue.fromFamilies', () {
    test('puts the files together, each family under its own key, a variant in every family of its parent', () {
      // Arrange
      final files = <FamilyCatalogue>[_mobile(), _web()];

      // Act
      final catalogue = Catalogue.fromFamilies(files);

      // Assert
      expect(catalogue.version, '2026.12.2');
      expect(catalogue.theme['spacing']!.valueOf('small', PlatformFamily.mobile), const NumberStandard(8));
      final button = catalogue.widgets['Button']!;
      expect(button.doc, 'The buttons of the app.');
      expect(button.editableFacets.keys, <PlatformFamily>[PlatformFamily.mobile, PlatformFamily.web]);
      expect(button.variantsOf(PlatformFamily.web), <String>['primary', 'secondary']);
      expect(
        button.valuesOf(variant: 'secondary', platform: HostPlatform.ios),
        files.first.widgets['Button']!.valuesOf(variant: 'secondary', platform: HostPlatform.ios),
      );
      expect(catalogue.widgets.keys, <String>['Button', 'Switch', 'Text']);
    });

    test('gives back each file from the catalogue it makes', () {
      // Arrange
      final files = <FamilyCatalogue>[
        _mobile(),
        _web((json) {
          json['version'] = '2026.12.1';
          catalogueAt(json, <String>['widgets', 'Button'])['doc'] = 'The buttons of the app.';
          catalogueAt(json, <String>['widgets', 'Button', 'variants', 'primary'])['doc'] =
              'The button of the main action of a screen.';
          catalogueAt(json, <String>['widgets', 'Button', 'variants'])['secondary'] = <String, Object?>{
            'doc': 'The button of a second action.',
            'extends': 'primary',
          };
        }),
      ];
      final catalogue = Catalogue.fromFamilies(files);

      // Act
      final mobile = catalogue.toFamily(PlatformFamily.mobile);
      final web = catalogue.toFamily(PlatformFamily.web);
      final text = Catalogue.parse(catalogue.toJsonText());

      // Assert
      expect(mobile.toJsonText(), files.first.toJsonText());
      expect(web.toJsonText(), files.last.toJsonText());
      expect(text, catalogue);
      expect(catalogue.problemsAgainst(Spec.current), isEmpty);
    });

    test('refuses no file, two files of a family, and a variant that extends another one in each file', () {
      // Arrange
      final changes = <List<FamilyCatalogue> Function()>[
        () => <FamilyCatalogue>[],
        () => <FamilyCatalogue>[_mobile(), _mobile()],
        () => <FamilyCatalogue>[
          _mobile(),
          _web(
            (json) => catalogueAt(json, <String>['widgets', 'Button', 'variants'])['secondary'] = <String, Object?>{},
          ),
        ],
      ];

      // Act
      final calls = <Catalogue Function()>[for (final change in changes) () => Catalogue.fromFamilies(change())];

      // Assert
      for (final call in calls) {
        expect(call, throwsArgumentError);
      }
    });
  });

  group('Catalogue.toFamily', () {
    test('lists the facets the values set when the catalogue lists none', () {
      // Arrange
      final catalogue = Catalogue.fromJson(catalogueJson());

      // Act
      final files = catalogue.toFamilies();

      // Assert
      expect(files.map((file) => file.family), PlatformFamily.values);
      final mobile = files.first;
      expect(mobile.theme['spacing']!['small'], const NumberStandard(8));
      expect(mobile.widgets['Button']!.facetNames, <String>['background', 'foreground', 'spacing', 'motion']);
      expect(mobile.widgets['Text']!.facetNames, <String>['color']);
      expect(mobile.problemsAgainst(Spec.current), isEmpty);
      expect(files[1].widgets, isEmpty);
      expect(files[1].theme, isEmpty);
      expect(files[2].widgets.keys, <String>['Button']);
    });

    test('lists the facets set inside a part, as the part and the facet', () {
      // Arrange
      final background = catalogueObject('BackgroundFacet', <String, Object?>{
        'fill': catalogueObject('States', <String, Object?>{
          'normal': catalogueObject(
            'Fill',
            <String, Object?>{},
            constructor: 'color',
            positional: <Object?>[catalogueToken('colors.action.primary')],
          ),
        }),
      });
      final catalogue = Catalogue.fromJson(<String, Object?>{
        'version': '2026.12.1',
        'widgets': <String, Object?>{
          'Switch': <String, Object?>{
            'variants': <String, Object?>{
              'standard': <String, Object?>{
                'mobile': <String, Object?>{
                  'all': catalogueObject('SwitchStyle', <String, Object?>{
                    'track': catalogueObject('ControlPartStyle', <String, Object?>{'background': background}),
                  }),
                },
              },
            },
          },
        },
      });

      // Act
      final mobile = catalogue.toFamily(PlatformFamily.mobile);

      // Assert
      expect(mobile.widgets['Switch']!.facetNames, <String>['track.background']);
      expect(mobile.problemsAgainst(Spec.current), isEmpty);
    });

    test('keeps a widget that gives nothing in every family', () {
      // Arrange
      final catalogue = Catalogue.fromJson(<String, Object?>{
        'version': '2026.12.1',
        'widgets': <String, Object?>{
          'Gap': <String, Object?>{'doc': 'A gap.'},
        },
      });

      // Act
      final files = catalogue.toFamilies();

      // Assert
      expect(files.map((file) => file.widgets['Gap']!.doc), <String>['A gap.', 'A gap.', 'A gap.']);
      expect(Catalogue.fromFamilies(files), catalogue);
    });
  });

  group('Catalogue with the facets of a family', () {
    test('reads, writes and checks the facets a widget lists for a family', () {
      // Arrange
      final json = catalogueJson();
      final widgets = catalogueAt(json, <String>['widgets']);
      final button = catalogueAt(json, <String>['widgets', 'Button']);
      widgets['Button'] = <String, Object?>{
        'doc': button['doc'],
        'facets': <String, Object?>{
          'mobile': <Object?>[familyFacet('background', group: 'Fill'), familyFacet('gaps')],
        },
        'variants': button['variants'],
      };
      final text = '${const JsonEncoder.withIndent('  ').convert(json)}\n';

      // Act
      final catalogue = Catalogue.parse(text);
      final problems = catalogue.problemsAgainst(Spec.current);

      // Assert
      expect(catalogue.toJsonText(), text);
      expect(catalogue.widgets['Button']!.editableFacets[PlatformFamily.mobile]!.first.group, 'Fill');
      expect(_codes(problems), <String>[
        'unknownFacet widgets[Button].facets.mobile[1]',
        'unlistedFacet widgets[Button].variants[primary].mobile.all',
        'unlistedFacet widgets[Button].variants[primary].mobile.all',
        'unlistedFacet widgets[Button].variants[primary].mobile.all',
        'unlistedFacet widgets[Button].variants[primary].mobile.ios',
        'unlistedFacet widgets[Button].variants[secondary].mobile.all',
      ]);
    });
  });
}
