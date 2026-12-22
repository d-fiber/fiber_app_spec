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
/// The catalogues of families the tests build on, each value written per platform of its family.
library;

import 'catalogue_fixture.dart';

/// [value] for each platform of mobile, [ios] on iOS when it is given.
Map<String, Object?> onMobile(Object? value, {Object? ios}) => <String, Object?>{'android': value, 'ios': ios ?? value};

/// [value] for each platform of desktop.
Map<String, Object?> onDesktop(Object? value) => <String, Object?>{'macos': value, 'windows': value, 'linux': value};

Map<String, Object?> familyFill(Object? color) => catalogueObject('BackgroundFacet', <String, Object?>{
  'fill': catalogueObject('States', <String, Object?>{
    'normal': catalogueObject('Fill', <String, Object?>{}, constructor: 'color', positional: <Object?>[color]),
  }),
});

Map<String, Object?> familyFacet(String name, {String? group}) => <String, Object?>{'name': name, 'group': ?group};

Map<String, Object?> familySpacing(Map<String, Object?> Function(Object? value) wrap) => <String, Object?>{
  for (final MapEntry(:key, :value) in const <String, int>{
    'none': 0,
    'tiny': 2,
    'extraSmall': 4,
    'small': 8,
    'medium': 12,
    'large': 16,
    'extraLarge': 24,
    'huge': 32,
    'massive': 48,
  }.entries)
    key: wrap(value),
};

Map<String, Object?> mobileJson() => <String, Object?>{
  'version': '2026.12.1',
  'family': 'mobile',
  'platforms': <Object?>['android', 'ios'],
  'theme': <String, Object?>{'spacing': familySpacing(onMobile)},
  'widgets': <String, Object?>{
    'Button': <String, Object?>{
      'doc': 'The buttons of the app.',
      'facets': <Object?>[familyFacet('spacing'), familyFacet('background', group: 'Fill'), familyFacet('motion')],
      'variants': <String, Object?>{
        'primary': <String, Object?>{
          'doc': 'The button of the main action of a screen.',
          ...catalogueButton(<String, Object?>{
            'background': familyFill(onMobile(catalogueToken('colors.action.primary'))),
            'spacing': catalogueObject('SpacingFacet', <String, Object?>{
              'gap': onMobile(catalogueToken('spacing.small'), ios: catalogueToken('spacing.medium')),
            }),
            'motion': catalogueObject('MotionFacet', <String, Object?>{
              'effects': catalogueObject('MotionSpec', <String, Object?>{
                'duration': onMobile(catalogueToken('durations.fast')),
              }, constructor: 'timing'),
            }),
          }),
        },
        'secondary': <String, Object?>{
          'doc': 'The button of a second action.',
          'extends': 'primary',
          ...catalogueButton(<String, Object?>{
            'background': familyFill(onMobile(catalogueToken('colors.action.onPrimary'))),
          }),
        },
      },
    },
    'Switch': <String, Object?>{
      'facets': <Object?>[familyFacet('track.background', group: 'Track')],
      'variants': <String, Object?>{
        'standard': catalogueObject('SwitchStyle', <String, Object?>{
          'track': catalogueObject('ControlPartStyle', <String, Object?>{
            'background': familyFill(onMobile(catalogueToken('colors.action.primary'))),
          }),
        }),
      },
    },
    'Text': <String, Object?>{
      'facets': <Object?>[familyFacet('color')],
      'defaults': catalogueObject('RawText', <String, Object?>{
        'color': onMobile(catalogueToken('colors.text.primary')),
      }),
    },
  },
};

Map<String, Object?> desktopJson() => <String, Object?>{
  'version': '2026.12.3',
  'family': 'desktop',
  'platforms': <Object?>['macos', 'windows', 'linux'],
  'widgets': <String, Object?>{
    'Button': <String, Object?>{
      'facets': <Object?>[familyFacet('background'), familyFacet('pointer')],
      'variants': <String, Object?>{
        'primary': catalogueButton(<String, Object?>{
          'background': familyFill(onDesktop(catalogueToken('colors.action.primary'))),
        }),
      },
    },
  },
};

Map<String, Object?> webJson() => <String, Object?>{
  'version': '2026.12.2',
  'family': 'web',
  'platforms': <Object?>[],
  'widgets': <String, Object?>{
    'Button': <String, Object?>{
      'doc': 'The buttons of the web.',
      'facets': <Object?>[familyFacet('background'), familyFacet('pointer')],
      'variants': <String, Object?>{
        'primary': catalogueButton(<String, Object?>{
          'background': familyFill(catalogueToken('colors.action.primary')),
        }),
      },
    },
  },
};
