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

import '../../support/spec_fixture.dart';

void main() {
  late Spec spec;

  setUp(() => spec = Spec.fromJson(specFixture()));

  group('Spec reading and writing', () {
    test('writes back the JSON it read', () {
      // Arrange
      final json = jsonDecode(jsonEncode(specFixture()));

      // Act
      final written = jsonDecode(jsonEncode(Spec.fromJson(json).toJson()));

      // Assert
      expect(written, json);
    });

    test('writes back each kind of value, each source of variants and each kind of node', () {
      // Arrange
      final json = jsonDecode(jsonEncode(specFixture())) as Map<String, Object?>;
      final widgets = json['widgets']! as List<Object?>;
      (widgets[widgets.length - 2]! as Map<String, Object?>)['variants'] = <String, Object?>{
        'source': 'tokens',
        'tokens': 'colors',
        'parameter': 'color',
      };
      (widgets.last! as Map<String, Object?>)['variants'] = <String, Object?>{'source': 'icons', 'parameter': 'icon'};
      final component = (json['components']! as List<Object?>).single! as Map<String, Object?>;
      final slots = (component['tree']! as Map<String, Object?>)['slots']! as Map<String, Object?>;
      (slots['child']! as List<Object?>).add(<String, Object?>{'component': 'SaveButton'});

      // Act
      final read = Spec.fromJson(json);
      final written = jsonDecode(jsonEncode(read.toJson()));

      // Assert
      expect(written, json);
      expect(
        read.values.map((value) => value.runtimeType),
        containsAll(<Type>[DataValueSpec, SealedValueSpec, ExtendedValueSpec, ExternalValueSpec]),
      );
      expect(
        read.widgets[read.widgets.length - 2].variants,
        const TokenVariantsSpec(tokens: 'colors', parameter: 'color'),
      );
      expect(read.widgets.last.variants, const IconVariantsSpec(parameter: 'icon'));
      expect(read.componentNamed('SaveButton')!.tree.nodes.last, const ComponentNodeSpec(component: 'SaveButton'));
    });

    test('reads again what it wrote as text', () {
      // Arrange
      final text = spec.toJsonText();

      // Act
      final read = Spec.parse(text);

      // Assert
      expect(read, spec);
      expect(text, endsWith('}\n'));
    });

    test('holds together', () {
      // Arrange
      final checked = spec;

      // Act
      final problems = checked.problems;

      // Assert
      expect(problems, isEmpty);
    });

    test('ships a description that holds together', () {
      // Arrange
      final current = Spec.current;

      // Act
      final problems = current.problems;

      // Assert
      expect(problems, isEmpty);
      expect(current.states.inLayer, contains('pressed'));
    });
  });

  group('Spec lookups', () {
    test('find each part by its name', () {
      // Arrange
      const unknown = 'unknown';

      // Act
      final found = <Object?>[
        spec.facetNamed('border')?.className,
        spec.styleNamed('SurfaceStyle')?.facets,
        spec.widgetNamed('Pressable')?.rawWidget,
        spec.themePartNamed('spacing')?.className,
        spec.valueNamed('Fill')?.runtimeType,
        spec.enumNamed('StrokeStyle')?.valueNames,
      ];
      final missing = <Object?>[
        spec.facetNamed(unknown),
        spec.styleNamed(unknown),
        spec.widgetNamed(unknown),
        spec.themePartNamed(unknown),
        spec.valueNamed(unknown),
        spec.enumNamed(unknown),
      ];

      // Assert
      expect(found, <Object?>[
        'BorderFacet',
        <String>['border', 'pointer'],
        'RawPressable',
        'Spacing',
        SealedValueSpec,
        <String>['solid', 'dashed'],
      ]);
      expect(missing, everyElement(isNull));
    });

    test('find fields, variants and groups by their name', () {
      // Arrange
      final fill = spec.valueNamed('Fill')! as SealedValueSpec;
      final colors = spec.themePartNamed('colors')!;

      // Act
      final color = fill.variantNamed('ColorFill');
      final action = colors.groupNamed('action');

      // Assert
      expect(color?.constructor, 'color');
      expect(color?.fieldNamed('color')?.isPositional, isTrue);
      expect(color?.fieldNamed('alpha'), isNull);
      expect(fill.variantNamed('GradientFill'), isNull);
      final side = spec.valueNamed('StrokeSide')! as DataValueSpec;
      expect(side.fieldNamed('width')?.unit, FieldUnit.logicalPixels);
      expect(side.fieldNamed('alpha'), isNull);
      expect(action?.baseClass, 'BaseActionColors');
      expect(action?.fieldNamed('primary')?.isRequired, isTrue);
      expect(action?.fieldNamed('link'), isNull);
      expect(colors.groupNamed('text'), isNull);
      expect(colors.fieldNamed('primary'), isNull);
      expect(spec.themePartNamed('spacing')?.fieldNamed('small')?.min, 0);
    });

    test('give the facets of a widget through its style', () {
      // Arrange
      final pressable = spec.widgetNamed('Pressable')!;

      // Act
      final all = spec.facetsOf(pressable).map((facet) => facet.name);
      final onMobile = spec.facetsFor(widget: pressable, family: PlatformFamily.mobile).map((facet) => facet.name);
      final onWeb = spec.facetsFor(widget: pressable, family: PlatformFamily.web).map((facet) => facet.name);

      // Assert
      expect(all, <String>['border', 'pointer']);
      expect(onMobile, <String>['border']);
      expect(onWeb, <String>['border', 'pointer']);
    });

    test('give no facet to a widget whose style is unknown', () {
      // Arrange
      const widget = WidgetSpec(
        name: 'Ghost',
        rawWidget: 'Ghost',
        style: 'GhostStyle',
        families: PlatformFamily.values,
      );

      // Act
      final facets = spec.facetsOf(widget);

      // Assert
      expect(facets, isEmpty);
    });
  });

  group('Spec parts', () {
    test('read the parameters of a widget', () {
      // Arrange
      final pressable = spec.widgetNamed('Pressable')!;

      // Act
      final defaults = <String, SpecDefault?>{
        for (final parameter in pressable.parameters) parameter.name: parameter.defaultValue,
      };

      // Assert
      expect(pressable.isGenerated, isTrue);
      expect(spec.widgetNamed('Surface')?.isGenerated, isFalse);
      expect(pressable.slotNamed('child')?.isRequired, isTrue);
      expect(pressable.slotNamed('label'), isNull);
      expect(pressable.parameterNamed('label')?.isPositional, isTrue);
      expect(pressable.parameterNamed('onTap')?.type.isNullable, isTrue);
      expect(pressable.parameterNamed('onLongPress'), isNull);
      expect(defaults, <String, SpecDefault?>{
        'onTap': null,
        'isEnabled': const BoolDefault(true),
        'scale': const NumberDefault(0.96),
        'style': const EnumDefault('solid'),
        'duration': const CodeDefault('Duration(milliseconds: 120)'),
      });
    });

    test('read how the raw widget takes a parameter, when the description says it', () {
      // Arrange
      final pressable = spec.widgetNamed('Pressable')!;

      // Act
      final label = pressable.parameterNamed('label')!.rawParameter;
      final onTap = pressable.parameterNamed('onTap')!.rawParameter;

      // Assert
      expect(label, RawParameterSpec(type: TypeSpec.parse(source: 'String'), isRequired: true));
      expect(label?.toJson(), <String, Object?>{'type': 'String', 'isRequired': true});
      expect(onTap, isNull);
    });

    test('read a raw parameter that is not required', () {
      // Arrange
      final json = jsonDecode(jsonEncode(specFixture())) as Map<String, Object?>;
      final widget = (json['widgets']! as List<Object?>).cast<Map<String, Object?>>().firstWhere(
        (widget) => widget['name'] == 'Pressable',
      );
      (widget['parameters']! as List<Object?>).cast<Map<String, Object?>>().first['rawParameter'] = <String, Object?>{
        'type': 'VoidCallback?',
      };

      // Act
      final onTap = Spec.fromJson(json).widgetNamed('Pressable')!.parameterNamed('onTap')!.rawParameter!;

      // Assert
      expect(onTap.type.isNullable, isTrue);
      expect(onTap.isRequired, isFalse);
      expect(onTap.toJson(), <String, Object?>{'type': 'VoidCallback?'});
    });

    test('write each default as Dart writes it', () {
      // Arrange
      const defaults = <SpecDefault>[
        BoolDefault(false),
        NumberDefault(1.5),
        StringDefault(r"it's a \ path"),
        EnumDefault('dashed'),
        CodeDefault('Duration.zero'),
      ];

      // Act
      final sources = defaults.map((value) => value.dartSource('StrokeStyle')).toList();

      // Assert
      expect(sources, <String>['false', '1.5', r"'it\'s a \\ path'", 'StrokeStyle.dashed', 'Duration.zero']);
    });

    test('give the constructor of each variant of a widget', () {
      // Arrange
      final variants = spec.widgetNamed('Pressable')!.variants!;

      // Act
      final constructors = <String>[variants.constructorOf('pressable'), variants.constructorOf('card')];

      // Assert
      expect(constructors, <String>['', 'card']);
    });

    test('read the model of a widget', () {
      // Arrange
      final pressable = spec.widgetNamed('Pressable')!;

      // Act
      final slots = <String, List<String>>{for (final slot in pressable.slots) slot.name: slot.accepts};

      // Assert
      expect(pressable.kind, WidgetKind.themed);
      expect(slots, <String, List<String>>{
        'child': <String>['Surface', 'SaveButton'],
        'children': <String>[],
      });
      expect(pressable.slotNamed('children')?.isMultiple, isTrue);
      expect(pressable.content.map((field) => field.name), <String>['label']);
      expect(pressable.states, <String>['pressed', 'disabled']);
      expect(pressable.variants?.axes.single.defaultValue, 'medium');
      expect(spec.widgetNamed('Gap')?.style, isNull);
      expect(spec.facetsOf(spec.widgetNamed('Gap')!), isEmpty);
    });

    test('read a component and the tree it draws', () {
      // Arrange
      final button = spec.componentNamed('SaveButton')!;

      // Act
      final built = button.tree.nodes.map((node) => node.buildable).toList();
      final tree = button.tree as WidgetNodeSpec;

      // Assert
      expect(built, <String>['Pressable', 'Surface']);
      expect(tree.axes, <String, String>{'size': 'small'});
      expect(button.tree.content['label'], const StringStandard(key: 'task.save'));
      expect(button.tree.parameters['onTap'], const ActionStandard(method: 'save', isContextPassed: true));
      expect(button.tree.values, hasLength(4));
      expect(spec.componentNamed('Missing'), isNull);
    });

    test('read how fiber_app draws, the editors and the tokens', () {
      // Arrange
      final opacity = spec.facetNamed('pointer')!.fieldNamed('opacity')!;
      final noFill = (spec.valueNamed('Fill')! as SealedValueSpec).variantNamed('NoFill')!;

      // Act
      final rendering = opacity.rendering!;

      // Assert
      expect(rendering.status, RenderStatus.fallback);
      expect(rendering.isDrawn, isFalse);
      expect(rendering.issue, 'https://github.com/d-fiber/fiber_app/issues/50');
      expect(noFill.rendering, const RenderingSpec(status: RenderStatus.planned));
      expect((spec.valueNamed('Color')! as ExternalValueSpec).editor, ValueEditor.color);
      expect(spec.widgetNamed('Pressable')?.parameterNamed('duration')?.tokens, <String>['spacing', 'colors.action']);
    });

    test('read the platforms and the settings of the app', () {
      // Arrange
      final launch = spec.app.sectionNamed('launch')!;

      // Act
      final icon = launch.settingNamed('icon')!;
      final background = launch.settingNamed('background')!;

      // Assert
      expect(spec.platformNamed(HostPlatform.android)?.minVersion, '24');
      expect(spec.platformNamed(HostPlatform.macos), isNull);
      expect(HostPlatform.of(PlatformFamily.desktop), <HostPlatform>[
        HostPlatform.macos,
        HostPlatform.windows,
        HostPlatform.linux,
      ]);
      expect(icon.availability, <HostPlatform, Availability>{HostPlatform.ios: Availability.fallback});
      expect(icon.fallback[HostPlatform.ios], isNotEmpty);
      expect(icon.minOs, <HostPlatform, String>{HostPlatform.android: '31'});
      expect(icon.image?.safeAreaShape, SafeAreaShape.circle);
      expect(icon.image?.sizes, <int>[288]);
      expect(background.appliedBy, <Applier>[Applier.cli]);
      expect(background.scope, FieldScope.app);
      expect(spec.app.targetNamed(background.targets.first)?.kind, NativeTargetKind.assetSet);
      expect(spec.app.targetNamed('missing'), isNull);
      expect(spec.app.sectionNamed('window')?.isReserved, isTrue);
      expect(spec.app.sectionNamed('menus'), isNull);
      expect(spec.enumNamed('StrokeStyle')?.values.last.availability[HostPlatform.safari], Availability.fallback);
    });

    test('skip a platform, a target kind and a status a newer description may add', () {
      // Arrange
      final json = specFixture();
      (json['platforms']! as List<Object?>).add(<String, Object?>{'name': 'visionos', 'minVersion': '2'});
      final targets = (json['app']! as Map<String, Object?>)['targets']! as List<Object?>;
      targets
        ..add(<String, Object?>{'id': 'visionos.x', 'platform': 'visionos', 'file': 'f', 'kind': 'file'})
        ..add(<String, Object?>{'id': 'ios.y', 'platform': 'ios', 'file': 'f', 'kind': 'storyboard'});

      // Act
      final read = Spec.fromJson(json);

      // Assert
      expect(read.platforms, hasLength(2));
      expect(read.app.targets.map((target) => target.id), isNot(contains('visionos.x')));
      expect(read.app.targetNamed('ios.y')?.kind, NativeTargetKind.other);
    });

    test('give the families of a field within its owner', () {
      // Arrange
      final pointer = spec.facetNamed('pointer')!;

      // Act
      final cursor = pointer.fieldNamed('cursor')!.familiesWithin(pointer.families);
      final opacity = pointer.fieldNamed('opacity')!.familiesWithin(pointer.families);

      // Assert
      expect(cursor, <PlatformFamily>[PlatformFamily.desktop, PlatformFamily.web]);
      expect(opacity, <PlatformFamily>[PlatformFamily.web]);
      expect(pointer.isWrittenFor(PlatformFamily.mobile), isFalse);
      expect(pointer.fieldNamed('cursor')!.isPerState, isTrue);
      expect(pointer.fieldNamed('missing'), isNull);
    });

    test('tell a composed style', () {
      // Arrange
      final field = spec.styleNamed('FieldStyle')!;

      // Act
      final isComposed = field.isComposed;

      // Assert
      expect(isComposed, isTrue);
      expect(spec.styleNamed('SurfaceStyle')!.isComposed, isFalse);
      expect(field.parts.single.style, 'SurfaceStyle');
    });
  });

  group('Spec.isCompatibleWith', () {
    final cases = <String, bool>{'2.0.0': true, '2.3.1': true, '1.9.0': false, '3.0.0': false, '2.0.0-dev.1': false};
    for (final MapEntry(key: version, value: isCompatible) in cases.entries) {
      test('is $isCompatible for fiber_app $version', () {
        // Arrange
        final described = spec;

        // Act
        final isResultCompatible = described.isCompatibleWith(version);

        // Assert
        expect(isResultCompatible, isCompatible);
      });
    }

    test('throws for a text that is not a version', () {
      // Arrange
      const version = 'latest';

      // Act
      void check() => spec.isCompatibleWith(version);

      // Assert
      expect(check, throwsFormatException);
    });
  });
}
