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

/// A description that uses every part of the format once, valid for the checker and the schema.
Map<String, Object?> specFixture() => <String, Object?>{
  'formatVersion': 1,
  'fiberApp': '2.0.0',
  'platforms': <Object?>[
    <String, Object?>{'name': 'ios', 'family': 'mobile', 'minVersion': '15.0', 'doc': 'The target of Flutter.'},
    <String, Object?>{'name': 'android', 'family': 'mobile', 'minVersion': '24'},
  ],
  'states': <String, Object?>{
    'inLayer': <String>['disabled', 'pressed'],
    'layers': <String>['error', 'selected'],
  },
  'facets': <Object?>[
    <String, Object?>{
      'name': 'border',
      'className': 'BorderFacet',
      'mixin': 'HasBorder',
      'families': <String>['mobile', 'desktop', 'web'],
      'doc': 'The border of a widget.',
      'file': 'src/widgets/box/border/border_facet.dart',
      'renamedFrom': <String>['FiberBorderFacet'],
      'fields': <Object?>[
        <String, Object?>{'name': 'sides', 'type': 'States<StrokeSides>?', 'doc': 'The sides.'},
        <String, Object?>{'name': 'isPaintedOverContent', 'type': 'bool?'},
      ],
    },
    <String, Object?>{
      'name': 'pointer',
      'className': 'PointerFacet',
      'mixin': 'HasPointer',
      'families': <String>['desktop', 'web'],
      'fields': <Object?>[
        <String, Object?>{'name': 'cursor', 'type': 'States<MouseCursor>?'},
        <String, Object?>{
          'name': 'opacity',
          'type': 'double?',
          'min': 0,
          'max': 1,
          'unit': 'fraction',
          'families': <String>['web'],
          'rendering': <String, Object?>{
            'status': 'fallback',
            'reason': 'Drawn without its blur.',
            'issue': 'https://github.com/d-fiber/fiber_app/issues/50',
          },
        },
      ],
    },
  ],
  'styles': <Object?>[
    <String, Object?>{
      'name': 'SurfaceStyle',
      'doc': 'Every facet of a surface.',
      'file': 'src/widgets/surface/surface_style.dart',
      'facets': <String>['border', 'pointer'],
    },
    <String, Object?>{
      'name': 'FieldStyle',
      'facets': <String>['border'],
      'parts': <Object?>[
        <String, Object?>{'name': 'container', 'style': 'SurfaceStyle', 'doc': 'The box.'},
      ],
    },
  ],
  'widgets': <Object?>[
    <String, Object?>{
      'name': 'Pressable',
      'kind': 'themed',
      'rawWidget': 'RawPressable',
      'style': 'SurfaceStyle',
      'families': <String>['mobile', 'desktop', 'web'],
      'doc': 'A surface that answers a tap.',
      'file': 'src/widgets/interaction/raw_pressable.dart',
      'slots': <Object?>[
        <String, Object?>{
          'name': 'child',
          'doc': 'What the surface holds.',
          'isRequired': true,
          'accepts': <String>['Surface', 'SaveButton'],
        },
        <String, Object?>{'name': 'children', 'isMultiple': true},
      ],
      'content': <Object?>[
        <String, Object?>{'name': 'label', 'type': 'String', 'isPositional': true, 'default': 'Go'},
      ],
      'parameters': <Object?>[
        <String, Object?>{'name': 'onTap', 'type': 'VoidCallback?'},
        <String, Object?>{'name': 'isEnabled', 'type': 'bool', 'default': true},
        <String, Object?>{'name': 'scale', 'type': 'double', 'default': 0.96, 'unit': 'factor'},
        <String, Object?>{'name': 'style', 'type': 'StrokeStyle', 'default': 'solid'},
        <String, Object?>{
          'name': 'duration',
          'type': 'Duration',
          'default': <String, Object?>{'code': 'Duration(milliseconds: 120)'},
          'tokens': <String>['spacing', 'colors.action'],
        },
      ],
      'states': <String>['pressed', 'disabled'],
      'variants': <String, Object?>{
        'source': 'themePart',
        'themePart': 'surfaces',
        'unnamed': 'pressable',
        'excluded': <String>['bounceable'],
        'axes': <Object?>[
          <String, Object?>{
            'name': 'size',
            'doc': 'How large it is.',
            'values': <String>['small', 'medium'],
            'default': 'medium',
          },
        ],
      },
      'renamedFrom': <String>['FiberPressable'],
    },
    <String, Object?>{
      'name': 'Surface',
      'kind': 'raw',
      'rawWidget': 'Surface',
      'style': 'SurfaceStyle',
      'families': <String>['mobile', 'desktop', 'web'],
    },
    <String, Object?>{
      'name': 'Gap',
      'kind': 'raw',
      'rawWidget': 'Gap',
      'families': <String>['mobile', 'desktop', 'web'],
      'deprecated': 'Use the spacing of a frame.',
    },
  ],
  'components': <Object?>[
    <String, Object?>{
      'name': 'SaveButton',
      'families': <String>['mobile', 'desktop', 'web'],
      'doc': 'The button that saves a task.',
      'content': <Object?>[
        <String, Object?>{'name': 'title', 'type': 'String'},
      ],
      'parameters': <Object?>[
        <String, Object?>{'name': 'onSave', 'type': 'VoidCallback?'},
      ],
      'slots': <Object?>[
        <String, Object?>{'name': 'icon'},
      ],
      'variants': <String, Object?>{
        'source': 'catalogue',
        'axes': <Object?>[
          <String, Object?>{
            'name': 'tone',
            'values': <String>['neutral', 'danger'],
          },
        ],
      },
      'tree': <String, Object?>{
        'id': 'button',
        'widget': 'Pressable',
        'variant': 'card',
        'axes': <String, Object?>{'size': 'small'},
        'facets': <String, Object?>{
          'border': <String, Object?>{
            'object': <String, Object?>{
              'type': 'BorderFacet',
              'fields': <String, Object?>{'isPaintedOverContent': true},
            },
          },
        },
        'content': <String, Object?>{
          'label': <String, Object?>{'string': 'task.save'},
        },
        'parameters': <String, Object?>{
          'onTap': <String, Object?>{
            'action': <String, Object?>{'method': 'save', 'isContextPassed': true},
          },
          'isEnabled': <String, Object?>{'bind': 'isEnabled'},
        },
        'slots': <String, Object?>{
          'child': <Object?>[
            <String, Object?>{'id': 'box', 'widget': 'Surface'},
          ],
        },
      },
      'renamedFrom': <String>['FiberSaveButton'],
    },
  ],
  'themeParts': <Object?>[
    <String, Object?>{
      'name': 'surfaces',
      'className': 'Surfaces',
      'baseClass': 'BaseSurfaces',
      'file': 'lib/gen/widgets/styles/surfaces.g.dart',
      'families': <String>['mobile', 'desktop', 'web'],
      'entryType': 'SurfaceStyle',
      'fields': <Object?>[
        <String, Object?>{
          'name': 'pressable',
          'type': 'SurfaceStyle',
          'standard': <String, Object?>{
            'object': <String, Object?>{
              'type': 'SurfaceStyle',
              'fields': <String, Object?>{
                'border': <String, Object?>{
                  'object': <String, Object?>{
                    'type': 'BorderFacet',
                    'fields': <String, Object?>{
                      'sides': <String, Object?>{
                        'object': <String, Object?>{
                          'type': 'States',
                          'fields': <String, Object?>{
                            'normal': <String, Object?>{
                              'object': <String, Object?>{
                                'type': 'StrokeSides',
                                'fields': <String, Object?>{
                                  'top': <String, Object?>{
                                    'object': <String, Object?>{
                                      'type': 'StrokeSide',
                                      'fields': <String, Object?>{
                                        'width': <String, Object?>{'token': 'spacing.small'},
                                        'style': <String, Object?>{'enum': 'StrokeStyle.dashed'},
                                      },
                                    },
                                  },
                                },
                              },
                            },
                          },
                        },
                      },
                      'isPaintedOverContent': true,
                    },
                  },
                },
              },
            },
          },
        },
        <String, Object?>{
          'name': 'filled',
          'type': 'Fill',
          'standard': <String, Object?>{
            'object': <String, Object?>{
              'type': 'Fill',
              'constructor': 'color',
              'positional': <Object?>[
                <String, Object?>{'brand': 0.16},
              ],
            },
          },
        },
        <String, Object?>{
          'name': 'fills',
          'type': 'List<Fill>',
          'standard': <String, Object?>{
            'list': <String, Object?>{
              'type': 'Fill',
              'items': <Object?>[
                <String, Object?>{
                  'object': <String, Object?>{'type': 'NoFill'},
                },
                <String, Object?>{'code': 'Fill.none'},
              ],
            },
          },
        },
      ],
    },
    <String, Object?>{
      'name': 'colors',
      'className': 'Colors',
      'baseClass': 'BaseColors',
      'file': 'lib/src/common/theme/colors.dart',
      'families': <String>['mobile', 'desktop', 'web'],
      'isGivenToTheme': true,
      'doc': 'The colors.',
      'groups': <Object?>[
        <String, Object?>{
          'name': 'action',
          'className': 'ActionColors',
          'baseClass': 'BaseActionColors',
          'isRequired': true,
          'doc': 'The colors of the actions.',
          'entryType': 'Color',
          'fields': <Object?>[
            <String, Object?>{
              'name': 'primary',
              'type': 'Color',
              'isRequired': true,
              'standard': <String, Object?>{
                'color': <String, Object?>{'light': '0xFFFA062B', 'dark': '0xFF0B0B0C'},
              },
            },
            <String, Object?>{
              'name': 'highlight',
              'type': 'Color',
              'standard': <String, Object?>{
                'token': 'colors.action.primary',
                'alpha': <String, Object?>{'token': 'spacing.small'},
              },
            },
          ],
        },
      ],
    },
    <String, Object?>{
      'name': 'spacing',
      'className': 'Spacing',
      'baseClass': 'BaseSpacing',
      'file': 'lib/src/common/theme/spacing.dart',
      'families': <String>['mobile', 'desktop', 'web'],
      'entryType': 'double',
      'unit': 'logicalPixels',
      'fields': <Object?>[
        <String, Object?>{
          'name': 'small',
          'type': 'double',
          'min': 0,
          'unit': 'logicalPixels',
          'standard': 12,
          'standards': <String, Object?>{'desktop': 8},
        },
        <String, Object?>{
          'name': 'isDense',
          'type': 'bool',
          'standards': <String, Object?>{'mobile': false, 'desktop': true, 'web': true},
        },
        <String, Object?>{
          'name': 'quick',
          'type': 'Duration',
          'standard': <String, Object?>{'milliseconds': 150},
        },
        <String, Object?>{
          'name': 'curve',
          'type': 'Object',
          'standard': <String, Object?>{
            'cubic': <Object?>[0.2, 0, 0, 1],
          },
        },
        <String, Object?>{
          'name': 'body',
          'type': 'Object',
          'standard': <String, Object?>{
            'font': <String, Object?>{'size': 16, 'weight': 400, 'lineHeight': 24, 'letterSpacing': -0.25},
          },
        },
        <String, Object?>{
          'name': 'card',
          'type': 'Object',
          'standard': <String, Object?>{
            'shadows': <Object?>[
              <String, Object?>{
                'color': <String, Object?>{'token': 'colors.action.primary'},
                'x': 1,
                'y': 2,
                'blur': 3,
                'spread': 4,
              },
            ],
          },
        },
        <String, Object?>{
          'name': 'page',
          'type': 'Object',
          'standard': <String, Object?>{
            'insets': <String, Object?>{'all': 16},
          },
        },
        <String, Object?>{
          'name': 'content',
          'type': 'Object',
          'standard': <String, Object?>{
            'insets': <String, Object?>{'left': 1, 'top': 2, 'right': 3, 'bottom': 4},
          },
        },
      ],
      'groups': <Object?>[
        <String, Object?>{'name': 'icon', 'className': 'IconSpaces', 'unit': 'logicalPixels', 'fields': <Object?>[]},
      ],
    },
  ],
  'values': <Object?>[
    <String, Object?>{
      'name': 'States',
      'kind': 'data',
      'typeParameters': <String>['T'],
      'file': 'src/widgets/style/context/states.dart',
      'fields': <Object?>[
        <String, Object?>{'name': 'normal', 'type': 'T', 'isRequired': true},
        <String, Object?>{'name': 'pressed', 'type': 'T?'},
      ],
    },
    <String, Object?>{
      'name': 'StrokeSides',
      'kind': 'data',
      'fields': <Object?>[
        <String, Object?>{'name': 'top', 'type': 'StrokeSide?'},
      ],
    },
    <String, Object?>{
      'name': 'StrokeSide',
      'kind': 'data',
      'fields': <Object?>[
        <String, Object?>{'name': 'width', 'type': 'double?', 'min': 0, 'unit': 'logicalPixels'},
        <String, Object?>{'name': 'style', 'type': 'StrokeStyle?'},
      ],
    },
    <String, Object?>{
      'name': 'Fill',
      'kind': 'sealed',
      'doc': 'A paint.',
      'variants': <Object?>[
        <String, Object?>{
          'name': 'ColorFill',
          'constructor': 'color',
          'doc': 'One color.',
          'fields': <Object?>[
            <String, Object?>{'name': 'color', 'type': 'Color', 'isRequired': true, 'isPositional': true},
          ],
        },
        <String, Object?>{
          'name': 'NoFill',
          'fields': <Object?>[],
          'rendering': <String, Object?>{'status': 'planned'},
          'renamedFrom': <String>['FiberNoFill'],
        },
      ],
    },
    <String, Object?>{'name': 'ShapePath', 'kind': 'extended'},
    <String, Object?>{'name': 'Color', 'kind': 'external', 'editor': 'color'},
    <String, Object?>{'name': 'MouseCursor', 'kind': 'external', 'editor': 'cursor'},
    <String, Object?>{'name': 'Widget', 'kind': 'external', 'editor': 'slot'},
    <String, Object?>{'name': 'VoidCallback', 'kind': 'external', 'editor': 'callback'},
    <String, Object?>{'name': 'Duration', 'kind': 'external', 'editor': 'duration'},
  ],
  'enums': <Object?>[
    <String, Object?>{
      'name': 'StrokeStyle',
      'origin': 'fiber',
      'doc': 'How a line is drawn.',
      'file': 'src/values/stroke/stroke_style.dart',
      'values': <Object?>[
        <String, Object?>{'name': 'solid', 'doc': 'One line.'},
        <String, Object?>{
          'name': 'dashed',
          'availability': <String, Object?>{'safari': 'fallback'},
          'fallback': <String, Object?>{'safari': 'Drawn solid.'},
        },
      ],
    },
    <String, Object?>{
      'name': 'BlendMode',
      'origin': 'external',
      'values': <Object?>[
        <String, Object?>{'name': 'srcOver'},
      ],
    },
  ],
  'app': <String, Object?>{
    'sections': <Object?>[
      <String, Object?>{
        'name': 'launch',
        'families': <String>['mobile', 'web'],
        'doc': 'What people see between the tap on the icon and the first screen.',
        'fields': <Object?>[
          <String, Object?>{
            'name': 'background',
            'type': 'ColorRef',
            'standard': <String, Object?>{
              'colorRef': <String, Object?>{'token': 'colors.action.primary'},
            },
            'appliedBy': <String>['cli'],
            'targets': <String>['ios.assets.launchBackground', 'android.theme.windowSplashScreenBackground'],
            'scope': 'app',
          },
          <String, Object?>{
            'name': 'icon',
            'type': 'ImageRef?',
            'families': <String>['mobile'],
            'availability': <String, Object?>{'ios': 'fallback'},
            'fallback': <String, Object?>{'ios': 'Shows the image of the launch screen.'},
            'minOs': <String, Object?>{'android': '31'},
            'appliedBy': <String>['cli'],
            'image': <String, Object?>{
              'minPixels': 1152,
              'sizes': <int>[288],
              'isOpaque': true,
              'formats': <String>['svg', 'png'],
              'aspectRatio': 1,
              'safeArea': <String, Object?>{'shape': 'circle', 'fraction': 0.6667},
            },
          },
          <String, Object?>{
            'name': 'handoff',
            'type': 'LaunchHandoff',
            'standard': <String, Object?>{'enum': 'LaunchHandoff.fade'},
            'appliedBy': <String>['app', 'services'],
          },
        ],
      },
      <String, Object?>{
        'name': 'window',
        'families': <String>['desktop'],
        'fields': <Object?>[],
        'renamedFrom': <String>['WindowFacet'],
      },
    ],
    'targets': <Object?>[
      <String, Object?>{
        'id': 'ios.assets.launchBackground',
        'platform': 'ios',
        'file': 'ios/Runner/Assets.xcassets/LaunchBackground.colorset/Contents.json',
        'kind': 'assetSet',
        'doc': 'The color behind the launch image, in light and dark mode.',
      },
      <String, Object?>{
        'id': 'android.theme.windowSplashScreenBackground',
        'platform': 'android',
        'file': 'android/app/src/main/res/values/styles.xml',
        'path': "resources/style[@name='LaunchTheme']/item[@name='windowSplashScreenBackground']",
        'kind': 'xmlElement',
      },
    ],
    'values': <Object?>[
      <String, Object?>{'name': 'ColorRef', 'kind': 'external', 'editor': 'color'},
      <String, Object?>{'name': 'ImageRef', 'kind': 'external', 'editor': 'asset'},
    ],
    'enums': <Object?>[
      <String, Object?>{
        'name': 'LaunchHandoff',
        'origin': 'fiber',
        'values': <Object?>[
          <String, Object?>{'name': 'none'},
          <String, Object?>{'name': 'fade'},
        ],
      },
    ],
  },
};
