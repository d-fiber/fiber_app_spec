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

import 'package:fiber_app_spec/src/catalogue/catalogue_checker.dart';
import 'package:fiber_app_spec/src/catalogue/catalogue_theme_part.dart';
import 'package:fiber_app_spec/src/catalogue/catalogue_widget.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/format/spec_error_code.dart';
import 'package:fiber_app_spec/src/format/spec_format_exception.dart';
import 'package:fiber_app_spec/src/spec/spec.dart';
import 'package:fiber_app_spec/src/spec/spec_problem.dart';
import 'package:fiber_parity/fiber_parity.dart';

/// The widget catalogue: what a new app starts with, the values of its theme and the looks of its generated
/// widgets, by family of devices and by platform.
///
/// The description of fiber_app says what can be set; the catalogue says what is set. The Fiber CLI ships one and
/// copies it into the design of a new project, `<name>.forge`, the file fiber forge writes the theme and the widgets
/// of the app from:
///
/// ```dart
/// final catalogue = Catalogue.parse(File('catalogue.json').readAsStringSync());
/// print(catalogue.problemsAgainst(Spec.current)); // []
/// catalogue.theme['spacing']!.valueOf('small', PlatformFamily.mobile); // NumberStandard(8)
/// ```
final class Catalogue with Parity {
  /// The version of the catalogue, a date and a number, such as `2026.12.1`, written in the header of each file
  /// generated from it.
  final String version;

  /// The values of the parts of the theme, by the name of their part, such as `colors`.
  final Map<String, CatalogueThemePart> theme;

  /// The generated widgets, by their name, such as `Button`, in the order their files are written.
  final Map<String, CatalogueWidget> widgets;

  /// A catalogue of [version].
  const Catalogue({
    required this.version,
    this.theme = const <String, CatalogueThemePart>{},
    this.widgets = const <String, CatalogueWidget>{},
  });

  /// Reads a catalogue from its decoded JSON.
  ///
  /// Throws a [SpecFormatException] naming the path of the first value that does not fit the format.
  factory Catalogue.fromJson(Object? json) {
    final reader = JsonReader.root(json);
    final version = reader.string('version');
    if (!RegExp(r'^[0-9]{4}\.[0-9]{1,2}\.[0-9]+$').hasMatch(version)) {
      throw SpecFormatException(
        code: SpecErrorCode.wrongType,
        path: reader.pathOf('version'),
        message: 'expected a year, a month and a number, such as "2026.12.1".',
      );
    }
    final theme = reader.optionalObject('theme');
    final widgets = reader.optionalObject('widgets');
    return Catalogue(
      version: version,
      theme: <String, CatalogueThemePart>{
        if (theme != null)
          for (final name in theme.keys) name: CatalogueThemePart.read(theme.object(name)),
      },
      widgets: <String, CatalogueWidget>{
        if (widgets != null)
          for (final name in widgets.keys) name: CatalogueWidget.read(widgets.object(name)),
      },
    );
  }

  /// Reads a catalogue from its JSON text.
  ///
  /// Throws a [SpecFormatException] when the text is not JSON or does not fit the format.
  factory Catalogue.parse(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException catch (error) {
      throw SpecFormatException(code: SpecErrorCode.wrongType, path: r'$', message: 'not JSON: ${error.message}.');
    }
    return Catalogue.fromJson(json);
  }

  /// Every value that does not fit [spec], such as a token the theme does not have, a field a style does not take
  /// or a duration written by hand; empty when the catalogue holds together.
  List<SpecProblem> problemsAgainst(Spec spec) => CatalogueChecker(spec, this).check();

  /// The catalogue as JSON, ready for `jsonEncode`.
  Map<String, Object?> toJson() => <String, Object?>{
    'version': version,
    if (theme.isNotEmpty)
      'theme': <String, Object?>{for (final MapEntry(:key, :value) in theme.entries) key: value.toJson()},
    if (widgets.isNotEmpty)
      'widgets': <String, Object?>{for (final MapEntry(:key, :value) in widgets.entries) key: value.toJson()},
  };

  /// The catalogue as the JSON text of its file, two spaces deep, ending with a line break.
  String toJsonText() => '${const JsonEncoder.withIndent('  ').convert(toJson())}\n';

  @override
  void props(ParityProps props) => props
    ..value('version', version)
    ..value('theme', theme)
    ..value('widgets', widgets);
}
