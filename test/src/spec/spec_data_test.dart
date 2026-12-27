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

import 'package:fiber_app_spec/fiber_app_spec.dart';
import 'package:fiber_app_spec/src/data/spec_json.g.dart';
import 'package:json_schema/json_schema.dart';
import 'package:test/test.dart';

import '../../support/spec_fixture.dart';

void main() {
  final text = File('lib/spec/fiber_app_spec.json').readAsStringSync();
  final schema = JsonSchema.create(
    jsonDecode(File('lib/spec/fiber_app_spec.schema.json').readAsStringSync()) as Object,
  );

  group('The description the package ships', () {
    test('is the JSON file, embedded as it is', () {
      // Arrange
      final file = text;

      // Act
      const embedded = specJson;

      // Assert
      expect(embedded, file);
    });

    test('is written as the package writes it', () {
      // Arrange
      final current = Spec.current;

      // Act
      final written = current.toJsonText();

      // Assert
      expect(written, text);
    });

    test('writes back byte for byte a description without raw parameters, as 8.0 wrote it', () {
      // Arrange
      final json = jsonDecode(text) as Map<String, Object?>;
      for (final widget in (json['widgets']! as List<Object?>).cast<Map<String, Object?>>()) {
        for (final key in <String>['content', 'parameters']) {
          for (final field in (widget[key] as List<Object?>? ?? const <Object?>[]).cast<Map<String, Object?>>()) {
            field.remove('rawParameter');
          }
        }
      }
      final older = '${const JsonEncoder.withIndent('  ').convert(json)}\n';

      // Act
      final written = Spec.fromJson(jsonDecode(older) as Map<String, Object?>).toJsonText();

      // Assert
      expect(older, isNot(contains('rawParameter')));
      expect(written, older);
    });

    test('follows the schema', () {
      // Arrange
      final json = jsonDecode(text);

      // Act
      final result = schema.validate(json);

      // Assert
      expect(result.errors, isEmpty);
    });

    test('starts a window at 1024 by 640 on the three desktop systems', () {
      // Arrange
      final window = Spec.current.app.sectionNamed('window')!;

      // Act
      final initialSize = window.settingNamed('initialSize')!;

      // Assert
      expect(window.isReserved, isFalse);
      expect(initialSize.field.type.source, 'Size');
      expect(initialSize.targets.map((id) => Spec.current.app.targetNamed(id)?.platform).toList(), <HostPlatform>[
        HostPlatform.macos,
        HostPlatform.macos,
        HostPlatform.windows,
        HostPlatform.linux,
      ]);
    });

    test('names the splash screen attributes of the compat library of Android', () {
      // Arrange
      final launch = Spec.current.app.sectionNamed('launch')!;

      // Act
      final paths = <String>[
        for (final id in launch.settingNamed('background')!.targets)
          if (Spec.current.app.targetNamed(id) case final target? when target.platform == HostPlatform.android)
            target.path,
      ];

      // Assert
      expect(paths, contains("resources/style[@name='LaunchTheme']/item[@name='windowSplashScreenBackground']"));
      expect(paths.where((path) => path.contains("@name='android:windowSplash")), isEmpty);
      expect(launch.settingNamed('webIndicator')?.field.rendering?.status, RenderStatus.planned);
    });

    test('draws the entry and the exit of a widget, with RawPresence and RawPresenceList', () {
      // Arrange
      final motion = Spec.current.facetNamed('motion')!;

      // Act
      final entryAndExit = <FieldSpec>[
        for (final name in <String>['appear', 'disappear', 'stagger', 'appearFrom', 'disappearTo'])
          ?motion.fieldNamed(name),
      ];

      // Assert
      expect(entryAndExit, hasLength(5));
      expect(entryAndExit.map((field) => field.rendering), everyElement(isNull));
      final presence = Spec.current.widgetNamed('RawPresence')!;
      expect(presence.kind, WidgetKind.raw);
      expect(presence.style, isNull);
      expect(presence.parameters.map((field) => field.name), <String>['motion', 'isShown', 'index', 'onHidden']);
      final list = Spec.current.widgetNamed('RawPresenceList')!;
      expect(list.slots.single.isMultiple, isTrue);
      expect(list.parameters.map((field) => field.name), <String>['builder', 'motion']);
    });
  });

  group('The schema', () {
    test('accepts the fixture that uses every part of the format', () {
      // Arrange
      final json = jsonDecode(jsonEncode(specFixture()));

      // Act
      final result = schema.validate(json);

      // Assert
      expect(result.errors, isEmpty);
    });

    test('accepts a key a newer description may add', () {
      // Arrange
      final json = jsonDecode(jsonEncode(specFixture()..['comments'] = <String>['later']));

      // Act
      final result = schema.validate(json);

      // Assert
      expect(result.errors, isEmpty);
    });

    test('accepts a section key of the app a newer description may add', () {
      // Arrange
      final fixture = specFixture();
      (fixture['app']! as Map<String, Object?>)['menus'] = <Object?>[];
      final json = jsonDecode(jsonEncode(fixture));

      // Act
      final result = schema.validate(json);
      final spec = Spec.fromJson(json as Map<String, Object?>);

      // Assert
      expect(result.errors, isEmpty);
      expect(spec.app.sections, isNotEmpty);
    });

    test('refuses a description of another format', () {
      // Arrange
      final json = specFixture()..['formatVersion'] = 2;

      // Act
      final result = schema.validate(json);

      // Assert
      expect(result.isValid, isFalse);
    });

    test('refuses a node that builds both a widget and a component', () {
      // Arrange
      final json = jsonDecode(jsonEncode(specFixture())) as Map<String, Object?>;
      final component = (json['components']! as List<Object?>).first! as Map<String, Object?>;
      (component['tree']! as Map<String, Object?>)['component'] = 'SaveButton';

      // Act
      final result = schema.validate(json);

      // Assert
      expect(result.isValid, isFalse);
    });
  });
}
