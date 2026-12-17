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

import 'package:fiber_spec/fiber_spec.dart';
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
      ];

      // Act
      final written = <Object>[for (final json in jsons) _read(json).toJson()];

      // Assert
      expect(written, jsons);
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
        <String, Object?>{'unknown': 1},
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
      ]);
    });
  });

  group('StandardValue.dartSource', () {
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
      ];

      // Act
      final constants = <bool>[for (final value in values) value.isConstant];

      // Assert
      expect(constants, <bool>[true, true, true, true, true, true, false, false, false, false, false, false]);
    });
  });
}
