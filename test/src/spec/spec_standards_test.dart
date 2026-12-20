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

const StatesSpec _states = StatesSpec(inLayer: <String>['pressed'], layers: <String>['error']);

const List<PlatformFamily> _all = PlatformFamily.values;

ThemePartSpec _part(StandardValue standard, {String type = 'Object'}) => ThemePartSpec(
  name: 'surfaces',
  className: 'Surfaces',
  baseClass: 'BaseSurfaces',
  file: 'lib/gen/widgets/styles/surfaces.g.dart',
  families: _all,
  fields: <FieldSpec>[
    FieldSpec(name: 'pressable', type: TypeSpec.parse(type), standard: standard),
    FieldSpec(
      name: 'pressed',
      type: TypeSpec.parse('double'),
      standards: const <PlatformFamily, StandardValue>{PlatformFamily.web: NumberStandard(1)},
    ),
  ],
  groups: const <ThemeGroupSpec>[
    ThemeGroupSpec(
      name: 'action',
      className: 'ActionColors',
      fields: <FieldSpec>[FieldSpec(name: 'primary', type: NamedTypeSpec('double'))],
    ),
  ],
);

const List<ValueSpec> _values = <ValueSpec>[
  ValueSpec(
    name: 'Point',
    kind: ValueKind.data,
    fields: <FieldSpec>[FieldSpec(name: 'x', type: NamedTypeSpec('double'))],
  ),
  ValueSpec(
    name: 'Fill',
    kind: ValueKind.sealed,
    variants: <VariantSpec>[
      VariantSpec(
        name: 'ColorFill',
        constructor: 'color',
        fields: <FieldSpec>[FieldSpec(name: 'color', type: NamedTypeSpec('double'))],
      ),
    ],
  ),
  ValueSpec(name: 'ShapePath', kind: ValueKind.extended),
  ValueSpec(name: 'Color', kind: ValueKind.external),
];

const List<EnumSpec> _enums = <EnumSpec>[
  EnumSpec(
    name: 'Axis',
    origin: EnumOrigin.external,
    values: <EnumValueSpec>[EnumValueSpec(name: 'vertical')],
  ),
];

const List<FacetSpec> _facets = <FacetSpec>[
  FacetSpec(
    name: 'border',
    className: 'BorderFacet',
    mixin: 'HasBorder',
    families: _all,
    fields: <FieldSpec>[FieldSpec(name: 'width', type: NamedTypeSpec('double', isNullable: true))],
  ),
];

const List<StyleSpec> _styles = <StyleSpec>[
  StyleSpec(name: 'SurfaceStyle', facets: <String>['border']),
  StyleSpec(
    name: 'SwitchStyle',
    facets: <String>['border'],
    parts: <PartSpec>[PartSpec(name: 'track', style: 'SurfaceStyle')],
  ),
];

List<SpecProblem> _problemsOf(StandardValue standard) => Spec(
  fiberApp: '2.0.0',
  states: _states,
  facets: _facets,
  styles: _styles,
  themeParts: <ThemePartSpec>[_part(standard)],
  values: _values,
  enums: _enums,
).problems;

void main() {
  group('FieldSpec standards', () {
    test('gives the standard of a family, or the one of every family', () {
      // Arrange
      final spec = Spec.fromJson(specFixture());
      final small = spec.themePartNamed('spacing')!.fieldNamed('small')!;

      // Act
      final standards = <StandardValue?>[for (final family in _all) small.standardFor(family)];

      // Assert
      expect(standards, const <StandardValue>[NumberStandard(12), NumberStandard(8), NumberStandard(12)]);
    });

    test('skips a standard for a family a newer description may add', () {
      // Arrange
      final json = specFixture();
      final spacing = (json['themeParts']! as List<Object?>)[2]! as Map<String, Object?>;
      ((spacing['fields']! as List<Object?>).first! as Map<String, Object?>)['standards'] = <String, Object?>{
        'watch': 1,
        'web': 2,
      };

      // Act
      final small = Spec.fromJson(json).themePartNamed('spacing')!.fieldNamed('small')!;

      // Assert
      expect(small.standards, const <PlatformFamily, StandardValue>{PlatformFamily.web: NumberStandard(2)});
    });
  });

  group('Spec.tokenClassOf', () {
    test('finds the class that holds a token of a part or of a group', () {
      // Arrange
      final spec = Spec.fromJson(specFixture());

      // Act
      final classes = <String?>[
        spec.tokenClassOf('spacing.small'),
        spec.tokenClassOf('colors.action.primary'),
        spec.tokenClassOf('colors.action.unknown'),
        spec.tokenClassOf('colors.unknown.primary'),
        spec.tokenClassOf('unknown.small'),
        spec.tokenClassOf('spacing'),
      ];

      // Assert
      expect(classes, <String?>['Spacing', 'ActionColors', null, null, null, null]);
    });

    test('writes a standard through the description', () {
      // Arrange
      final spec = Spec.fromJson(specFixture());
      final highlight = spec.themePartNamed('colors')!.groupNamed('action')!.fieldNamed('highlight')!;

      // Act
      final source = highlight.standard!.dartSource(tokens: spec.tokenClassOf);

      // Assert
      expect(source, 'const ActionColors().primary.withValues(alpha: const Spacing().small)');
    });
  });

  group('Spec.problems of standards', () {
    test('finds no problem in standards that hold together', () {
      // Arrange
      const standard = ListStandard(
        type: 'Object',
        items: <StandardValue>[
          ObjectStandard(
            type: 'SurfaceStyle',
            fields: <String, StandardValue>{
              'border': ObjectStandard(
                type: 'BorderFacet',
                fields: <String, StandardValue>{'width': TokenStandard('surfaces.pressed')},
              ),
            },
          ),
          ObjectStandard(type: 'Point', fields: <String, StandardValue>{'x': TokenStandard('surfaces.action.primary')}),
          ObjectStandard(
            type: 'Fill',
            constructor: 'color',
            fields: <String, StandardValue>{'color': NumberStandard(1)},
          ),
          ObjectStandard(type: 'ColorFill', fields: <String, StandardValue>{'color': NumberStandard(1)}),
          ObjectStandard(type: 'ShapePath', fields: <String, StandardValue>{'any': NumberStandard(1)}),
          ObjectStandard(
            type: 'Color',
            positional: <StandardValue>[EnumStandard(type: 'Axis', value: 'vertical')],
          ),
          ObjectStandard(type: 'Fill', fields: <String, StandardValue>{'any': NumberStandard(1)}),
          ObjectStandard(type: 'Fill', constructor: 'image'),
          EnumStandard(type: 'Unknown', value: 'any'),
        ],
      );

      // Act
      final problems = _problemsOf(standard);

      // Assert
      expect(problems, isEmpty);
    });

    test('finds unknown tokens, types, fields and enum values', () {
      // Arrange
      const standard = ObjectStandard(
        type: 'SurfaceStyle',
        fields: <String, StandardValue>{
          'shadow': NumberStandard(1),
          'border': ObjectStandard(
            type: 'BorderFacet',
            fields: <String, StandardValue>{
              'width': TokenStandard(
                'surfaces.unknown',
                alpha: EnumStandard(type: 'Axis', value: 'diagonal'),
              ),
            },
          ),
          'list': ListStandard(
            type: 'Object',
            items: <StandardValue>[
              ObjectStandard(type: 'Unknown'),
              EnumStandard(type: 'Axis', value: 'sideways'),
            ],
          ),
        },
      );

      // Act
      final problems = _problemsOf(standard);

      // Assert
      expect(problems.map((problem) => '${problem.code.name} ${problem.path}'), <String>[
        'unknownToken themeParts[surfaces].fields[pressable].standard',
        'unknownMember themeParts[surfaces].fields[pressable].standard',
        'unknownMember themeParts[surfaces].fields[pressable].standard',
        'unknownType themeParts[surfaces].fields[pressable].standard',
        'unknownMember themeParts[surfaces].fields[pressable].standard',
        'unknownMember themeParts[surfaces].fields[pressable].standard',
      ]);
    });

    test('accepts the parts of a composed style next to its facets', () {
      // Arrange
      const standard = ObjectStandard(
        type: 'SwitchStyle',
        fields: <String, StandardValue>{
          'border': ObjectStandard(type: 'BorderFacet'),
          'track': ObjectStandard(type: 'SurfaceStyle'),
          'thumb': ObjectStandard(type: 'SurfaceStyle'),
        },
      );

      // Act
      final problems = _problemsOf(standard);

      // Assert
      expect(problems.map((problem) => problem.message), <String>['gives "thumb", which SwitchStyle does not have.']);
    });

    test('checks the standards of every family', () {
      // Arrange
      const spec = Spec(
        fiberApp: '2.0.0',
        states: _states,
        themeParts: <ThemePartSpec>[
          ThemePartSpec(
            name: 'spacing',
            className: 'Spacing',
            baseClass: 'BaseSpacing',
            file: 'lib/src/common/theme/spacing.dart',
            families: _all,
            fields: <FieldSpec>[
              FieldSpec(
                name: 'small',
                type: NamedTypeSpec('double'),
                standards: <PlatformFamily, StandardValue>{PlatformFamily.desktop: TokenStandard('spacing.large')},
              ),
            ],
          ),
        ],
      );

      // Act
      final paths = <String>[for (final problem in spec.problems) problem.path];

      // Assert
      expect(paths, <String>['themeParts[spacing].fields[small].standards.desktop']);
    });
    test('finds a token the family of a standard does not have', () {
      // Arrange
      const spec = Spec(
        fiberApp: '2.0.0',
        states: _states,
        themeParts: <ThemePartSpec>[
          ThemePartSpec(
            name: 'fonts',
            className: 'Fonts',
            baseClass: 'BaseFonts',
            file: 'lib/src/common/theme/fonts.dart',
            families: _all,
            fields: <FieldSpec>[
              FieldSpec(name: 'body1', type: NamedTypeSpec('double')),
              FieldSpec(
                name: 'body2',
                type: NamedTypeSpec('double'),
                families: <PlatformFamily>[PlatformFamily.mobile],
              ),
              FieldSpec(
                name: 'label',
                type: NamedTypeSpec('double'),
                standard: TokenStandard('fonts.body2'),
                standards: <PlatformFamily, StandardValue>{
                  PlatformFamily.mobile: TokenStandard('fonts.body2'),
                  PlatformFamily.desktop: TokenStandard('fonts.body2'),
                  PlatformFamily.web: TokenStandard('fonts.body1'),
                },
              ),
              FieldSpec(
                name: 'caption',
                type: NamedTypeSpec('double'),
                standard: TokenStandard('fonts.body2'),
                standards: <PlatformFamily, StandardValue>{PlatformFamily.mobile: TokenStandard('fonts.body2')},
              ),
            ],
          ),
        ],
      );

      // Act
      final problems = <String>[for (final problem in spec.problems) '${problem.path} ${problem.message}'];

      // Assert
      expect(problems, <String>[
        'themeParts[fonts].fields[label].standards.desktop names "fonts.body2", which the desktop family does not have.',
        'themeParts[fonts].fields[caption].standard names "fonts.body2", which the desktop family does not have.',
        'themeParts[fonts].fields[caption].standard names "fonts.body2", which the web family does not have.',
      ]);
    });
  });
}
