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

FamilyCatalogue _read({required Map<String, Object?> json, void Function(Map<String, Object?> json)? change}) {
  change?.call(json);
  return FamilyCatalogue.fromJson(json);
}

FamilyCatalogue _mobile([void Function(Map<String, Object?> json)? change]) =>
    _read(json: mobileJson(), change: change);

FamilyCatalogue _desktop([void Function(Map<String, Object?> json)? change]) =>
    _read(json: desktopJson(), change: change);

FamilyCatalogue _web([void Function(Map<String, Object?> json)? change]) => _read(json: webJson(), change: change);

SpecErrorCode? _errorOf(void Function(Map<String, Object?> json) change) {
  try {
    _mobile(change);
    return null;
  } on SpecFormatException catch (error) {
    return error.code;
  }
}

List<String> _codes(List<SpecProblem> problems) =>
    problems.map((problem) => '${problem.code.name} ${problem.path}').toList();

String _source(ObjectStandard? values) => values!.dartSource(tokens: Spec.current.tokenClassOf, isThemeStatic: true);

Map<String, Object?> _variant({required Map<String, Object?> json, required String widget, required String variant}) =>
    catalogueAt(json: json, keys: <String>['widgets', widget, 'variants', variant]);

Map<String, Object?> _fields(Map<String, Object?> object) =>
    (object['object']! as Map<String, Object?>)['fields']! as Map<String, Object?>;

const FamilyCatalogue _plainMobile = FamilyCatalogue(
  version: '2026.12.1',
  family: PlatformFamily.mobile,
  theme: <String, Map<String, StandardValue>>{
    'spacing': <String, StandardValue>{'small': NumberStandard(8)},
  },
  widgets: <String, FamilyWidget>{
    'Text': FamilyWidget(
      defaults: ObjectStandard(
        type: 'RawText',
        fields: <String, StandardValue>{'color': TokenStandard(path: 'colors.text.primary')},
      ),
      variants: <String, FamilyVariant>{
        'title': FamilyVariant(
          doc: 'A title.',
          values: ObjectStandard(
            type: 'RawText',
            fields: <String, StandardValue>{
              'shadows': ListStandard(type: 'Shadow', items: <StandardValue>[NumberStandard(2)]),
            },
          ),
        ),
      },
    ),
  },
);

void main() {
  group('FamilyCatalogue reading and writing', () {
    test('reads the family, its platforms, the theme, the widgets, their facets, variants and defaults', () {
      // Arrange
      final text = jsonEncode(mobileJson());

      // Act
      final mobile = FamilyCatalogue.parse(text);

      // Assert
      expect(mobile.version, '2026.12.1');
      expect(mobile.family, PlatformFamily.mobile);
      expect(mobile.platforms, <HostPlatform>[HostPlatform.android, HostPlatform.ios]);
      expect(
        mobile.theme['spacing']!['small'],
        const PlatformMapStandard(<String, StandardValue>{'android': NumberStandard(8), 'ios': NumberStandard(8)}),
      );
      final button = mobile.widgets['Button']!;
      expect(button.doc, 'The buttons of the app.');
      expect(button.facetNames, <String>['spacing', 'background', 'motion']);
      expect(button.editableFacets[1], const EditableFacet(name: 'background', group: 'Fill'));
      expect(button.variants.keys, <String>['primary', 'secondary']);
      expect(button.variants['secondary']!.extendsVariant, 'primary');
      expect(button.variants['primary']!.values!.type, 'ButtonStyle');
      expect(mobile.widgets['Text']!.defaults!.type, 'RawText');
    });

    test('writes back the JSON it read, on each family', () {
      // Arrange
      final texts = <Map<String, Object?>>[
        mobileJson(),
        desktopJson(),
        webJson(),
      ].map((json) => '${const JsonEncoder.withIndent('  ').convert(json)}\n').toList();

      // Act
      final written = texts.map((text) => FamilyCatalogue.parse(text).toJsonText()).toList();

      // Assert
      expect(written, texts);
    });

    test('refuses what does not fit the format', () {
      // Arrange
      final changes = <void Function(Map<String, Object?> json)>[
        (json) => json['version'] = '1.0.0',
        (json) => json['family'] = 'tablet',
        (json) => json.remove('family'),
        (json) => json.remove('platforms'),
        (json) => json['platforms'] = <Object?>['ios', 'android'],
        (json) => json['platforms'] = <Object?>['android', 'ios', 'macos'],
        (json) => catalogueAt(json: json, keys: <String>['widgets', 'Button'])['facets'] = <String, Object?>{},
        (json) =>
            catalogueAt(json: json, keys: <String>['widgets', 'Button'])['facets'] = <Object?>[<String, Object?>{}],
        (json) => _variant(json: json, widget: 'Button', variant: 'primary')['all'] = 1,
        (json) => _variant(json: json, widget: 'Button', variant: 'primary')['object'] = 1,
        (json) => catalogueAt(json: json, keys: <String>['widgets', 'Text'])['defaults'] = <String, Object?>{
          'all': catalogueObject(type: 'RawText', fields: <String, Object?>{}),
        },
      ];

      // Act
      final codes = changes.map(_errorOf).toList();

      // Assert
      expect(codes, <SpecErrorCode>[
        SpecErrorCode.wrongType,
        SpecErrorCode.wrongType,
        SpecErrorCode.missingKey,
        SpecErrorCode.missingKey,
        SpecErrorCode.wrongType,
        SpecErrorCode.wrongType,
        SpecErrorCode.notAList,
        SpecErrorCode.missingKey,
        SpecErrorCode.wrongType,
        SpecErrorCode.notAnObject,
        SpecErrorCode.wrongType,
      ]);
    });

    test('reads a variant with only its doc and the variant it extends as one without values', () {
      // Arrange
      final json = mobileJson();
      _variant(json: json, widget: 'Button', variant: 'secondary').remove('object');
      _variant(json: json, widget: 'Button', variant: 'secondary').remove('doc');

      // Act
      final secondary = FamilyCatalogue.fromJson(json).widgets['Button']!.variants['secondary']!;

      // Assert
      expect(secondary.values, isNull);
      expect(secondary.toJson(), <String, Object?>{'extends': 'primary'});
    });

    test('equals a catalogue read from the same JSON, and differs from another one', () {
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
    test('merges the variants it extends, field by field, each value written per platform', () {
      // Arrange
      final button = _mobile().widgets['Button']!;

      // Act
      final values = button.valuesOf('secondary')!;

      // Assert
      final spacing = values.fields['spacing']! as ObjectStandard;
      expect(
        spacing.fields['gap'],
        const PlatformMapStandard(<String, StandardValue>{
          'android': TokenStandard(path: 'spacing.small'),
          'ios': TokenStandard(path: 'spacing.medium'),
        }),
      );
      expect(values.fields.keys, <String>['background', 'spacing', 'motion']);
    });

    test('gives the values of one platform on the widget of a resolved catalogue', () {
      // Arrange
      final mobile = _mobile();

      // Act
      final ios = mobile.resolvedFor(HostPlatform.ios).widgets['Button']!.valuesOf('secondary');
      final android = mobile.resolvedFor(HostPlatform.android).widgets['Button']!.valuesOf('secondary');

      // Assert
      expect(_source(ios), contains('gap: Theme.spacing.medium'));
      expect(_source(android), contains('gap: Theme.spacing.small'));
      expect(_source(android), contains('Fill.color(Theme.colors.action.onPrimary)'));
      expect(_source(android), contains('MotionSpec.timing(duration: Theme.durations.fast)'));
    });

    test('gives nothing for a variant it does not have', () {
      // Arrange
      final button = _mobile().widgets['Button']!;

      // Act
      final values = button.valuesOf('tertiary');

      // Assert
      expect(values, isNull);
    });

    test('gives nothing for a variant that comes back to itself', () {
      // Arrange
      final button = _mobile(
        (json) => _variant(json: json, widget: 'Button', variant: 'primary')['extends'] = 'secondary',
      ).widgets['Button']!;

      // Act
      final values = button.valuesOf('secondary');

      // Assert
      expect(button.isCircular('secondary'), isTrue);
      expect(button.ancestorsOf('secondary'), <String>['primary']);
      expect(values, isNull);
    });
  });

  group('FamilyCatalogue.resolvedFor', () {
    test('gives the plain values of the theme and of the widgets of one platform', () {
      // Arrange
      final mobile = _mobile();

      // Act
      final ios = mobile.resolvedFor(HostPlatform.ios);

      // Assert
      expect(ios.version, '2026.12.1');
      expect(ios.platform, HostPlatform.ios);
      expect(ios.theme['spacing']!['small'], const NumberStandard(8));
      expect(ios.widgets['Text']!.defaults, isNot(isNull));
      expect(
        ios.widgets['Text']!.defaults,
        const ObjectStandard(
          type: 'RawText',
          fields: <String, StandardValue>{'color': TokenStandard(path: 'colors.text.primary')},
        ),
      );
      expect(ios.widgets['Button']!.facetNames, <String>['spacing', 'background', 'motion']);
      expect(ios.widgets['Button']!.variants['secondary']!.extendsVariant, 'primary');
    });

    test('gives equal widgets for the platforms whose values are equal, and different ones otherwise', () {
      // Arrange
      final mobile = _mobile();

      // Act
      final android = mobile.resolvedFor(HostPlatform.android);
      final ios = mobile.resolvedFor(HostPlatform.ios);

      // Assert
      expect(android.theme, ios.theme);
      expect(android.widgets['Switch'], ios.widgets['Switch']);
      expect(android.widgets['Text'], ios.widgets['Text']);
      expect(android.widgets['Button'], isNot(ios.widgets['Button']));
      expect(android, isNot(ios));
    });

    test('resolves each platform of desktop, and keeps the values of the web as they are', () {
      // Arrange
      final desktop = _desktop();
      final web = _web();

      // Act
      final platforms = desktop.platforms.map(desktop.resolvedFor).toList();
      final chromium = web.resolvedFor(HostPlatform.chromium);

      // Assert
      expect(desktop.platforms, <HostPlatform>[HostPlatform.macos, HostPlatform.windows, HostPlatform.linux]);
      expect(platforms.map((catalogue) => catalogue.widgets['Button']).toSet(), hasLength(1));
      expect(chromium.widgets, web.widgets);
      expect(web.platforms, isEmpty);
    });

    test('refuses a platform of another family', () {
      // Arrange
      final mobile = _mobile();

      // Act
      PlatformCatalogue resolve() => mobile.resolvedFor(HostPlatform.macos);

      // Assert
      expect(resolve, throwsArgumentError);
    });

    test('fails on a value that gives nothing for the platform', () {
      // Arrange
      final mobile = _mobile(
        (json) =>
            catalogueAt(json: json, keys: <String>['theme', 'spacing'])['small'] = <String, Object?>{'android': 8},
      );

      // Act
      PlatformCatalogue resolve() => mobile.resolvedFor(HostPlatform.ios);

      // Assert
      expect(resolve, throwsStateError);
    });
  });

  group('FamilyCatalogue.wrapped', () {
    test('writes each value that is not an object nor a list for every platform of mobile', () {
      // Arrange
      const plain = _plainMobile;

      // Act
      final json = plain.wrapped().toJson();

      // Assert
      expect(json['platforms'], <String>['android', 'ios']);
      expect(catalogueAt(json: json, keys: <String>['theme', 'spacing'])['small'], onMobile(8));
      final text = catalogueAt(json: json, keys: <String>['widgets', 'Text']);
      expect(
        _fields(text['defaults']! as Map<String, Object?>)['color'],
        onMobile(catalogueToken('colors.text.primary')),
      );
      expect(_fields(_variant(json: json, widget: 'Text', variant: 'title'))['shadows'], <String, Object?>{
        'list': <String, Object?>{
          'type': 'Shadow',
          'items': <Object?>[onMobile(2)],
        },
      });
      expect(_variant(json: json, widget: 'Text', variant: 'title')['doc'], 'A title.');
    });

    test('gives a catalogue that fits the format, reads back and resolves to the plain values on each platform', () {
      // Arrange
      final wrapped = _plainMobile.wrapped();

      // Act
      final read = FamilyCatalogue.parse(wrapped.toJsonText());
      final android = read.resolvedFor(HostPlatform.android);
      final ios = read.resolvedFor(HostPlatform.ios);

      // Assert
      expect(read, wrapped);
      expect(android.theme, _plainMobile.theme);
      expect(android.widgets, _plainMobile.widgets);
      expect(ios.widgets, _plainMobile.widgets);
    });

    test('changes nothing on a catalogue already written per platform, nor on the web', () {
      // Arrange
      final mobile = _mobile();
      final web = _web();

      // Act
      final mobileWrapped = mobile.wrapped();
      final webWrapped = web.wrapped();

      // Assert
      expect(mobileWrapped, mobile);
      expect(webWrapped, web);
    });

    test('writes each value for macOS, Windows and Linux on desktop', () {
      // Arrange
      const plain = FamilyCatalogue(
        version: '2026.12.3',
        family: PlatformFamily.desktop,
        theme: <String, Map<String, StandardValue>>{
          'spacing': <String, StandardValue>{'small': NumberStandard(8)},
        },
      );

      // Act
      final json = plain.wrapped().toJson();

      // Assert
      expect(json['platforms'], <String>['macos', 'windows', 'linux']);
      expect(catalogueAt(json: json, keys: <String>['theme', 'spacing'])['small'], onDesktop(8));
    });
  });

  group('FamilyCatalogue.problemsAgainst', () {
    test('finds nothing in catalogues that fit the description', () {
      // Arrange
      final files = <FamilyCatalogue>[_mobile(), _desktop(), _web()];

      // Act
      final problems = files.map((file) => file.problemsAgainst(Spec.current)).toList();

      // Assert
      expect(problems, <List<SpecProblem>>[<SpecProblem>[], <SpecProblem>[], <SpecProblem>[]]);
    });

    test('finds each value not written once per platform of mobile', () {
      // Arrange
      final mobile = _mobile((json) {
        final spacing = catalogueAt(json: json, keys: <String>['theme', 'spacing']);
        spacing['none'] = <String, Object?>{'android': 0};
        spacing['tiny'] = <String, Object?>{'all': 2, 'android': 2, 'ios': 2};
        spacing['extraSmall'] = <String, Object?>{...onMobile(4), 'macos': 4};
        spacing['small'] = 8;
        spacing['medium'] = <String, Object?>{'all': 12};
        final primary = _fields(_variant(json: json, widget: 'Button', variant: 'primary'));
        primary['spacing'] = onMobile(
          catalogueObject(type: 'SpacingFacet', fields: <String, Object?>{'gap': catalogueToken('spacing.small')}),
        );
        final motion = _fields(primary['motion']! as Map<String, Object?>);
        _fields(motion['effects']! as Map<String, Object?>)['duration'] = onMobile(<String, Object?>{
          'list': <String, Object?>{'type': 'Duration', 'items': <Object?>[]},
        });
        _fields(_variant(json: json, widget: 'Button', variant: 'secondary'))['background'] = familyFill(
          <String, Object?>{'token': 'colors.action.onPrimary', 'alpha': onMobile(0.5)},
        );
        final text = catalogueAt(json: json, keys: <String>['widgets', 'Text', 'defaults']);
        _fields(text)['color'] = onMobile(onMobile(catalogueToken('colors.text.primary')));
      });

      // Act
      final problems = mobile.problemsAgainst(Spec.current);

      // Assert
      expect(_codes(problems), <String>[
        'missingPlatform theme[spacing][none]',
        'unknownPlatform theme[spacing][tiny].all',
        'unknownPlatform theme[spacing][extraSmall].macos',
        'missingPlatformMap theme[spacing][small]',
        'missingPlatform theme[spacing][medium]',
        'missingPlatform theme[spacing][medium]',
        'unknownPlatform theme[spacing][medium].all',
        'platformMapOnStructure widgets[Button].variants[primary].spacing.android',
        'platformMapOnStructure widgets[Button].variants[primary].spacing.ios',
        'platformMapOnStructure widgets[Button].variants[primary].motion.effects.duration.android',
        'platformMapOnStructure widgets[Button].variants[primary].motion.effects.duration.ios',
        'missingPlatformMap widgets[Button].variants[secondary].background.fill.normal.positional[0]',
        'nestedPlatformMap widgets[Button].variants[secondary].background.fill.normal.positional[0]',
        'nestedPlatformMap widgets[Text].defaults.color.android',
        'nestedPlatformMap widgets[Text].defaults.color.ios',
      ]);
      expect(problems.first.message, 'gives no value for ios.');
      expect(problems[3].message, 'is written once, where mobile takes it for android, ios.');
    });

    test('finds each value written per platform on the web, and each platform of desktop left out', () {
      // Arrange
      final web = _web((json) {
        json['theme'] = <String, Object?>{
          'spacing': <String, Object?>{...familySpacing((value) => value), 'small': onMobile(8)},
        };
        _fields(_variant(json: json, widget: 'Button', variant: 'primary'))['background'] = familyFill(
          <String, Object?>{'token': 'colors.action.primary', 'alpha': onMobile(0.5)},
        );
        _fields(_variant(json: json, widget: 'Button', variant: 'primary'))['effects'] = <String, Object?>{
          'list': <String, Object?>{
            'type': 'FeedbackEffect',
            'items': <Object?>[1, onMobile(2)],
          },
        };
      });
      final desktop = _desktop((json) {
        final background =
            _fields(_variant(json: json, widget: 'Button', variant: 'primary'))['background']! as Map<String, Object?>;
        final fill = _fields(_fields(background)['fill']! as Map<String, Object?>);
        final positional = (fill['normal']! as Map<String, Object?>)['object']! as Map<String, Object?>;
        positional['positional'] = <Object?>[
          <String, Object?>{
            'macos': catalogueToken('colors.action.primary'),
            'ios': catalogueToken('colors.action.primary'),
          },
        ];
      });

      // Act
      final webCodes = _codes(web.problemsAgainst(Spec.current)).where((code) => code.startsWith('platformMap'));
      final desktopCodes = _codes(desktop.problemsAgainst(Spec.current));

      // Assert
      expect(webCodes, <String>[
        'platformMapOnWeb theme[spacing][small]',
        'platformMapOnWeb widgets[Button].variants[primary].background.fill.normal.positional[0]',
        'platformMapOnWeb widgets[Button].variants[primary].effects[1]',
      ]);
      expect(desktopCodes, <String>[
        'missingPlatform widgets[Button].variants[primary].background.fill.normal.positional[0]',
        'missingPlatform widgets[Button].variants[primary].background.fill.normal.positional[0]',
        'unknownPlatform widgets[Button].variants[primary].background.fill.normal.positional[0].ios',
      ]);
    });

    test('finds each value that does not fit', () {
      // Arrange
      final mobile = _mobile((json) {
        final spacing = catalogueAt(json: json, keys: <String>['theme', 'spacing']);
        spacing
          ..remove('massive')
          ..['enormous'] = onMobile(64)
          ..['icon.unknown'] = onMobile(1);
        catalogueAt(json: json, keys: <String>['theme'])['buttons'] = <String, Object?>{};
        catalogueAt(json: json, keys: <String>['theme'])['paddings'] = <String, Object?>{};
        final variants = catalogueAt(json: json, keys: <String>['widgets', 'Button', 'variants']);
        variants['tertiary'] = <String, Object?>{
          'extends': 'quaternary',
          ...catalogueButton(<String, Object?>{
            'motion': catalogueObject(
              type: 'MotionFacet',
              fields: <String, Object?>{
                'effects': catalogueObject(
                  type: 'MotionSpec',
                  fields: <String, Object?>{
                    'duration': onMobile(<String, Object?>{'milliseconds': 200}),
                    'curve': onMobile(<String, Object?>{'code': 'Cubic(0.2, 0, 0, 1)'}),
                  },
                  constructor: 'timing',
                ),
              },
            ),
            'spacing': catalogueObject(
              type: 'SpacingFacet',
              fields: <String, Object?>{
                'gap': onMobile(<String, Object?>{'code': 'const Spacing().small'}),
                'width': onMobile(catalogueToken('spacing.unknown')),
              },
            ),
          }),
        };
        variants['quinary'] = catalogueObject(type: 'SurfaceStyle', fields: <String, Object?>{});
        final widgets = catalogueAt(json: json, keys: <String>['widgets']);
        widgets['Gap'] = <String, Object?>{
          'variants': <String, Object?>{'small': <String, Object?>{}},
        };
        widgets['Pressable'] = <String, Object?>{
          'variants': <String, Object?>{'card': <String, Object?>{}},
        };
        widgets['Card'] = <String, Object?>{};
      });

      // Act
      final problems = mobile.problemsAgainst(Spec.current);

      // Assert
      expect(_codes(problems), <String>[
        'unknownMember theme[spacing][enormous]',
        'unknownMember theme[spacing][icon.unknown]',
        'missingValue theme[spacing]',
        'unknownThemePart theme[buttons]',
        'unknownThemePart theme[paddings]',
        'unknownVariant widgets[Button].variants[tertiary].extends',
        'unknownToken widgets[Button].variants[tertiary]',
        'unknownMember widgets[Button].variants[tertiary]',
        'partInstance widgets[Button].variants[tertiary]',
        'literalMotion widgets[Button].variants[tertiary]',
        'literalMotion widgets[Button].variants[tertiary]',
        'unknownType widgets[Button].variants[quinary]',
        'unknownVariant widgets[Gap].variants',
        'unknownVariant widgets[Pressable].variants',
        'unknownWidget widgets[Card]',
      ]);
    });

    test('finds a read of the theme in code that names no token, such as a size the theme lacks', () {
      // Arrange
      final mobile = _mobile((json) {
        final variants = catalogueAt(json: json, keys: <String>['widgets', 'Button', 'variants']);
        variants['tertiary'] = catalogueButton(<String, Object?>{
          'spacing': catalogueObject(
            type: 'SpacingFacet',
            fields: <String, Object?>{
              'gap': onMobile(<String, Object?>{'code': 'Theme.spacing.standard'}),
            },
          ),
        });
      });

      // Act
      final problems = mobile.problemsAgainst(Spec.current);

      // Assert
      expect(_codes(problems), <String>['unknownToken widgets[Button].variants[tertiary]']);
    });

    test('finds each facet a widget cannot list, and each value on a facet it does not list', () {
      // Arrange
      final mobile = _mobile((json) {
        catalogueAt(json: json, keys: <String>['widgets', 'Button'])['facets'] = <Object?>[
          familyFacet(name: 'spacing'),
          familyFacet(name: 'spacing'),
          familyFacet(name: 'gaps'),
          familyFacet(name: 'pointer'),
          familyFacet(name: 'thumb.shape'),
        ];
        catalogueAt(json: json, keys: <String>['widgets', 'Switch'])['facets'] = <Object?>[
          familyFacet(name: 'track.shape'),
        ];
        catalogueAt(json: json, keys: <String>['widgets', 'Text'])['facets'] = <Object?>[familyFacet(name: 'colour')];
      });

      // Act
      final problems = mobile.problemsAgainst(Spec.current);

      // Assert
      expect(_codes(problems), <String>[
        'duplicateName widgets[Button].facets[1]',
        'unknownFacet widgets[Button].facets[2]',
        'familyOutsideOwner widgets[Button].facets[3]',
        'unknownFacet widgets[Button].facets[4]',
        'unlistedFacet widgets[Button].variants[primary]',
        'unlistedFacet widgets[Button].variants[primary]',
        'unlistedFacet widgets[Button].variants[secondary]',
        'unlistedFacet widgets[Switch].variants[standard]',
        'unknownFacet widgets[Text].facets[0]',
        'unlistedFacet widgets[Text].defaults',
      ]);
      expect(problems[4].message, 'sets background, which Button does not list in its facets.');
      expect(problems[7].message, 'sets track.background, which Switch does not list in its facets.');
      expect(problems[8].message, 'lists colour, which is not a parameter of RawText.');
    });

    test('takes a widget without facets as one the user cannot edit', () {
      // Arrange
      final web = _web((json) => catalogueAt(json: json, keys: <String>['widgets', 'Button']).remove('facets'));

      // Act
      final problems = web.problemsAgainst(Spec.current);

      // Assert
      expect(_codes(problems), <String>['unlistedFacet widgets[Button].variants[primary]']);
    });

    test('finds a widget and a theme part the description does not write for the family', () {
      // Arrange
      final json = jsonDecode(jsonEncode(Spec.current.toJson())) as Map<String, Object?>;
      for (final widget in json['widgets']! as List<Object?>) {
        final map = widget! as Map<String, Object?>;
        if (map['name'] == 'Button') map['families'] = <Object?>['mobile'];
      }
      final spec = Spec.fromJson(json);
      final spacing = <String, Object?>{...familySpacing((value) => value), 'enormous': 1}..remove('massive');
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

    test('finds a theme part the description does not write for the family, and leaves no token of a group out', () {
      // Arrange
      final json = jsonDecode(jsonEncode(Spec.current.toJson())) as Map<String, Object?>;
      for (final part in json['themeParts']! as List<Object?>) {
        final map = part! as Map<String, Object?>;
        if (map['name'] == 'spacing') map['families'] = <Object?>['mobile'];
      }
      final spec = Spec.fromJson(json);
      final web = _web((json) => json['theme'] = <String, Object?>{'spacing': familySpacing((value) => value)});
      final mobile = _mobile(
        (json) => catalogueAt(json: json, keys: <String>['theme'])['colors'] = <String, Object?>{
          'action.primary': onMobile(catalogueToken('colors.action.onPrimary')),
        },
      );

      // Act
      final webProblems = web.problemsAgainst(spec);
      final mobileProblems = mobile.problemsAgainst(Spec.current);

      // Assert
      expect(_codes(webProblems).first, 'familyOutsideOwner theme[spacing]');
      expect(webProblems.first.message, 'names web, which spacing is not written for.');
      expect(_codes(mobileProblems), everyElement('missingValue theme[colors]'));
      expect(mobileProblems.map((problem) => problem.message), contains('gives no value to colors.action.onPrimary.'));
      expect(
        mobileProblems.map((problem) => problem.message),
        isNot(contains('gives no value to colors.action.primary.')),
      );
    });

    test('finds variants that extend each other and a curve written by hand', () {
      // Arrange
      final mobile = _mobile((json) {
        final variants = catalogueAt(json: json, keys: <String>['widgets', 'Button', 'variants']);
        variants['tertiary'] = <String, Object?>{'extends': 'quaternary'};
        variants['quaternary'] = <String, Object?>{
          'extends': 'tertiary',
          ...catalogueButton(<String, Object?>{
            'motion': catalogueObject(
              type: 'MotionFacet',
              fields: <String, Object?>{
                'effects': catalogueObject(
                  type: 'MotionSpec',
                  fields: <String, Object?>{
                    'curve': onMobile(<String, Object?>{
                      'cubic': <Object?>[0.2, 0, 0, 1],
                    }),
                  },
                  constructor: 'timing',
                ),
              },
            ),
          }),
        };
      });

      // Act
      final problems = mobile.problemsAgainst(Spec.current);

      // Assert
      expect(_codes(problems), <String>[
        'unknownVariant widgets[Button].variants[tertiary].extends',
        'unknownVariant widgets[Button].variants[quaternary].extends',
        'literalMotion widgets[Button].variants[quaternary]',
      ]);
      expect(problems.first.message, 'comes back to tertiary.');
      expect(problems.last.message, 'writes a curve by hand: name a token of easings.');
    });
  });
}
