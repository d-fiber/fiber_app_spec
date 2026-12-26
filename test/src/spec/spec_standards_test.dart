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

const ThemePartSpec _shapes = ThemePartSpec(
  name: 'shapes',
  className: 'Shapes',
  baseClass: 'BaseShapes',
  file: 'lib/gen/theme/shapes.g.dart',
  families: _all,
  fields: <FieldSpec>[
    FieldSpec(
      name: 'pressed',
      type: NamedTypeSpec(name: 'double'),
    ),
  ],
  groups: <ThemeGroupSpec>[
    ThemeGroupSpec(
      name: 'action',
      className: 'ActionShapes',
      fields: <FieldSpec>[
        FieldSpec(
          name: 'primary',
          type: NamedTypeSpec(name: 'double'),
        ),
      ],
    ),
  ],
);

const List<ValueSpec> _values = <ValueSpec>[
  DataValueSpec(
    name: 'Point',
    fields: <FieldSpec>[
      FieldSpec(
        name: 'x',
        type: NamedTypeSpec(name: 'double'),
      ),
    ],
  ),
  SealedValueSpec(
    name: 'Fill',
    variants: <VariantSpec>[
      VariantSpec(
        name: 'ColorFill',
        constructor: 'color',
        fields: <FieldSpec>[
          FieldSpec(
            name: 'color',
            type: NamedTypeSpec(name: 'double'),
          ),
        ],
      ),
    ],
  ),
  ExtendedValueSpec(name: 'ShapePath'),
  ExternalValueSpec(name: 'Color'),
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
    fields: <FieldSpec>[
      FieldSpec(
        name: 'width',
        type: NamedTypeSpec(name: 'double', isNullable: true),
      ),
    ],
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

List<SpecProblem> _problemsOf(StandardValue standard) => const Spec(
  fiberApp: '2.0.0',
  states: _states,
  facets: _facets,
  styles: _styles,
  themeParts: <ThemePartSpec>[_shapes],
  values: _values,
  enums: _enums,
).checker.standardProblems(path: 'value', standard: standard, families: _all);

void main() {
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
      const highlight = TokenStandard(
        path: 'colors.action.primary',
        alpha: TokenStandard(path: 'spacing.small'),
      );

      // Act
      final source = highlight.dartSource(tokens: spec.tokenClassOf);

      // Assert
      expect(source, 'const ActionColors().primary.withValues(alpha: const Spacing().small)');
    });
  });

  group('Spec.problems of standards', () {
    test('reports a read of the theme in code that names no token', () {
      // Arrange
      const standard = ListStandard(
        type: 'double',
        items: <StandardValue>[
          CodeStandard('Theme.shapes.pressed * 2'),
          CodeStandard('Theme.shapes.action.primary.abs()'),
          CodeStandard('Theme.shapes.action.standard'),
          CodeStandard('Theme.shapes.unknown'),
          CodeStandard('Theme.of(context)'),
        ],
      );

      // Act
      final problems = _problemsOf(standard);

      // Assert
      const missingGroupField =
          'reads Theme.shapes.action.standard in "Theme.shapes.action.standard", which the theme '
          'does not have.';
      expect(problems.map((problem) => '${problem.code.name} ${problem.message}'), <String>[
        'unknownToken $missingGroupField',
        'unknownToken reads Theme.shapes.unknown in "Theme.shapes.unknown", which the theme does not have.',
      ]);
    });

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
                fields: <String, StandardValue>{'width': TokenStandard(path: 'shapes.pressed')},
              ),
            },
          ),
          ObjectStandard(
            type: 'Point',
            fields: <String, StandardValue>{'x': TokenStandard(path: 'shapes.action.primary')},
          ),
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
                path: 'shapes.unknown',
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
        'unknownToken value',
        'unknownMember value',
        'unknownMember value',
        'unknownType value',
        'unknownMember value',
        'unknownMember value',
      ]);
    });

    test('finds each value of an enum set its enum does not have', () {
      // Arrange
      const standard = EnumSetStandard(type: 'Axis', values: <String>['vertical', 'sideways', 'diagonal']);

      // Act
      final problems = _problemsOf(standard);

      // Assert
      expect(problems.map((problem) => problem.message), <String>[
        'names "sideways", which is not a value of Axis.',
        'names "diagonal", which is not a value of Axis.',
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
            file: 'lib/gen/theme/fonts.g.dart',
            families: _all,
            fields: <FieldSpec>[
              FieldSpec(
                name: 'body1',
                type: NamedTypeSpec(name: 'double'),
              ),
              FieldSpec(
                name: 'body2',
                type: NamedTypeSpec(name: 'double'),
                families: <PlatformFamily>[PlatformFamily.mobile],
              ),
            ],
          ),
        ],
      );
      const body2 = TokenStandard(path: 'fonts.body2');

      // Act
      final problems = <String>[
        for (final families in <List<PlatformFamily>>[
          <PlatformFamily>[PlatformFamily.mobile],
          _all,
        ])
          for (final problem in spec.checker.standardProblems(path: 'caption', standard: body2, families: families))
            '${problem.path} ${problem.message}',
      ];

      // Assert
      expect(problems, <String>[
        'caption names "fonts.body2", which the desktop family does not have.',
        'caption names "fonts.body2", which the web family does not have.',
      ]);
    });
  });
}
