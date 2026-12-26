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

const StatesSpec _states = StatesSpec(inLayer: <String>['pressed'], layers: <String>['error']);

const List<PlatformFamily> _all = PlatformFamily.values;

const ValueSpec _color = ExternalValueSpec(name: 'Color');

const EnumSpec _strokeStyle = EnumSpec(
  name: 'StrokeStyle',
  origin: EnumOrigin.fiber,
  values: <EnumValueSpec>[EnumValueSpec(name: 'solid')],
);

FacetSpec _facet({required List<FieldSpec> fields, String name = 'border', List<PlatformFamily> families = _all}) =>
    FacetSpec(name: name, className: 'BorderFacet', mixin: 'HasBorder', families: families, fields: fields);

FieldSpec _field({
  required String type,
  String name = 'value',
  SpecDefault? defaultValue,
  num? min,
  num? max,
  FieldUnit? unit,
}) => FieldSpec(
  name: name,
  type: TypeSpec.parse(source: type),
  defaultValue: defaultValue,
  min: min,
  max: max,
  unit: unit,
);

List<SpecProblemCode> _codesOf(Spec spec) => spec.problems.map((problem) => problem.code).toList();

void main() {
  group('Spec.problems', () {
    test('finds names written twice', () {
      // Arrange
      final spec = Spec(
        fiberApp: '2.0.0',
        states: _states,
        facets: <FacetSpec>[
          _facet(
            fields: <FieldSpec>[
              _field(type: 'bool?'),
              _field(type: 'bool?'),
            ],
          ),
          _facet(fields: const <FieldSpec>[]),
        ],
        values: const <ValueSpec>[
          _color,
          SealedValueSpec(
            name: 'Fill',
            variants: <VariantSpec>[
              VariantSpec(name: 'NoFill', fields: <FieldSpec>[]),
              VariantSpec(name: 'NoFill', fields: <FieldSpec>[]),
            ],
          ),
        ],
        enums: const <EnumSpec>[
          EnumSpec(
            name: 'Color',
            origin: EnumOrigin.fiber,
            values: <EnumValueSpec>[
              EnumValueSpec(name: 'a'),
              EnumValueSpec(name: 'a'),
            ],
          ),
        ],
        styles: const <StyleSpec>[
          StyleSpec(name: 'S', facets: <String>['border', 'border']),
          StyleSpec(name: 'S', facets: <String>[]),
        ],
      );

      // Act
      final problems = spec.problems;

      // Assert
      expect(problems.map((problem) => problem.code), everyElement(SpecProblemCode.duplicateName));
      expect(problems.map((problem) => problem.path), <String>[
        'facets',
        'types',
        'styles',
        'facets[border].fields',
        'values[Fill].variants',
        'enums[Color].values',
        'styles[S].facets',
      ]);
      expect(problems.first.toString(), 'facets: "border" is written twice.');
      expect(
        problems.first,
        const SpecProblem(code: SpecProblemCode.duplicateName, path: 'facets', message: '"border" is written twice.'),
      );
    });

    test('finds unknown types, facets, styles and parts of the theme', () {
      // Arrange
      final spec = Spec(
        fiberApp: '2.0.0',
        states: _states,
        facets: <FacetSpec>[
          _facet(fields: <FieldSpec>[_field(type: 'States<Side>?')]),
        ],
        values: <ValueSpec>[
          DataValueSpec(
            name: 'Box',
            typeParameters: const <String>['T'],
            fields: <FieldSpec>[
              _field(type: 'T'),
              _field(type: 'U', name: 'other'),
            ],
          ),
          SealedValueSpec(
            name: 'Wrap',
            typeParameters: const <String>['T'],
            variants: <VariantSpec>[
              VariantSpec(
                name: 'Inner',
                fields: <FieldSpec>[_field(type: 'Paint')],
              ),
            ],
          ),
        ],
        styles: const <StyleSpec>[
          StyleSpec(
            name: 'S',
            facets: <String>['halo'],
            parts: <PartSpec>[PartSpec(name: 'label', style: 'LabelStyle')],
          ),
        ],
        widgets: const <WidgetSpec>[WidgetSpec(name: 'W', rawWidget: 'W', style: 'Missing', families: _all)],
        themeParts: <ThemePartSpec>[
          ThemePartSpec(
            name: 'sizes',
            className: 'Sizes',
            baseClass: 'BaseSizes',
            file: 'lib/src/common/theme/sizes.dart',
            families: _all,
            entryType: TypeSpec.parse(source: 'Length'),
            groups: <ThemeGroupSpec>[
              ThemeGroupSpec(
                name: 'icon',
                className: 'IconSizes',
                entryType: TypeSpec.parse(source: 'Size'),
                fields: const <FieldSpec>[],
              ),
            ],
          ),
        ],
      );

      // Act
      final codes = _codesOf(spec);

      // Assert
      expect(codes, <SpecProblemCode>[
        SpecProblemCode.unknownType,
        SpecProblemCode.unknownType,
        SpecProblemCode.unknownType,
        SpecProblemCode.unknownType,
        SpecProblemCode.unknownFacet,
        SpecProblemCode.unknownStyle,
        SpecProblemCode.unknownStyle,
        SpecProblemCode.unknownType,
        SpecProblemCode.unknownType,
      ]);
    });

    test('finds defaults that do not fit their type', () {
      // Arrange
      final spec = Spec(
        fiberApp: '2.0.0',
        states: _states,
        enums: const <EnumSpec>[_strokeStyle],
        values: const <ValueSpec>[_color],
        facets: <FacetSpec>[
          _facet(
            fields: <FieldSpec>[
              _field(type: 'int', name: 'a', defaultValue: const BoolDefault(true)),
              _field(type: 'bool', name: 'b', defaultValue: const NumberDefault(1)),
              _field(type: 'StrokeStyle', name: 'c', defaultValue: const EnumDefault('wavy')),
              _field(type: 'Color', name: 'd', defaultValue: const EnumDefault('red')),
              _field(type: 'bool', name: 'e', defaultValue: const BoolDefault(true)),
              _field(type: 'double', name: 'f', defaultValue: const NumberDefault(1)),
              _field(type: 'StrokeStyle', name: 'g', defaultValue: const EnumDefault('solid')),
              _field(type: 'Color', name: 'h', defaultValue: const CodeDefault('Color(0xFF000000)')),
            ],
          ),
        ],
      );

      // Act
      final problems = spec.problems;

      // Assert
      expect(problems.map((problem) => problem.code), everyElement(SpecProblemCode.defaultMismatch));
      expect(problems.map((problem) => problem.path), <String>[
        'facets[border].fields[a].default',
        'facets[border].fields[b].default',
        'facets[border].fields[c].default',
        'facets[border].fields[d].default',
      ]);
    });

    test('finds bounds that do not fit', () {
      // Arrange
      final spec = Spec(
        fiberApp: '2.0.0',
        states: _states,
        enums: const <EnumSpec>[_strokeStyle],
        values: const <ValueSpec>[
          DataValueSpec(name: 'States', typeParameters: <String>['T']),
        ],
        facets: <FacetSpec>[
          _facet(
            fields: <FieldSpec>[
              _field(type: 'double?', name: 'a', min: 2, max: 1),
              _field(type: 'StrokeStyle?', name: 'b', unit: FieldUnit.count),
              _field(type: 'void Function()?', name: 'c', min: 0),
              _field(type: 'States<double>?', name: 'd', min: 0, max: 1),
              _field(type: 'List<int>?', name: 'e', unit: FieldUnit.count),
            ],
          ),
        ],
      );

      // Act
      final problems = spec.problems;

      // Assert
      expect(problems.map((problem) => problem.code), everyElement(SpecProblemCode.invalidBounds));
      expect(problems.map((problem) => problem.path), <String>[
        'facets[border].fields[a]',
        'facets[border].fields[b]',
        'facets[border].fields[c]',
      ]);
    });

    test('finds a field written for a family its owner is not', () {
      // Arrange
      final spec = Spec(
        fiberApp: '2.0.0',
        states: _states,
        facets: <FacetSpec>[
          _facet(
            fields: const <FieldSpec>[
              FieldSpec(
                name: 'shortcut',
                type: NamedTypeSpec(name: 'bool', isNullable: true),
                families: <PlatformFamily>[PlatformFamily.mobile],
              ),
            ],
            families: const <PlatformFamily>[PlatformFamily.desktop],
          ),
        ],
      );

      // Act
      final codes = _codesOf(spec);

      // Assert
      expect(codes, <SpecProblemCode>[SpecProblemCode.familyOutsideOwner]);
    });

    test('finds a parameter of a widget written twice', () {
      // Arrange
      final spec = Spec(
        fiberApp: '2.0.0',
        states: _states,
        styles: const <StyleSpec>[StyleSpec(name: 'S', facets: <String>[])],
        values: const <ValueSpec>[ExternalValueSpec(name: 'Widget')],
        widgets: <WidgetSpec>[
          WidgetSpec(
            name: 'W',
            rawWidget: 'W',
            style: 'S',
            families: _all,
            slots: const <SlotSpec>[SlotSpec(name: 'child')],
            parameters: <FieldSpec>[_field(type: 'bool', name: 'child')],
          ),
        ],
      );

      // Act
      final codes = _codesOf(spec);

      // Assert
      expect(codes, <SpecProblemCode>[SpecProblemCode.duplicateName]);
    });

    test('finds what a widget, a component and its tree name but nobody declares', () {
      // Arrange
      final spec = Spec(
        fiberApp: '2.0.0',
        states: _states,
        facets: <FacetSpec>[
          _facet(
            fields: <FieldSpec>[_field(type: 'bool?', name: 'isShown')],
          ),
        ],
        styles: const <StyleSpec>[
          StyleSpec(name: 'S', facets: <String>['border']),
        ],
        themeParts: const <ThemePartSpec>[
          ThemePartSpec(
            name: 'spacing',
            className: 'Spacing',
            baseClass: 'BaseSpacing',
            file: 'lib/src/common/theme/spacing.dart',
            families: _all,
            groups: <ThemeGroupSpec>[ThemeGroupSpec(name: 'gaps', className: 'Gaps', fields: <FieldSpec>[])],
          ),
        ],
        values: const <ValueSpec>[ExternalValueSpec(name: 'double')],
        widgets: <WidgetSpec>[
          WidgetSpec(
            name: 'W',
            rawWidget: 'W',
            style: 'S',
            families: _all,
            slots: const <SlotSpec>[
              SlotSpec(name: 'child', accepts: <String>['C', 'Missing']),
            ],
            content: <FieldSpec>[
              FieldSpec(
                name: 'gap',
                type: TypeSpec.parse(source: 'double'),
                tokens: const <String>['spacing.gaps', 'sizes'],
              ),
            ],
            states: const <String>['pressed', 'error', 'hovered'],
            variants: const CatalogueVariantsSpec(
              axes: <VariantAxisSpec>[
                VariantAxisSpec(name: 'size', values: <String>['small'], defaultValue: 'large'),
              ],
            ),
          ),
        ],
        components: const <ComponentSpec>[
          ComponentSpec(
            name: 'C',
            families: _all,
            variants: IconVariantsSpec(parameter: 'icon'),
            tree: WidgetNodeSpec(
              id: 'root',
              widget: 'W',
              facets: <String, StandardValue>{'border': BoolStandard(true), 'shadow': BoolStandard(true)},
              content: <String, StandardValue>{'gap': TokenStandard(path: 'spacing.gaps.none')},
              parameters: <String, StandardValue>{'onTap': ActionStandard(method: 'tap')},
              slots: <String, List<NodeSpec>>{
                'child': <NodeSpec>[
                  ComponentNodeSpec(
                    component: 'C',
                    parameters: <String, StandardValue>{'x': InstanceStandard(component: 'Other')},
                  ),
                  WidgetNodeSpec(widget: 'Nothing'),
                ],
                'footer': <NodeSpec>[],
              },
            ),
          ),
        ],
      );

      // Act
      final problems = spec.problems.map((problem) => '${problem.code.name} ${problem.path}').toList();

      // Assert
      expect(problems, <String>[
        'unknownMember widgets[W].variants.axes[size]',
        'unknownWidget widgets[W].slots[child]',
        'unknownToken widgets[W].content.fields[gap].tokens',
        'unknownState widgets[W].states',
        'unknownMember components[C].variants',
        'unknownMember components[C].tree[root]',
        'unknownMember components[C].tree[root]',
        'unknownFacet components[C].tree[root]',
        'unknownToken components[C].tree[root]',
        'unknownMember components[C].tree[root].slots[child][0]',
        'unknownWidget components[C].tree[root].slots[child][0]',
        'unknownWidget components[C].tree[root].slots[child][1]',
      ]);
    });

    test('finds variants taken from a part or a group the theme does not have', () {
      // Arrange
      const spec = Spec(
        fiberApp: '2.0.0',
        states: _states,
        widgets: <WidgetSpec>[
          WidgetSpec(
            name: 'Tokens',
            rawWidget: 'Tokens',
            families: _all,
            variants: TokenVariantsSpec(tokens: 'missing', parameter: 'style'),
          ),
          WidgetSpec(
            name: 'Icons',
            rawWidget: 'Icons',
            families: _all,
            variants: IconVariantsSpec(parameter: 'icon'),
          ),
        ],
      );

      // Act
      final problems = spec.problems.map((problem) => '${problem.code.name} ${problem.path}').toList();

      // Assert
      expect(problems, <String>['unknownToken widgets[Tokens].variants']);
    });

    test('finds a fallback left unsaid, an unknown target and an unknown value of an enum set', () {
      // Arrange
      final spec = Spec(
        fiberApp: '2.0.0',
        states: _states,
        enums: const <EnumSpec>[
          EnumSpec(
            name: 'Orientation',
            origin: EnumOrigin.fiber,
            values: <EnumValueSpec>[
              EnumValueSpec(name: 'portrait'),
              EnumValueSpec(
                name: 'landscape',
                availability: <HostPlatform, Availability>{HostPlatform.ios: Availability.none},
              ),
            ],
          ),
        ],
        app: AppSpec(
          sections: <AppSectionSpec>[
            AppSectionSpec(
              name: 'orientation',
              families: const <PlatformFamily>[PlatformFamily.mobile],
              settings: <SettingSpec>[
                SettingSpec(
                  field: FieldSpec(
                    name: 'phone',
                    type: TypeSpec.parse(source: 'List<Orientation>'),
                  ),
                  availability: const <HostPlatform, Availability>{
                    HostPlatform.android: Availability.fallback,
                    HostPlatform.ios: Availability.full,
                  },
                  targets: const <String>['ios.infoPlist.orientations', 'android.manifest.orientation'],
                ),
              ],
            ),
            const AppSectionSpec(name: 'orientation', families: <PlatformFamily>[PlatformFamily.mobile]),
          ],
          targets: const <NativeTargetSpec>[
            NativeTargetSpec(
              id: 'ios.infoPlist.orientations',
              platform: HostPlatform.ios,
              file: 'ios/Runner/Info.plist',
              path: 'UISupportedInterfaceOrientations',
              kind: NativeTargetKind.plistKey,
            ),
          ],
        ),
      );

      // Act
      final problems = spec.problems.map((problem) => '${problem.code.name} ${problem.path}').toList();

      // Assert
      expect(problems, <String>[
        'missingFallback enums[Orientation].values[landscape].fallback',
        'duplicateName app.sections',
        'missingFallback app.sections[orientation].fields[phone].fallback',
        'unknownTarget app.sections[orientation].fields[phone].targets',
      ]);
    });
  });
}
