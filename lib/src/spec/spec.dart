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

import 'package:fiber_app_spec/src/app/app_spec.dart';
import 'package:fiber_app_spec/src/data/spec_json.g.dart';
import 'package:fiber_app_spec/src/format/errors/spec_error_code.dart';
import 'package:fiber_app_spec/src/format/errors/spec_format_exception.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/platforms/host_platform.dart';
import 'package:fiber_app_spec/src/platforms/platform_family.dart';
import 'package:fiber_app_spec/src/platforms/platform_spec.dart';
import 'package:fiber_app_spec/src/spec/checking/spec_checker.dart';
import 'package:fiber_app_spec/src/spec/problems/spec_problem.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:fiber_app_spec/src/standards/token_resolver.dart';
import 'package:fiber_app_spec/src/theme/theme_part_spec.dart';
import 'package:fiber_app_spec/src/theme/token_class.dart';
import 'package:fiber_app_spec/src/values/enums/enum_spec.dart';
import 'package:fiber_app_spec/src/values/value_spec.dart';
import 'package:fiber_app_spec/src/widgets/components/component_spec.dart';
import 'package:fiber_app_spec/src/widgets/facets/facet_spec.dart';
import 'package:fiber_app_spec/src/widgets/facets/states_spec.dart';
import 'package:fiber_app_spec/src/widgets/styles/style_spec.dart';
import 'package:fiber_app_spec/src/widgets/widget_spec.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';
import 'package:pub_semver/pub_semver.dart';

/// The description of the Fiber widgets, their facets, the values and enums those take, and the parts of a theme.
///
/// [Spec.current] is the description this version of the package ships, the one fiber_app, Fiber Forge and the Fiber
/// CLI read so that they agree on every parameter:
///
/// ```dart
/// final spec = Spec.current;
/// for (final facet in spec.facets) {
///   print('${facet.name}: ${facet.fields.length} fields');
/// }
/// spec.isCompatibleWith('2.1.0'); // whether an app on fiber_app 2.1.0 has every field described here
/// ```
final class Spec with Parity {
  /// The version of the format this package reads and writes.
  static const int formatVersion = 1;

  /// The description this version of the package ships, read once, the first time it is used.
  static final Spec current = Spec.parse(specJson);

  /// The version of fiber_app this description was checked against, such as `2.0.0`.
  final String fiberApp;

  /// The states a value of `States` is given for.
  final StatesSpec states;

  /// Every facet, in the order of `FacetKind`.
  final List<FacetSpec> facets;

  /// Every style.
  final List<StyleSpec> styles;

  /// Every widget.
  final List<WidgetSpec> widgets;

  /// Every part of the theme of an app.
  final List<ThemePartSpec> themeParts;

  /// Every type a field takes that is not an enum.
  final List<ValueSpec> values;

  /// Every enum a field takes.
  final List<EnumSpec> enums;

  /// Every component built from the widgets, with the tree of nodes it draws.
  final List<ComponentSpec> components;

  /// The platforms an app targets, with the oldest version of each.
  final List<PlatformSpec> platforms;

  /// The settings of the shell of an app: its icon, its launch screen and the other settings that are not a widget.
  final AppSpec app;

  /// A description of fiber_app [fiberApp].
  const Spec({
    required this.fiberApp,
    required this.states,
    this.facets = const <FacetSpec>[],
    this.styles = const <StyleSpec>[],
    this.widgets = const <WidgetSpec>[],
    this.components = const <ComponentSpec>[],
    this.themeParts = const <ThemePartSpec>[],
    this.values = const <ValueSpec>[],
    this.enums = const <EnumSpec>[],
    this.platforms = const <PlatformSpec>[],
    this.app = const AppSpec(),
  });

  /// The description read from [json], the decoded JSON of a description.
  ///
  /// Throws a [SpecFormatException] that names the path of the fault when [json] does not follow the format.
  factory Spec.fromJson(Object? json) {
    final reader = JsonReader.root(json);
    final version = reader.integer('formatVersion');
    if (version != formatVersion) {
      throw SpecFormatException(
        code: SpecErrorCode.unsupportedFormat,
        path: reader.pathOf('formatVersion'),
        message: 'this package reads version $formatVersion of the format, not $version.',
      );
    }
    return Spec(
      fiberApp: reader.string('fiberApp'),
      states: StatesSpec.read(reader.object('states')),
      facets: reader.objects('facets', FacetSpec.read),
      styles: reader.objects('styles', StyleSpec.read),
      widgets: reader.objects('widgets', WidgetSpec.read),
      components: reader.objects('components', ComponentSpec.read),
      themeParts: reader.objects('themeParts', ThemePartSpec.read),
      values: reader.objects('values', ValueSpec.read),
      enums: reader.objects('enums', EnumSpec.read),
      platforms: <PlatformSpec>[...reader.objects('platforms', PlatformSpec.read).nonNulls],
      app: switch (reader.optionalObject('app')) {
        final JsonReader app => AppSpec.read(app),
        null => const AppSpec(),
      },
    );
  }

  /// The description written as [text], the JSON of a description.
  ///
  /// Throws a [SpecFormatException] when [text] is not JSON, or does not follow the format.
  factory Spec.parse(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException catch (error) {
      throw SpecFormatException(code: SpecErrorCode.wrongType, path: r'$', message: 'not JSON: ${error.message}.');
    }
    return Spec.fromJson(json);
  }

  /// Every thing that does not hold together, such as a type nobody declares or a style that names an unknown
  /// facet; empty for the description [current] gives.
  List<SpecProblem> get problems => checker.check();

  /// The checker of this description, which also checks the values a catalogue writes against it.
  @internal
  SpecChecker get checker => SpecChecker(
    facets: facets,
    styles: styles,
    widgets: widgets,
    components: components,
    themeParts: themeParts,
    values: <ValueSpec>[...values, ...app.values],
    enums: <EnumSpec>[...enums, ...app.enums],
    app: app,
    states: <String>[...states.inLayer, ...states.layers],
  );

  /// Whether an app whose lock file holds fiber_app [fiberAppVersion] has everything this description names.
  ///
  /// It does when its version has the same major as [fiberApp] and is not older: a newer minor only adds. Throws a
  /// [FormatException] when [fiberAppVersion] is not a version.
  bool isCompatibleWith(String fiberAppVersion) {
    final described = Version.parse(fiberApp);
    final used = Version.parse(fiberAppVersion);
    return used.major == described.major && used >= described;
  }

  /// The facet named [name], such as `border`, or null when there is none.
  FacetSpec? facetNamed(String name) => facets.where((facet) => facet.name == name).firstOrNull;

  /// The style named [name], such as `SurfaceStyle`, or null when there is none.
  StyleSpec? styleNamed(String name) => styles.where((style) => style.name == name).firstOrNull;

  /// The widget named [name], such as `Pressable`, or null when there is none.
  WidgetSpec? widgetNamed(String name) => widgets.where((widget) => widget.name == name).firstOrNull;

  /// The platform [platform] as an app targets it, or null when the description does not list it.
  PlatformSpec? platformNamed(HostPlatform platform) =>
      platforms.where((spec) => spec.platform == platform).firstOrNull;

  /// The component named [name], such as `TaskRow`, or null when there is none.
  ComponentSpec? componentNamed(String name) => components.where((component) => component.name == name).firstOrNull;

  /// The part of the theme held by the field [name] of `Theme`, such as `spacing`, or null when there is none.
  ThemePartSpec? themePartNamed(String name) => themeParts.where((part) => part.name == name).firstOrNull;

  /// The class the app writes that holds the token of the theme at [path], such as `ShadowColors` for
  /// `colors.shadow.primary`, or null when no part holds it; a [TokenResolver] for [StandardValue.dartSource].
  String? tokenClassOf(String path) => tokenClassIn(themeParts, path);

  /// The value named [name], such as `StrokeSide`, or null when there is none.
  ValueSpec? valueNamed(String name) => values.where((value) => value.name == name).firstOrNull;

  /// The enum named [name], such as `StrokeStyle`, or null when there is none.
  EnumSpec? enumNamed(String name) => enums.where((value) => value.name == name).firstOrNull;

  /// The facets [widget] takes through its style, in the order of the style; empty when its style is unknown.
  List<FacetSpec> facetsOf(WidgetSpec widget) => <FacetSpec>[
    for (final name in styleNamed(widget.style ?? '')?.facets ?? const <String>[]) ?facetNamed(name),
  ];

  /// The facets [widget] takes that are written for [family], such as no `pointer` on mobile.
  List<FacetSpec> facetsFor(WidgetSpec widget, PlatformFamily family) => <FacetSpec>[
    for (final facet in facetsOf(widget))
      if (facet.isWrittenFor(family) && widget.families.contains(family)) facet,
  ];

  /// The description as JSON, ready for `jsonEncode`.
  Map<String, Object?> toJson() => <String, Object?>{
    'formatVersion': formatVersion,
    'fiberApp': fiberApp,
    if (platforms.isNotEmpty) 'platforms': <Map<String, Object?>>[for (final platform in platforms) platform.toJson()],
    'states': states.toJson(),
    'facets': <Map<String, Object?>>[for (final facet in facets) facet.toJson()],
    'styles': <Map<String, Object?>>[for (final style in styles) style.toJson()],
    'widgets': <Map<String, Object?>>[for (final widget in widgets) widget.toJson()],
    if (components.isNotEmpty)
      'components': <Map<String, Object?>>[for (final component in components) component.toJson()],
    'themeParts': <Map<String, Object?>>[for (final part in themeParts) part.toJson()],
    'values': <Map<String, Object?>>[for (final value in values) value.toJson()],
    'enums': <Map<String, Object?>>[for (final value in enums) value.toJson()],
    if (!app.isEmpty) 'app': app.toJson(),
  };

  /// The description as JSON text, two spaces per level, as the file of the package is written.
  String toJsonText() => '${const JsonEncoder.withIndent('  ').convert(toJson())}\n';

  @override
  void props(ParityProps props) => props
    ..value(name: 'fiberApp', value: fiberApp)
    ..value(name: 'states', value: states)
    ..value(name: 'facets', value: facets)
    ..value(name: 'styles', value: styles)
    ..value(name: 'widgets', value: widgets)
    ..value(name: 'components', value: components)
    ..value(name: 'platforms', value: platforms)
    ..value(name: 'app', value: app)
    ..value(name: 'themeParts', value: themeParts)
    ..value(name: 'values', value: values)
    ..value(name: 'enums', value: enums);
}
