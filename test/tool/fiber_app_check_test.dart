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

import 'dart:io';

import 'package:fiber_app_spec/fiber_app_spec.dart';
import 'package:test/test.dart';

import '../../tool/src/fiber_app_reader.dart';
import '../../tool/src/flutter_enums.dart';
import '../../tool/src/source_index.dart';
import '../../tool/src/spec_builder.dart';
import '../../tool/src/spec_diff.dart';
import '../../tool/src/theme_check.dart';
import 'fake_fiber_app.dart';

const List<PlatformFamily> _all = PlatformFamily.values;

const Spec _empty = Spec(
  fiberApp: '2.0.0',
  states: StatesSpec(inLayer: <String>[], layers: <String>[]),
);

const ThemePartSpec _colors = ThemePartSpec(
  name: 'colors',
  className: 'Colors',
  baseClass: 'BaseColors',
  file: 'lib/src/common/theme/colors.dart',
  families: _all,
  groups: <ThemeGroupSpec>[
    ThemeGroupSpec(
      name: 'action',
      className: 'ActionColors',
      baseClass: 'BaseActionColors',
      isRequired: true,
      fields: <FieldSpec>[
        FieldSpec(
          name: 'primary',
          type: NamedTypeSpec(name: 'Color'),
          isRequired: true,
        ),
        FieldSpec(
          name: 'tint',
          type: NamedTypeSpec(name: 'Color'),
          isRequired: true,
        ),
      ],
    ),
  ],
);

void main() {
  late String root;

  setUpAll(() => root = writeFakeFiberApp());

  tearDownAll(() => Directory(root).deleteSync(recursive: true));

  group('SpecBuilder', () {
    test('describes the facets, styles, widgets, values, enums and states of fiber_app', () {
      // Arrange
      final builder = SpecBuilder(fiberApp: root, curated: _empty);

      // Act
      final spec = builder.build();

      // Assert
      expect(spec.fiberApp, '2.0.0');
      expect(spec.states.inLayer, <String>['disabled', 'pressed']);
      expect(spec.states.layers, <String>['error', 'selected']);
      expect(spec.facets.map((facet) => facet.name), <String>['border', 'pointer', 'wrong']);
      final border = spec.facetNamed('border')!;
      expect(border.className, 'BorderFacet');
      expect(border.mixin, 'HasBorder');
      expect(border.file, 'src/border/border_facet.dart');
      expect(border.doc, 'The border of a widget.');
      expect(border.fieldNamed('width')!.defaultValue, const NumberDefault(1));
      expect(border.fieldNamed('style')!.defaultValue, const EnumDefault('solid'));
      expect(spec.facetNamed('pointer')!.families, <PlatformFamily>[PlatformFamily.desktop, PlatformFamily.web]);
      expect(spec.styles.single.facets, <String>['border', 'pointer']);
      expect(spec.widgets.map((widget) => widget.name), <String>['RawSurface', 'Pressable']);
      final surface = spec.widgetNamed('RawSurface')!;
      expect(surface.kind, WidgetKind.raw);
      expect(surface.file, 'src/surface/raw_surface.dart');
      expect(surface.slots.map((field) => field.name), <String>['child']);
      expect(surface.parameters.map((field) => field.name), <String>['onTap']);
      final pressable = spec.widgetNamed('Pressable')!;
      expect(pressable.kind, WidgetKind.themed);
      expect(pressable.doc, 'A surface that answers a tap.');
      expect(pressable.file, 'src/interaction/raw_pressable.dart');
      expect(pressable.variants, const CatalogueVariantsSpec(unnamed: 'pressable'));
      final fill = spec.valueNamed('Fill')! as SealedValueSpec;
      expect(fill.variants.map((variant) => '${variant.name}:${variant.constructor}'), <String>[
        'ColorFill:color',
        'NoFill:none',
        'GradientFill:null',
      ]);
      final colorFill = fill.variants.first;
      expect(colorFill.fields.map((field) => field.name), <String>['color', 'label', 'path', 'labels', 'twice']);
      expect(colorFill.fields.first.isPositional, isTrue);
      expect(colorFill.fields[1].defaultValue, const StringDefault('paint'));
      expect(colorFill.fields[3].defaultValue, const CodeDefault('const Labels()'));
      final gradient = fill.variants.last;
      expect(gradient.fields.map((field) => field.defaultValue), const <SpecDefault>[
        CodeDefault('const <double>[]'),
        NumberDefault(2),
        BoolDefault(true),
        CodeDefault('Untyped.x'),
      ]);
      expect(spec.valueNamed('ShapePath'), isA<ExtendedValueSpec>());
      expect(spec.valueNamed('Tint'), isA<ExtendedValueSpec>());
      expect(spec.valueNamed('Tint')!.doc, 'A tint the app gives.');
      expect((spec.valueNamed('Labels')! as DataValueSpec).fields.map((field) => field.name), <String>['first']);
      expect(spec.valueNamed('States')!.typeParameters, <String>['T']);
      expect(spec.valueNamed('Color'), isA<ExternalValueSpec>());
      expect(spec.valueNamed('BorderFacet'), isNull);
      expect(spec.enumNamed('StrokeStyle')!.values.first.doc, 'One line.');
      expect(builder.externalNames, containsAll(<String>['Color', 'MouseCursor', 'Untyped', 'VoidCallback', 'Widget']));
    });

    test('tells the faults of fiber_app', () {
      // Arrange
      final builder = SpecBuilder(fiberApp: root, curated: _empty);

      // Act
      builder.build();

      // Assert
      expect(builder.faults, <String>[
        'FacetKind.wrong names its parameter "other".',
        'FacetKind.wrong lists the fields [missing], but WrongFacet has [isOn].',
        'No mixin is marked @FacetMixin(FacetKind.lonely).',
        'The parameter untyped of RawSurface has no type.',
        'The widget RawBounceable is not found once.',
        'Twice is declared in src/values/twice_a.dart and src/values/twice_b.dart.',
      ]);
    });

    test('keeps what the description says on its own', () {
      // Arrange
      final curated = SpecBuilder(fiberApp: root, curated: _empty).build();
      final described = Spec(
        fiberApp: curated.fiberApp,
        states: curated.states,
        facets: curated.facets
            .map(
              (facet) => FacetSpec(
                name: facet.name,
                className: facet.className,
                mixin: facet.mixin,
                families: facet.families,
                fields: facet.fields
                    .map(
                      (field) => SpecBuilder.curatedField(
                        field: field,
                        known: FieldSpec(
                          name: field.name,
                          type: field.type,
                          min: 0,
                          max: 4,
                          unit: FieldUnit.logicalPixels,
                          families: const <PlatformFamily>[PlatformFamily.web],
                        ),
                      ),
                    )
                    .toList(),
              ),
            )
            .toList(),
        styles: const <StyleSpec>[
          StyleSpec(
            name: 'SurfaceStyle',
            facets: <String>[],
            parts: <PartSpec>[PartSpec(name: 'box', style: 'SurfaceStyle')],
          ),
        ],
        widgets: SpecBuilder.firstWidgets.take(1).toList(),
        themeParts: const <ThemePartSpec>[_colors],
        values: const <ValueSpec>[ExternalValueSpec(name: 'Color', doc: 'A color.')],
        enums: const <EnumSpec>[EnumSpec(name: 'MouseCursor', origin: EnumOrigin.external, values: <EnumValueSpec>[])],
      );

      // Act
      final spec = SpecBuilder(fiberApp: root, curated: described).build();

      // Assert
      final width = spec.facetNamed('border')!.fieldNamed('width')!;
      expect(
        <Object?>[width.min, width.max, width.unit, width.families],
        <Object?>[
          0,
          4,
          FieldUnit.logicalPixels,
          <PlatformFamily>[PlatformFamily.web],
        ],
      );
      expect(spec.styleNamed('SurfaceStyle')!.isComposed, isTrue);
      expect(spec.widgets.map((widget) => widget.name), <String>['RawSurface']);
      expect(spec.themeParts, const <ThemePartSpec>[_colors]);
      expect(spec.valueNamed('Color')!.doc, 'A color.');
      expect(spec.enumNamed('MouseCursor')!.origin, EnumOrigin.external);
    });

    test('checks what a generated widget takes against its raw widget', () {
      // Arrange
      const curated = Spec(
        fiberApp: '2.0.0',
        states: StatesSpec(inLayer: <String>[], layers: <String>[]),
        widgets: <WidgetSpec>[
          WidgetSpec(
            name: 'Pressable',
            rawWidget: 'RawPressable',
            kind: WidgetKind.themed,
            families: _all,
            slots: <SlotSpec>[SlotSpec(name: 'child', isRequired: true)],
            content: <FieldSpec>[
              FieldSpec(
                name: 'label',
                type: NamedTypeSpec(name: 'String'),
                isPositional: true,
              ),
            ],
            parameters: <FieldSpec>[
              FieldSpec(
                name: 'isEnabled',
                type: NamedTypeSpec(name: 'bool'),
                defaultValue: BoolDefault(true),
              ),
              FieldSpec(
                name: 'mode',
                type: NamedTypeSpec(name: 'StrokeStyle'),
              ),
            ],
            variants: CatalogueVariantsSpec(unnamed: 'pressable'),
          ),
        ],
      );
      final builder = SpecBuilder(fiberApp: root, curated: curated);

      // Act
      final spec = builder.build();

      // Assert
      final pressable = spec.widgetNamed('Pressable')!;
      expect(pressable.content.single.name, 'label');
      expect(pressable.parameters.map((field) => field.name), <String>['isEnabled', 'mode']);
      expect(
        pressable.content.single.rawParameter,
        RawParameterSpec(type: TypeSpec.parse(source: 'String'), isRequired: true),
      );
      expect(pressable.parameters.first.rawParameter, RawParameterSpec(type: TypeSpec.parse(source: 'bool')));
      expect(pressable.parameters.last.rawParameter, isNull);
      expect(builder.faults, contains('The generated widget Pressable takes mode, which RawPressable does not.'));
    });

    test('checks how a generated widget takes a field against its raw widget', () {
      // Arrange
      const curated = Spec(
        fiberApp: '2.0.0',
        states: StatesSpec(inLayer: <String>[], layers: <String>[]),
        widgets: <WidgetSpec>[
          WidgetSpec(
            name: 'Pressable',
            rawWidget: 'RawPressable',
            kind: WidgetKind.themed,
            families: _all,
            slots: <SlotSpec>[SlotSpec(name: 'child', isRequired: true)],
            content: <FieldSpec>[
              FieldSpec(
                name: 'label',
                type: NamedTypeSpec(name: 'String'),
              ),
            ],
            parameters: <FieldSpec>[
              FieldSpec(
                name: 'isEnabled',
                type: NamedTypeSpec(name: 'bool'),
                isPositional: true,
              ),
            ],
            variants: CatalogueVariantsSpec(unnamed: 'pressable'),
          ),
        ],
      );
      final builder = SpecBuilder(fiberApp: root, curated: curated);

      // Act
      builder.build();

      // Assert
      expect(
        builder.faults,
        containsAll(<String>[
          'The generated widget Pressable takes label by name, which RawPressable takes by position.',
          'The generated widget Pressable takes isEnabled by position, which RawPressable takes by name.',
        ]),
      );
    });

    test('reads the version of fiber_app or says it has none', () {
      // Arrange
      final empty = Directory.systemTemp.createTempSync('no_version');
      File('${empty.path}/pubspec.yaml').writeAsStringSync('name: fiber_app\n');
      addTearDown(() => empty.deleteSync(recursive: true));

      // Act
      String version() => SpecBuilder(fiberApp: empty.path, curated: _empty).version;

      // Assert
      expect(version, throwsStateError);
    });

    test('refuses a folder that holds no fiber_app', () {
      // Arrange
      final empty = Directory.systemTemp.createTempSync('no_lib');
      addTearDown(() => empty.deleteSync(recursive: true));

      // Act
      SourceIndex read() => SourceIndex.read(empty.path);

      // Assert
      expect(read, throwsArgumentError);
    });
  });

  group('FiberAppReader', () {
    test('tells the faults of a checkout without its enums', () {
      // Arrange
      final empty = Directory.systemTemp.createTempSync('bare');
      File('${empty.path}/lib/src/a.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync('class A {}\n');
      addTearDown(() => empty.deleteSync(recursive: true));
      final reader = FiberAppReader(index: SourceIndex.read(empty.path));

      // Act
      final facets = reader.readFacets();
      final states = reader.readStates();
      final widgets = reader.readWidgets(SpecBuilder.firstWidgets);

      // Assert
      expect(facets, isEmpty);
      expect(states.inLayer, isEmpty);
      expect(widgets, isEmpty);
      expect(reader.faults, <String>[
        'FacetKind is not found.',
        'StyleState is not found.',
        'The widget RawSurface is not found once.',
        'The widget RawPressable is not found once.',
        'The widget RawBounceable is not found once.',
      ]);
    });

    test('finds the getters a class requires and those it gives', () {
      // Arrange
      final reader = FiberAppReader(index: SourceIndex.read(root));

      // Act
      final required = reader.requiredGettersOf('BaseActionColors');
      final given = reader.givenGettersOf('BaseActionColors');

      // Assert
      expect(required, <String>['primary', 'tint']);
      expect(given, <String, String>{'shade': 'tint', 'secondary': 'primary'});
      expect(reader.requiredGettersOf('Unknown'), isNull);
      expect(reader.givenGettersOf('Unknown'), isNull);
      expect(reader.givenGettersOf('BaseSurfaces'), <String, String>{
        'pressable': 'const SurfaceStyle()',
        'bounceable': '',
      });
    });
  });

  group('specDifferences', () {
    test('finds nothing between a description and the fiber_app it was built from', () {
      // Arrange
      final exposed = SpecBuilder(fiberApp: root, curated: _empty).build();

      // Act
      final lines = specDifferences(described: exposed, exposed: exposed);

      // Assert
      expect(lines, isEmpty);
    });

    test('finds what differs, what is missing and what is out of order', () {
      // Arrange
      final exposed = SpecBuilder(fiberApp: root, curated: _empty).build();
      final border = exposed.facetNamed('border')!;
      final described = Spec(
        fiberApp: '1.9.0',
        states: exposed.states,
        facets: <FacetSpec>[
          FacetSpec(
            name: 'border',
            className: border.className,
            mixin: border.mixin,
            families: border.families,
            file: border.file,
            fields: <FieldSpec>[
              border.fields[1],
              FieldSpec(
                name: 'width',
                type: TypeSpec.parse(source: 'int?'),
                defaultValue: const NumberDefault(1),
              ),
              border.fields[2],
              const FieldSpec(
                name: 'gone',
                type: NamedTypeSpec(name: 'bool'),
              ),
            ],
          ),
          const FacetSpec(
            name: 'extra',
            className: 'ExtraFacet',
            mixin: 'HasExtra',
            families: _all,
            fields: <FieldSpec>[],
          ),
          ...exposed.facets.skip(1),
        ],
        styles: exposed.styles,
        widgets: exposed.widgets,
        values: exposed.values,
        enums: exposed.enums,
      );

      // Act
      final lines = specDifferences(described: described, exposed: exposed);

      // Assert
      expect(lines, <String>[
        'fiberApp: "1.9.0" in the description, "2.0.0" in fiber_app',
        'facets[extra]: in the description, not in fiber_app',
        'facets[border].fields[gone]: in the description, not in fiber_app',
        'facets[border].fields: in the order style, width, fill in the description, width, style, fill in fiber_app',
        'facets[border].fields[width].type: "int?" in the description, "double?" in fiber_app',
      ]);
    });

    test('finds a raw parameter missing or wrong in a generated widget', () {
      // Arrange
      const curated = Spec(
        fiberApp: '2.0.0',
        states: StatesSpec(inLayer: <String>[], layers: <String>[]),
        widgets: <WidgetSpec>[
          WidgetSpec(
            name: 'Pressable',
            rawWidget: 'RawPressable',
            kind: WidgetKind.themed,
            families: _all,
            slots: <SlotSpec>[SlotSpec(name: 'child', isRequired: true)],
            content: <FieldSpec>[
              FieldSpec(
                name: 'label',
                type: NamedTypeSpec(name: 'String'),
                isPositional: true,
              ),
            ],
            parameters: <FieldSpec>[
              FieldSpec(
                name: 'isEnabled',
                type: NamedTypeSpec(name: 'bool?'),
              ),
            ],
            variants: CatalogueVariantsSpec(unnamed: 'pressable'),
          ),
        ],
      );
      final exposed = SpecBuilder(fiberApp: root, curated: curated).build();
      final pressable = exposed.widgetNamed('Pressable')!;
      final described = Spec(
        fiberApp: exposed.fiberApp,
        states: exposed.states,
        facets: exposed.facets,
        styles: exposed.styles,
        widgets: <WidgetSpec>[
          ...exposed.widgets.where((widget) => widget.name != 'Pressable'),
          WidgetSpec(
            name: 'Pressable',
            rawWidget: 'RawPressable',
            kind: WidgetKind.themed,
            families: _all,
            doc: pressable.doc,
            file: pressable.file,
            slots: pressable.slots,
            content: curated.widgets.single.content,
            parameters: const <FieldSpec>[
              FieldSpec(
                name: 'isEnabled',
                type: NamedTypeSpec(name: 'bool?'),
                rawParameter: RawParameterSpec(type: NamedTypeSpec(name: 'bool', isNullable: true), isRequired: true),
              ),
            ],
            variants: pressable.variants,
          ),
        ],
        values: exposed.values,
        enums: exposed.enums,
      );

      // Act
      final lines = specDifferences(described: described, exposed: exposed);

      // Assert
      const label = 'widgets[Pressable].content[label]';
      const isEnabled = 'widgets[Pressable].parameters[isEnabled]';
      expect(lines, <String>[
        '$label.rawParameter: nothing in the description, {type: String, isRequired: true} in fiber_app',
        '$isEnabled.rawParameter.type: "bool?" in the description, "bool" in fiber_app',
        '$isEnabled.rawParameter.isRequired: true in the description, nothing in fiber_app',
      ]);
    });
  });

  group('themeProblems', () {
    test('finds the parts and groups that do not match their classes', () {
      // Arrange
      const spec = Spec(
        fiberApp: '2.0.0',
        states: StatesSpec(inLayer: <String>[], layers: <String>[]),
        themeParts: <ThemePartSpec>[
          ThemePartSpec(
            name: 'colors',
            className: 'Colors',
            baseClass: 'BaseColors',
            file: 'lib/src/common/theme/colors.dart',
            families: _all,
            fields: <FieldSpec>[
              FieldSpec(
                name: 'brand',
                type: NamedTypeSpec(name: 'Color'),
                isRequired: true,
              ),
            ],
            groups: <ThemeGroupSpec>[
              ThemeGroupSpec(
                name: 'action',
                className: 'ActionColors',
                baseClass: 'BaseActionColors',
                fields: <FieldSpec>[
                  FieldSpec(
                    name: 'primary',
                    type: NamedTypeSpec(name: 'Color'),
                  ),
                ],
              ),
              ThemeGroupSpec(
                name: 'text',
                className: 'TextColors',
                baseClass: 'BaseTextColors',
                isRequired: true,
                fields: <FieldSpec>[],
              ),
            ],
          ),
          _colors,
        ],
      );

      // Act
      final lines = themeProblems(
        spec: spec,
        reader: FiberAppReader(index: SourceIndex.read(root)),
      );

      // Assert
      expect(lines, <String>[
        'themeParts[colors].fields[brand]: required in the description, not by BaseColors',
        'themeParts[colors].groups[action].fields[primary]: required by BaseActionColors, not marked required in the description',
        'themeParts[colors].groups[action].fields[tint]: required by BaseActionColors, not marked required in the description',
        'themeParts[colors].groups[action]: not required in the description, required by BaseColors',
        'themeParts[colors].groups[text]: fiber_app has no BaseTextColors',
        'themeParts[colors].groups[text]: required in the description, not required by BaseColors',
      ]);
    });
  });

  group('FlutterEnums', () {
    test('reads the enums of Flutter and of dart:ui', () {
      // Arrange
      final sdk = Directory.systemTemp.createTempSync('flutter');
      addTearDown(() => sdk.deleteSync(recursive: true));
      File('${sdk.path}/packages/flutter/lib/src/painting/basic_types.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync(
          '/// The two axes.\nenum Axis {\n  /// Left and right.\n  horizontal,\n  vertical }\n'
          'enum _Private { a }\nclass NotAnEnum {}\n',
        );
      File('${sdk.path}/bin/cache/pkg/sky_engine/lib/ui/painting.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync('enum BlendMode { clear, srcOver }\nenum Axis { duplicate }\n');

      // Act
      final enums = FlutterEnums.read(sdk.path).enums;

      // Assert
      expect(enums.keys, unorderedEquals(<String>['Axis', 'BlendMode']));
      expect(enums['Axis']!.doc, 'The two axes.');
      expect(enums['Axis']!.values.map((value) => value.name), <String>['horizontal', 'vertical']);
      expect(enums['Axis']!.origin, EnumOrigin.external);
    });

    test('refuses a folder that holds no Flutter', () {
      // Arrange
      final empty = Directory.systemTemp.createTempSync('no_flutter');
      addTearDown(() => empty.deleteSync(recursive: true));

      // Act
      FlutterEnums read() => FlutterEnums.read(empty.path);

      // Assert
      expect(read, throwsArgumentError);
    });
  });
}
