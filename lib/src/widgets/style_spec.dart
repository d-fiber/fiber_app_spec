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

import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/widgets/part_spec.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// One style: the facets a widget takes, and the parts it is made of when it is composed.
///
/// ```dart
/// final surface = Spec.current.styleNamed('SurfaceStyle')!;
/// surface.facets.contains('border'); // true
/// surface.isComposed; // false
/// ```
final class StyleSpec with Parity {
  /// The class of the style, such as `SurfaceStyle`.
  final String name;

  /// What the style is for, in a sentence.
  final String doc;

  /// The file of fiber_app that declares it, from `lib/`.
  final String file;

  /// The names of the facets the style takes, in the order of its mixins.
  final List<String> facets;

  /// The parts of a composed style, empty for a style of one piece.
  final List<PartSpec> parts;

  /// The names the entry had before, the latest last, such as `FiberBorderFacet`, so that a document written with
  /// an older name can be read.
  final List<String> renamedFrom;

  /// Why the entry is deprecated and what replaces it, or null when it is not.
  final String? deprecated;

  /// The style [name] with [facets].
  const StyleSpec({
    required this.name,
    required this.facets,
    this.parts = const <PartSpec>[],
    this.doc = '',
    this.file = '',
    this.renamedFrom = const <String>[],
    this.deprecated,
  });

  /// Reads a style from the JSON of a description.
  @internal
  factory StyleSpec.read(JsonReader json) => StyleSpec(
    name: json.string('name'),
    doc: json.optionalString('doc') ?? '',
    file: json.optionalString('file') ?? '',
    facets: json.strings('facets'),
    parts: json.objects('parts', PartSpec.read),
    renamedFrom: json.strings('renamedFrom'),
    deprecated: json.optionalString('deprecated'),
  );

  /// Whether the style is made of parts.
  bool get isComposed => parts.isNotEmpty;

  /// The style as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    if (doc.isNotEmpty) 'doc': doc,
    if (file.isNotEmpty) 'file': file,
    'facets': facets,
    if (parts.isNotEmpty) 'parts': <Map<String, Object?>>[for (final part in parts) part.toJson()],
    if (renamedFrom.isNotEmpty) 'renamedFrom': renamedFrom,
    if (deprecated case final value?) 'deprecated': value,
  };

  @override
  void props(ParityProps props) => props
    ..value('name', name)
    ..value('doc', doc)
    ..value('file', file)
    ..value('facets', facets)
    ..value('parts', parts)
    ..value('renamedFrom', renamedFrom)
    ..value('deprecated', deprecated);
}
