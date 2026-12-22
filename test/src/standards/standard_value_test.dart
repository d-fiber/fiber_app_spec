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

String? _tokens(String path) => switch (path) {
  'interaction.pressed' => 'Interaction',
  'opacities.disabled' => 'Opacities',
  'colors.shadow.primary' => 'ShadowColors',
  _ => null,
};

StandardValue _read(Object? json) => StandardValue.read(json, path: r'$');

const String _shadows =
    '<BoxShadow>[BoxShadow(color: const ShadowColors().primary, offset: const Offset(0, 2), blurRadius: 6), '
    'BoxShadow(color: const ThemeColor(light: Color(0xFF000000), dark: Color(0xFF000000)).color, '
    'offset: const Offset(1, 0), spreadRadius: 2)]';

const String _contrasts =
    'const ThemeColor(light: Color(0xFF007AFF), dark: Color(0xFF0A84FF), '
    'mediumContrast: ThemeColor(light: Color(0xFF0060DF), dark: Color(0xFF2C91FF)), '
    'highContrast: ThemeColor(light: Color(0xFF0040DD), dark: Color(0xFF409CFF)), '
    'elevated: ThemeColor(light: Color(0xFFFF0000), dark: Color(0x00000000))).color';

const String _displayP3 =
    'const ThemeColor(light: Color.from(alpha: 1, red: 1, green: 0, blue: 0, colorSpace: ColorSpace.displayP3), '
    'dark: Color.from(alpha: 0.5019607843137255, red: 0, green: 0, blue: 0, colorSpace: ColorSpace.displayP3)).color';

const String _radial =
    'RadialGradient(colors: <Color>[const ShadowColors().primary, brandAt(0.5)], stops: <double>[0, 1], '
    'radius: 0.5)';

SpecErrorCode? _errorOf(Object? json) {
  try {
    _read(json);
    return null;
  } on SpecFormatException catch (error) {
    return error.code;
  }
}

void main() {
  group('StandardValue.read', () {
    test('reads every kind and writes it back as it was', () {
      // Arrange
      final jsons = <Object>[
        16,
        0.5,
        true,
        <String, Object?>{'enum': 'FontFamily.inter'},
        <String, Object?>{
          'color': <String, Object?>{'light': '0xFFFA062B', 'dark': '0x00000000'},
        },
        <String, Object?>{'brand': 0.16},
        <String, Object?>{'token': 'interaction.pressed'},
        <String, Object?>{'token': 'interaction.pressed', 'alpha': 0},
        <String, Object?>{'milliseconds': 300},
        <String, Object?>{
          'cubic': <Object?>[0.2, 0, 0, 1],
        },
        <String, Object?>{
          'font': <String, Object?>{'size': 16, 'weight': 400, 'lineHeight': 24, 'letterSpacing': -0.25},
        },
        <String, Object?>{
          'shadows': <Object?>[
            <String, Object?>{
              'color': <String, Object?>{'token': 'colors.shadow.primary'},
              'y': 2,
              'blur': 6,
            },
          ],
        },
        <String, Object?>{
          'insets': <String, Object?>{'all': 16},
        },
        <String, Object?>{
          'insets': <String, Object?>{'left': 1, 'top': 2, 'right': 3, 'bottom': 4},
        },
        <String, Object?>{
          'object': <String, Object?>{
            'type': 'MotionSpec',
            'constructor': 'themed',
            'positional': <Object?>[
              <String, Object?>{'enum': 'SpringToken.fastSpatial'},
            ],
            'fields': <String, Object?>{'isReversed': false},
          },
        },
        <String, Object?>{
          'list': <String, Object?>{
            'type': 'double',
            'items': <Object?>[1, 2],
          },
        },
        <String, Object?>{'code': 'Fill.none'},
        <String, Object?>{
          'color': <String, Object?>{
            'light': '0xFF007AFF',
            'dark': '0xFF0A84FF',
            'mediumContrast': <String, Object?>{'light': '0xFF0060DF', 'dark': '0xFF2C91FF'},
            'highContrast': <String, Object?>{'light': '0xFF0040DD', 'dark': '0xFF409CFF'},
            'elevated': <String, Object?>{'light': '0xFF007AFF', 'dark': '0xFF0A84FF', 'space': 'displayP3'},
            'isDynamicAccent': true,
          },
        },
        <String, Object?>{
          'insets': <String, Object?>{'start': 1, 'top': 2, 'end': 3, 'bottom': 4},
        },
        <String, Object?>{
          'gradient': <String, Object?>{
            'kind': 'linear',
            'colors': <Object?>[
              <String, Object?>{'token': 'colors.shadow.primary'},
              <String, Object?>{'brand': 0.5},
            ],
            'stops': <Object?>[0, 1],
            'fields': <String, Object?>{
              'begin': <String, Object?>{'code': 'Alignment.topCenter'},
            },
          },
        },
        <String, Object?>{'asset': 'images.logo'},
        <String, Object?>{'icon': 'add'},
        <String, Object?>{'string': 'task.save'},
        <String, Object?>{
          'string': 'task.count',
          'arguments': <String, Object?>{
            'count': <String, Object?>{'bind': 'state.count'},
          },
        },
        <String, Object?>{'bind': 'state.title'},
        <String, Object?>{
          'action': <String, Object?>{'method': 'save', 'isContextPassed': true, 'isValuePassed': true},
        },
        <String, Object?>{
          'instance': <String, Object?>{
            'component': 'TaskRow',
            'parameters': <String, Object?>{
              'title': <String, Object?>{'bind': 'task.title'},
            },
            'facets': <String, Object?>{
              'spacing': <String, Object?>{'code': 'SpacingFacet.none'},
            },
          },
        },
        <String, Object?>{
          'responsive': <String, Object?>{'compact': 16, 'expanded': 24},
        },
        <String, Object?>{
          'shape': <String, Object?>{'sides': 6},
        },
        <String, Object?>{
          'colorRef': <String, Object?>{'token': 'colors.background.primary'},
        },
        <String, Object?>{
          'colorRef': <String, Object?>{
            'color': <String, Object?>{'light': '0xFFFFFFFF', 'dark': '0xFF000000'},
          },
        },
        <String, Object?>{
          'image': <String, Object?>{'asset': 'images.icon', 'dark': 'images.iconDark', 'tinted': 'images.iconTinted'},
        },
        <String, Object?>{
          'image': <String, Object?>{'asset': 'images.icon'},
        },
        <String, Object?>{'vector': 'images.logo'},
        <String, Object?>{
          'localized': <String, Object?>{'key': 'app.cameraReason'},
        },
        <String, Object?>{
          'localized': <String, Object?>{
            'texts': <String, Object?>{'en': 'Scan', 'fr': 'Scanner'},
          },
        },
        <String, Object?>{
          'perPlatform': <String, Object?>{
            'type': 'ThemeFont',
            'values': <String, Object?>{
              'ios': <String, Object?>{'code': 'Font.sf'},
              'android': <String, Object?>{'code': 'Font.roboto'},
            },
          },
        },
        <String, Object?>{
          'size': <String, Object?>{'width': 1280, 'height': 800},
        },
        <String, Object?>{
          'point': <String, Object?>{'x': 0, 'y': 28},
        },
        <String, Object?>{
          'enumSet': <String, Object?>{
            'type': 'Orientation',
            'values': <Object?>['portrait', 'landscape'],
          },
        },
        <String, Object?>{'file': 'assets/app/AppIcon.icon'},
      ];

      // Act
      final written = <Object>[for (final json in jsons) _read(json).toJson()];
      final readTwice = <bool>[for (final json in jsons) _read(json) == _read(json)];

      // Assert
      expect(written, jsons);
      expect(readTwice, everyElement(isTrue));
    });

    test('reads insets given side by side with zero for a missing side', () {
      // Arrange
      final json = <String, Object?>{
        'insets': <String, Object?>{'top': 8},
      };

      // Act
      final insets = _read(json);

      // Assert
      expect(insets, const InsetsStandard(left: 0, top: 8, right: 0, bottom: 0));
    });

    test('reads a font without letter spacing as none', () {
      // Arrange
      final json = <String, Object?>{
        'font': <String, Object?>{'size': 16, 'weight': 400, 'lineHeight': 24},
      };

      // Act
      final font = _read(json);

      // Assert
      expect(font, const FontStandard(size: 16, weight: 400, lineHeight: 24, letterSpacing: 0));
    });

    test('rejects what it cannot read, at its path', () {
      // Arrange
      final jsons = <Object?>[
        'text',
        null,
        <String, Object?>{},
        <String, Object?>{'enum': 'inter'},
        <String, Object?>{'enum': 'FontFamily.'},
        <String, Object?>{
          'color': <String, Object?>{'light': '#FFFFFF', 'dark': '0x00000000'},
        },
        <String, Object?>{
          'cubic': <Object?>[0.2, 0, 1],
        },
        <String, Object?>{
          'cubic': <Object?>['a', 0, 0, 1],
        },
        <String, Object?>{
          'object': <String, Object?>{'type': 'Fill', 'positional': 1},
        },
        <String, Object?>{
          'list': <String, Object?>{'type': 'Fill', 'items': 1},
        },
        <String, Object?>{'brand': 'high'},
        <String, Object?>{
          'shadows': <Object?>[<String, Object?>{}],
        },
        <String, Object?>{
          'gradient': <String, Object?>{'kind': 'conic', 'colors': <Object?>[]},
        },
        <String, Object?>{
          'gradient': <String, Object?>{
            'kind': 'linear',
            'colors': <Object?>[],
            'stops': <Object?>['a'],
          },
        },
        <String, Object?>{
          'gradient': <String, Object?>{'kind': 'linear', 'colors': 1},
        },
        <String, Object?>{
          'responsive': <String, Object?>{'medium': 1},
        },
        <String, Object?>{
          'size': <String, Object?>{'width': 1},
        },
        <String, Object?>{
          'size': <String, Object?>{'height': 1},
        },
      ];

      // Act
      final codes = <SpecErrorCode?>[for (final json in jsons) _errorOf(json)];

      // Assert
      expect(codes, <SpecErrorCode?>[
        SpecErrorCode.wrongType,
        SpecErrorCode.wrongType,
        SpecErrorCode.wrongType,
        SpecErrorCode.wrongType,
        SpecErrorCode.wrongType,
        SpecErrorCode.wrongType,
        SpecErrorCode.wrongType,
        SpecErrorCode.wrongType,
        SpecErrorCode.notAList,
        SpecErrorCode.notAList,
        SpecErrorCode.wrongType,
        SpecErrorCode.missingKey,
        SpecErrorCode.wrongType,
        SpecErrorCode.wrongType,
        SpecErrorCode.notAList,
        SpecErrorCode.missingKey,
        SpecErrorCode.missingKey,
        SpecErrorCode.missingKey,
      ]);
    });
  });

  group('StandardValue.dartSource', () {
    test('reads the tokens through Theme when they are static', () {
      // Arrange
      const value = ObjectStandard(
        type: 'SpacingFacet',
        fields: <String, StandardValue>{
          'gap': TokenStandard('spacing.small'),
          'padding': InsetsStandard.all(16),
          'shadow': ShadowsStandard(<ShadowStandard>[
            ShadowStandard(color: TokenStandard('colors.shadow.primary', alpha: NumberStandard(0.5)), y: 2),
          ]),
        },
      );

      // Act
      final source = value.dartSource(tokens: Spec.current.tokenClassOf, isThemeStatic: true);

      // Assert
      expect(
        source,
        'SpacingFacet(gap: Theme.spacing.small, padding: const EdgeInsets.all(16), shadow: <BoxShadow>[BoxShadow(color: '
        'Theme.colors.shadow.primary.withValues(alpha: 0.5), offset: const Offset(0, 2))])',
      );
    });

    test('writes each kind as Dart', () {
      // Arrange
      final values = <StandardValue>[
        const NumberStandard(16),
        const NumberStandard(16.0),
        const NumberStandard(0.38),
        const BoolStandard(true),
        const EnumStandard(type: 'FontFamily', value: 'inter'),
        const ColorStandard(light: 0xFFFA062B, dark: 0x1A000000),
        const BrandStandard(0.16),
        const TokenStandard('interaction.pressed', alpha: NumberStandard(0)),
        const DurationStandard(300),
        const CubicStandard(x1: 0.2, y1: 0, x2: 0, y2: 1),
        const FontStandard(size: 48, weight: 800, lineHeight: 56, letterSpacing: -0.48),
        const ShadowsStandard(<ShadowStandard>[
          ShadowStandard(color: TokenStandard('colors.shadow.primary'), y: 2, blur: 6),
          ShadowStandard(color: ColorStandard(light: 0xFF000000, dark: 0xFF000000), x: 1, spread: 2),
        ]),
        const InsetsStandard.all(16),
        const InsetsStandard(left: 1, top: 2, right: 3, bottom: 4),
        const CodeStandard('Fill.none'),
        const ColorStandard(
          light: 0xFF007AFF,
          dark: 0xFF0A84FF,
          highContrast: ColorStandard(light: 0xFF0040DD, dark: 0xFF409CFF),
          elevated: ColorStandard(light: 0xFFFF0000, dark: 0x00000000),
          mediumContrast: ColorStandard(light: 0xFF0060DF, dark: 0xFF2C91FF),
        ),
        const ColorStandard(light: 0xFF007AFF, dark: 0xFF0A84FF, isDynamicAccent: true),
        const ColorStandard(light: 0xFFFF0000, dark: 0x80000000, isDisplayP3: true),
        const InsetsStandard.directional(start: 1, top: 2, end: 3, bottom: 4),
        const InsetsStandard.directional(start: 8, top: 8, end: 8, bottom: 8),
        const GradientStandard(
          kind: 'radial',
          colors: <StandardValue>[TokenStandard('colors.shadow.primary'), BrandStandard(0.5)],
          stops: <num>[0, 1],
          fields: <String, StandardValue>{'radius': NumberStandard(0.5)},
        ),
        const GradientStandard(
          kind: 'sweep',
          colors: <StandardValue>[CodeStandard('Color(0xFF000000)'), CodeStandard('Color(0xFFFFFFFF)')],
        ),
        const AssetStandard('images.logo'),
        const IconStandard('add'),
        const StringStandard('task.save'),
        const StringStandard('task.count', arguments: <String, StandardValue>{'count': BindStandard('state.count')}),
        const BindStandard('state.title'),
        const ActionStandard('save'),
        const ActionStandard('open', isContextPassed: true),
        const ActionStandard('toggle', isValuePassed: true),
        const InstanceStandard(
          'TaskRow',
          parameters: <String, StandardValue>{'title': BindStandard('task.title')},
          facets: <String, StandardValue>{'spacing': CodeStandard('SpacingFacet.none')},
        ),
        const ResponsiveStandard(<String, StandardValue>{
          'compact': NumberStandard(16),
          'expanded': NumberStandard(24),
        }),
        const ResponsiveStandard(<String, StandardValue>{'compact': TokenStandard('interaction.pressed')}),
      ];

      // Act
      final sources = <String>[for (final value in values) value.dartSource(tokens: _tokens)];

      // Assert
      expect(sources, <String>[
        '16',
        '16',
        '0.38',
        'true',
        'FontFamily.inter',
        'const ThemeColor(light: Color(0xFFFA062B), dark: Color(0x1A000000)).color',
        'brandAt(0.16)',
        'const Interaction().pressed.withValues(alpha: 0)',
        'const Duration(milliseconds: 300)',
        'const Cubic(0.2, 0, 0, 1)',
        'const ThemeFont.all(Font(size: 48, weight: FontWeight.w800, height: 56 / 48, letterSpacing: -0.48)).style',
        _shadows,
        'const EdgeInsets.all(16)',
        'const EdgeInsets.fromLTRB(1, 2, 3, 4)',
        'Fill.none',
        _contrasts,
        'const ThemeColor.dynamicAccent(light: Color(0xFF007AFF), dark: Color(0xFF0A84FF)).color',
        _displayP3,
        'const EdgeInsetsDirectional.fromSTEB(1, 2, 3, 4)',
        'const EdgeInsets.all(8)',
        _radial,
        'SweepGradient(colors: <Color>[Color(0xFF000000), Color(0xFFFFFFFF)])',
        'Assets.images.logo',
        'FamilyIcons.add',
        'Strings.of(context).task.save',
        'Strings.of(context).task.count(count: state.count)',
        'state.title',
        '() => provider.save()',
        '() => provider.open(context)',
        '(value) => provider.toggle(value)',
        'TaskRow(title: task.title, spacing: SpacingFacet.none)',
        'const Responsive(compact: 16, expanded: 24)',
        'Responsive(compact: const Interaction().pressed)',
      ]);
    });

    test('writes const once, before the outermost constant', () {
      // Arrange
      const style = ObjectStandard(
        type: 'SurfaceStyle',
        fields: <String, StandardValue>{
          'feedback': ObjectStandard(
            type: 'FeedbackFacet',
            fields: <String, StandardValue>{
              'effects': ListStandard(
                type: 'FeedbackEffect',
                items: <StandardValue>[
                  ObjectStandard(
                    type: 'ScaleFeedback',
                    fields: <String, StandardValue>{
                      'scale': NumberStandard(0.96),
                      'motion': ObjectStandard(
                        type: 'MotionSpec',
                        constructor: 'themed',
                        positional: <StandardValue>[EnumStandard(type: 'SpringToken', value: 'fastSpatial')],
                      ),
                      'duration': DurationStandard(100),
                    },
                  ),
                ],
              ),
            },
          ),
          'effects': ObjectStandard(
            type: 'EffectsFacet',
            fields: <String, StandardValue>{
              'opacity': ObjectStandard(
                type: 'States',
                fields: <String, StandardValue>{
                  'normal': NumberStandard(1),
                  'disabled': TokenStandard('opacities.disabled'),
                },
              ),
            },
          ),
        },
      );

      // Act
      final source = style.dartSource(tokens: _tokens);

      // Assert
      expect(
        source,
        'SurfaceStyle(feedback: const FeedbackFacet(effects: <FeedbackEffect>[ScaleFeedback(scale: 0.96, '
        'motion: MotionSpec.themed(SpringToken.fastSpatial), duration: Duration(milliseconds: 100))]), '
        'effects: EffectsFacet(opacity: States(normal: 1, disabled: const Opacities().disabled)))',
      );
      expect(style.isConstant, isFalse);
      expect(
        const ListStandard(type: 'double', items: <StandardValue>[]).dartSource(tokens: _tokens),
        'const <double>[]',
      );
    });

    test('lists the tokens and the objects of a value', () {
      // Arrange
      const value = ListStandard(
        type: 'Object',
        items: <StandardValue>[
          ObjectStandard(
            type: 'States',
            fields: <String, StandardValue>{
              'normal': TokenStandard('interaction.pressed', alpha: TokenStandard('opacities.disabled')),
            },
          ),
          ShadowsStandard(<ShadowStandard>[ShadowStandard(color: TokenStandard('colors.shadow.primary'))]),
        ],
      );

      // Act
      final tokens = value.tokens;
      final objects = value.objects;

      // Assert
      expect(tokens, <String>['interaction.pressed', 'opacities.disabled', 'colors.shadow.primary']);
      expect(objects.map((object) => object.type), <String>['States']);
      expect(const NumberStandard(1).tokens, isEmpty);
      expect(const NumberStandard(1).objects, isEmpty);
    });

    test('lists the tokens and the objects inside the new kinds', () {
      // Arrange
      const value = ResponsiveStandard(<String, StandardValue>{
        'compact': InstanceStandard(
          'TaskRow',
          parameters: <String, StandardValue>{
            'title': StringStandard(
              'task.title',
              arguments: <String, StandardValue>{'n': TokenStandard('spacing.small')},
            ),
          },
          facets: <String, StandardValue>{
            'background': ObjectStandard(
              type: 'BackgroundFacet',
              fields: <String, StandardValue>{
                'gradient': GradientStandard(
                  kind: 'linear',
                  colors: <StandardValue>[TokenStandard('colors.action.primary'), BrandStandard(1)],
                ),
              },
            ),
          },
        ),
      });

      // Act
      final tokens = value.tokens;
      final objects = value.objects;

      // Assert
      expect(tokens, <String>['spacing.small', 'colors.action.primary']);
      expect(objects.map((object) => object.type), <String>['BackgroundFacet']);
    });

    test('keeps a value of a kind a newer format adds, but cannot write it as Dart', () {
      // Arrange
      final value = _read(<String, Object?>{'shape': 'star'});

      // Act
      String write() => value.dartSource(tokens: _tokens);

      // Assert
      expect(value, const UnknownStandard(<String, Object?>{'shape': 'star'}));
      expect(value.isConstant, isFalse);
      expect(write, throwsUnsupportedError);
    });

    test('writes the values of the settings of an app as Dart', () {
      // Arrange
      final values = <StandardValue>[
        const ColorRefStandard.token('colors.shadow.primary'),
        const ColorRefStandard.color(ColorStandard(light: 0xFFFFFFFF, dark: 0xFF000000)),
        const ImageStandard('images.icon', dark: 'images.iconDark'),
        const VectorStandard('images.logo'),
        const LocalizedStandard.key('app.name'),
        const LocalizedStandard.texts(<String, String>{'en': "It's", 'fr': r'a \ b'}),
        const PerPlatformStandard(
          type: 'ThemeFont',
          values: <HostPlatform, StandardValue>{
            HostPlatform.android: CodeStandard('Font.roboto'),
            HostPlatform.ios: CodeStandard('Font.sf'),
          },
        ),
        const PerPlatformStandard(
          type: 'Insets',
          values: <HostPlatform, StandardValue>{HostPlatform.macos: NumberStandard(8)},
        ),
        const SizeStandard(width: 1280, height: 800),
        const PointStandard(x: 0, y: 28.5),
        const EnumSetStandard(type: 'Orientation', values: <String>['portrait', 'landscape']),
        const FileStandard('assets/app/AppIcon.icon'),
      ];

      // Act
      final sources = <String>[for (final value in values) value.dartSource(tokens: _tokens)];

      // Assert
      expect(sources, <String>[
        'const ShadowColors().primary',
        'const ThemeColor(light: Color(0xFFFFFFFF), dark: Color(0xFF000000)).color',
        'Assets.images.icon',
        'Assets.images.logo',
        'Strings.of(context).app.name',
        r"const <String, String>{'en': 'It\'s', 'fr': 'a \\ b'}",
        'ThemeFont(android: Font.roboto, ios: Font.sf)',
        'const Insets(macos: 8)',
        'const Size(1280, 800)',
        'const Offset(0, 28.5)',
        'const <Orientation>[Orientation.portrait, Orientation.landscape]',
        "'assets/app/AppIcon.icon'",
      ]);
      expect((values.first as ColorRefStandard).tokenPath, 'colors.shadow.primary');
      expect((values[1] as ColorRefStandard).tokenPath, isNull);
      expect(values.first.tokens, <String>['colors.shadow.primary']);
      expect(
        const PerPlatformStandard(
          type: 'Gap',
          values: <HostPlatform, StandardValue>{HostPlatform.ios: TokenStandard('spacing.small')},
        ).tokens,
        <String>['spacing.small'],
      );
      expect(
        <bool>[for (final value in values) value.isConstant],
        <bool>[false, false, false, false, false, true, false, true, true, true, true, true],
      );
    });

    test('refuses a token no part holds', () {
      // Arrange
      const token = TokenStandard('colors.unknown');

      // Act
      String write() => token.dartSource(tokens: _tokens);

      // Assert
      expect(write, throwsArgumentError);
    });

    test('tells which values are constants', () {
      // Arrange
      final values = <StandardValue>[
        const NumberStandard(1),
        const BoolStandard(true),
        const EnumStandard(type: 'Axis', value: 'vertical'),
        const DurationStandard(1),
        const CubicStandard(x1: 0, y1: 0, x2: 1, y2: 1),
        const InsetsStandard.all(1),
        const ColorStandard(light: 0, dark: 0),
        const BrandStandard(0.1),
        const TokenStandard('interaction.pressed'),
        const FontStandard(size: 1, weight: 400, lineHeight: 1, letterSpacing: 0),
        const ShadowsStandard(<ShadowStandard>[]),
        const CodeStandard('x'),
        const IconStandard('add'),
        const AssetStandard('images.logo'),
        const StringStandard('a'),
        const BindStandard('a'),
        const ActionStandard('a'),
        const InstanceStandard('A'),
      ];

      // Act
      final constants = <bool>[for (final value in values) value.isConstant];

      // Assert
      expect(constants, <bool>[
        true,
        true,
        true,
        true,
        true,
        true,
        false,
        false,
        false,
        false,
        false,
        false,
        true,
        false,
        false,
        false,
        false,
        false,
      ]);
    });
  });

  group('PlatformMapStandard', () {
    test('reads a value per platform, a key that names no platform included, and writes it back', () {
      // Arrange
      final json = <String, Object?>{
        'all': 1,
        'android': <String, Object?>{'token': 'interaction.pressed'},
        'ios': 0.96,
      };

      // Act
      final value = _read(json);

      // Assert
      expect(value, isA<PlatformMapStandard>());
      final map = value as PlatformMapStandard;
      expect(map.valueOn(HostPlatform.android), const TokenStandard('interaction.pressed'));
      expect(map.valueOn(HostPlatform.ios), const NumberStandard(0.96));
      expect(map.valueOn(HostPlatform.macos), isNull);
      expect(map.toJson(), json);
      expect(map.tokens, <String>['interaction.pressed']);
      expect(map.isConstant, isFalse);
    });

    test('keeps a map that names no platform as a value of a newer format', () {
      // Arrange
      final json = <String, Object?>{'newKind': 1};

      // Act
      final value = _read(json);

      // Assert
      expect(value, isA<UnknownStandard>());
    });

    test('is written as Dart only once resolved for one platform', () {
      // Arrange
      const value = PlatformMapStandard(<String, StandardValue>{
        'android': NumberStandard(0.96),
        'ios': NumberStandard(0.98),
      });

      // Act
      String write() => value.dartSource(tokens: _tokens);
      final ios = value.resolvedFor(HostPlatform.ios).dartSource(tokens: _tokens);

      // Assert
      expect(write, throwsUnsupportedError);
      expect(ios, '0.98');
    });
  });

  group('StandardValue.resolvedFor and wrappedFor', () {
    const object = ObjectStandard(
      type: 'Fill',
      constructor: 'color',
      positional: <StandardValue>[TokenStandard('colors.shadow.primary')],
      fields: <String, StandardValue>{
        'effects': ListStandard(type: 'double', items: <StandardValue>[NumberStandard(1), BoolStandard(true)]),
      },
    );

    test('wraps each value inside the objects and the lists, and keeps them', () {
      // Arrange
      const value = object;

      // Act
      final wrapped = value.wrappedFor(PlatformFamily.desktop);

      // Assert
      expect(wrapped.positional.single, isA<PlatformMapStandard>());
      expect((wrapped.positional.single as PlatformMapStandard).values.keys, <String>['macos', 'windows', 'linux']);
      final list = wrapped.fields['effects']! as ListStandard;
      expect(list.items, <StandardValue>[
        const NumberStandard(1).wrappedFor(PlatformFamily.desktop),
        const BoolStandard(true).wrappedFor(PlatformFamily.desktop),
      ]);
      expect(wrapped.wrappedFor(PlatformFamily.desktop), wrapped);
    });

    test('resolves a wrapped value to the plain one on each platform, and keeps a plain value', () {
      // Arrange
      final wrapped = object.wrappedFor(PlatformFamily.mobile);

      // Act
      final resolved = <StandardValue>[
        for (final platform in HostPlatform.keysOf(PlatformFamily.mobile)) wrapped.resolvedFor(platform),
      ];

      // Assert
      expect(resolved, <StandardValue>[object, object]);
      expect(object.resolvedFor(HostPlatform.chromium), object);
      expect(object.wrappedFor(PlatformFamily.web), object);
    });

    test('fails on a platform the value gives nothing for', () {
      // Arrange
      const value = PlatformMapStandard(<String, StandardValue>{'android': NumberStandard(1)});

      // Act
      StandardValue resolve() => value.resolvedFor(HostPlatform.ios);

      // Assert
      expect(resolve, throwsStateError);
    });
  });
}
