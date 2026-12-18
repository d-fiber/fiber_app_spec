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

import 'dart:io';

/// Writes, in a new folder, a small checkout of fiber_app with one of each thing the check reads, and gives its root.
String writeFakeFiberApp() {
  final root = Directory.systemTemp.createTempSync('fake_fiber_app').path;
  void write(String path, String content) {
    File('$root/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  write('pubspec.yaml', 'name: fiber_app\nversion: 2.0.0\n');
  write('lib/fiber_app.dart', "export 'src/style/facet_kind.dart';\n");
  write('lib/src/style/facet_kind.g.dart', 'enum Generated { one }\n');
  write('lib/src/style/facet_kind.dart', '''
/// The kinds of facets.
enum FacetKind {
  /// The border.
  border('border', fields: <String>['width', 'style', 'fill']),

  /// The pointer.
  pointer('pointer', families: <PlatformFamily>[PlatformFamily.desktop, PlatformFamily.web], fields: <String>['cursor']),

  /// A kind that names itself wrongly.
  wrong('other', families: PlatformFamily.values, fields: <String>['missing']),

  /// A kind without mixin.
  lonely('lonely');

  const FacetKind(this.name, {this.families = PlatformFamily.values, this.fields = const <String>[]});
}
''');
  write('lib/src/style/style_state.dart', '''
enum StyleState {
  disabled,
  pressed,
  error,
  selected;

  static const List<StyleState> layerOrder = <StyleState>[error, StyleState.selected];
}
''');
  write('lib/src/border/has_border.dart', '''
@FacetMixin(FacetKind.border)
base mixin HasBorder on Style {
  BorderFacet? get border;
}

@FacetMixin(FacetKind.pointer)
base mixin HasPointer on Style {
  PointerFacet? get pointer;
}

@FacetMixin(FacetKind.wrong)
base mixin HasWrong on Style {
  WrongFacet? get wrong;
}

@Deprecated('x')
base mixin Plain on Style {}
''');
  write('lib/src/border/border_facet.dart', '''
/// The border of a widget.
///
/// More about it.
final class BorderFacet with Parity {
  /// The width of the line.
  final double? width;

  /// How the line is drawn.
  final StrokeStyle? style;

  final Fill? fill;

  static const BorderFacet none = BorderFacet();

  const BorderFacet({this.width = 1, this.style = StrokeStyle.solid, this.fill});
}

final class PointerFacet {
  final States<MouseCursor>? cursor;

  const PointerFacet({this.cursor});
}

final class WrongFacet {
  final bool? isOn;

  const WrongFacet({this.isOn});
}
''');
  write('lib/src/surface/surface_style.dart', '''
/// The style of a surface.
final class SurfaceStyle extends Style with HasBorder, HasPointer, Plain {
  const SurfaceStyle();
}

abstract base class BaseStyle extends Style {}

final class NotAStyle extends Object {}
''');
  write('lib/src/values/values.dart', '''
/// How a line is drawn.
enum StrokeStyle {
  /// One line.
  solid,
  dashed,
}

/// A value per state.
final class States<T> {
  final T normal;
  final T? pressed;

  const States({required this.normal, this.pressed});
}

/// A paint.
sealed class Fill {
  const Fill();

  const factory Fill.color(Color color, {String label, ShapePath? path, Labels labels, Twice twice}) = ColorFill;

  const factory Fill.none() = NoFill;
}

/// One color.
final class ColorFill extends Fill {
  final Color color;
  final String label;
  final ShapePath? path;
  final Labels labels;
  final Twice twice;

  const ColorFill(this.color, {this.label = 'paint', this.path, this.labels = const Labels(), this.twice = Twice.a});
}

final class NoFill extends Fill {
  const NoFill();
}

final class GradientFill extends Fill {
  final List<double> stops;
  final int count;
  final bool isOn;
  final Untyped untyped;

  GradientFill({this.stops = const <double>[], this.count = 2, this.isOn = true, this.untyped = Untyped.x});
}

abstract class ShapePath {}

final class Labels {
  final String first;
  final dynamic _hidden = 0;
  static const int count = 1;
}
''');
  write('lib/src/values/twice_a.dart', 'enum Twice { a }\n');
  write('lib/src/values/twice_b.dart', 'enum Twice { b }\n');
  write('lib/src/values/untyped.dart', 'typedef Untyped = int;\n');
  write('lib/src/surface/surface.dart', '''
/// The one engine that draws a surface.
final class Surface extends StatelessWidget {
  /// The content.
  final Widget child;

  /// Called on a tap.
  final VoidCallback? onTap;

  final SurfaceStyle? style;

  const Surface({super.key, required this.child, this.onTap, this.style, untyped});
}
''');
  write('lib/src/interaction/raw_pressable.dart', '''
/// A surface that answers a tap.
final class RawPressable extends StatelessWidget {
  const RawPressable();
}
''');
  write('lib/src/tooling/themed_widgets.dart', r'''
const List<WidgetParameter> _common = <WidgetParameter>[
  WidgetParameter(name: 'child', type: 'Widget', isRequired: true, docs: 'The content.\n\nMore.'),
];

const StyledWidget pressable = StyledWidget(
  name: 'Pressable',
  fiberWidget: 'RawPressable',
  part: 'BaseSurfaces',
  style: 'SurfaceStyle',
  widgetGetter: 'pressable',
  reservedGetters: <String>['bounceable'],
  positional: WidgetParameter(name: 'label', type: 'String', docs: 'The label.', isRequired: true),
  parameters: <WidgetParameter>[
    ..._common,
    WidgetParameter(name: 'isEnabled', type: 'bool', docs: 'Whether it answers.', flagDefault: 'true'),
    WidgetParameter(name: 'mode', type: 'StrokeStyle', docs: '', flagDefault: 'StrokeStyle.solid'),
    unknownParameter,
  ],
);

const int notAWidget = 1;

final other = Other(name: 'Pressable');
''');
  write('lib/src/theme/base_colors.dart', '''
abstract base class BaseColors {
  const BaseColors();

  BaseActionColors get action;

  bool get isDark => false;
}

abstract base class BaseActionColors extends BaseTint {
  Color get primary;

  Color get secondary => primary;

  static Color get none => primary;
}

abstract base class BaseTint {
  Color get tint;

  Color get shade => tint;
}

abstract base class BaseSurfaces {
  SurfaceStyle get pressable => const SurfaceStyle();

  SurfaceStyle get bounceable {
    return const SurfaceStyle();
  }
}
''');
  return root;
}
