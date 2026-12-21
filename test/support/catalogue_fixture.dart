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
/// The pieces of a catalogue the tests build on.
library;

Map<String, Object?> catalogueObject(
  String type,
  Map<String, Object?> fields, {
  String? constructor,
  List<Object?> positional = const <Object?>[],
}) => <String, Object?>{
  'object': <String, Object?>{
    'type': type,
    'constructor': ?constructor,
    if (positional.isNotEmpty) 'positional': positional,
    if (fields.isNotEmpty) 'fields': fields,
  },
};

Map<String, Object?> catalogueToken(String path) => <String, Object?>{'token': path};

Map<String, Object?> catalogueButton(Map<String, Object?> fields) => catalogueObject('ButtonStyle', fields);

Map<String, Object?> _background(String token) => <String, Object?>{
  'background': catalogueObject('BackgroundFacet', <String, Object?>{
    'fill': catalogueObject('States', <String, Object?>{
      'normal': catalogueObject(
        'Fill',
        <String, Object?>{},
        constructor: 'color',
        positional: <Object?>[catalogueToken(token)],
      ),
    }),
  }),
  'foreground': catalogueObject('ForegroundFacet', <String, Object?>{
    'color': catalogueObject('States', <String, Object?>{'normal': catalogueToken(token)}),
  }),
};

Map<String, Object?> catalogueJson() => <String, Object?>{
  'version': '2026.12.1',
  'theme': <String, Object?>{
    'spacing': <String, Object?>{
      'mobile': <String, Object?>{
        'none': 0,
        'tiny': 2,
        'extraSmall': 4,
        'small': 8,
        'medium': 12,
        'large': 16,
        'extraLarge': 24,
        'huge': 32,
        'massive': 48,
      },
    },
  },
  'widgets': <String, Object?>{
    'Button': <String, Object?>{
      'doc': 'The buttons of the app.',
      'variants': <String, Object?>{
        'primary': <String, Object?>{
          'doc': 'The button of the main action of a screen.',
          'mobile': <String, Object?>{
            'all': catalogueButton(<String, Object?>{
              ..._background('colors.action.onPrimary'),
              'spacing': catalogueObject('SpacingFacet', <String, Object?>{'gap': catalogueToken('spacing.small')}),
              'motion': catalogueObject('MotionFacet', <String, Object?>{
                'effects': catalogueObject('MotionSpec', <String, Object?>{
                  'duration': catalogueToken('durations.fast'),
                }, constructor: 'timing'),
              }),
            }),
            'ios': catalogueButton(<String, Object?>{
              'spacing': catalogueObject('SpacingFacet', <String, Object?>{'gap': catalogueToken('spacing.medium')}),
            }),
          },
          'web': <String, Object?>{
            'all': catalogueButton(<String, Object?>{..._background('colors.action.onPrimary')}),
          },
        },
        'secondary': <String, Object?>{
          'doc': 'The button of a second action.',
          'extends': 'primary',
          'mobile': <String, Object?>{'all': catalogueButton(_background('colors.action.primary'))},
        },
      },
    },
    'Text': <String, Object?>{
      'defaults': <String, Object?>{
        'mobile': <String, Object?>{
          'all': catalogueObject('RawText', <String, Object?>{'color': catalogueToken('colors.text.primary')}),
        },
      },
    },
  },
};

Map<String, Object?> catalogueAt(Map<String, Object?> json, List<String> keys) {
  var node = json;
  for (final key in keys) {
    node = node[key]! as Map<String, Object?>;
  }
  return node;
}
