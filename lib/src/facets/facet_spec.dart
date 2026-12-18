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

import 'package:fiber_app_spec/src/fields/field_spec.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/platform_family.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// One facet: an aspect of a widget the app sets, such as its border or its feedback, with each of its fields.
///
/// A style takes a facet through its mixin, such as `HasBorder`, and a generated widget takes it as a parameter named
/// [name], written only for its [families]:
///
/// ```dart
/// final pointer = Spec.current.facetNamed('pointer')!;
/// pointer.className; // 'PointerFacet'
/// pointer.families; // [PlatformFamily.desktop, PlatformFamily.web]
/// ```
final class FacetSpec with Parity {
  /// The name of the facet, which is also the name of its parameter and of its field in a style, such as `border`.
  final String name;

  /// The class that holds the facet, such as `BorderFacet`.
  final String className;

  /// The mixin a style takes the facet through, such as `HasBorder`.
  final String mixin;

  /// The families of devices the facet is written for.
  final List<PlatformFamily> families;

  /// What the facet is about, in a sentence.
  final String doc;

  /// The file of fiber_app that declares the class, from `lib/`, such as `src/widgets/box/border/border_facet.dart`.
  final String file;

  /// The fields of the facet, in the order of its constructor.
  final List<FieldSpec> fields;

  /// The names the entry had before, the latest last, such as `FiberBorderFacet`, so that a document written with
  /// an older name can be read.
  final List<String> renamedFrom;

  /// Why the entry is deprecated and what replaces it, or null when it is not.
  final String? deprecated;

  /// The facet [name].
  const FacetSpec({
    required this.name,
    required this.className,
    required this.mixin,
    required this.families,
    required this.fields,
    this.doc = '',
    this.file = '',
    this.renamedFrom = const <String>[],
    this.deprecated,
  });

  /// Reads a facet from the JSON of a description.
  @internal
  factory FacetSpec.read(JsonReader json) => FacetSpec(
    name: json.string('name'),
    className: json.string('className'),
    mixin: json.string('mixin'),
    families: json.optionalEnums('families', PlatformFamily.values) ?? (throw json.missing('families')),
    doc: json.optionalString('doc') ?? '',
    file: json.optionalString('file') ?? '',
    fields: json.objects('fields', FieldSpec.read),
    renamedFrom: json.strings('renamedFrom'),
    deprecated: json.optionalString('deprecated'),
  );

  /// Whether the facet is written for [family].
  bool isWrittenFor(PlatformFamily family) => families.contains(family);

  /// The field named [name], or null when the facet has none.
  FieldSpec? fieldNamed(String name) => fieldIn(fields, name);

  /// The facet as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'className': className,
    'mixin': mixin,
    'families': <String>[for (final family in families) family.name],
    if (doc.isNotEmpty) 'doc': doc,
    if (file.isNotEmpty) 'file': file,
    'fields': <Map<String, Object?>>[for (final field in fields) field.toJson()],
    if (renamedFrom.isNotEmpty) 'renamedFrom': renamedFrom,
    if (deprecated case final value?) 'deprecated': value,
  };

  @override
  void props(ParityProps props) => props
    ..value('name', name)
    ..value('className', className)
    ..value('mixin', mixin)
    ..value('families', families)
    ..value('doc', doc)
    ..value('file', file)
    ..value('fields', fields)
    ..value('renamedFrom', renamedFrom)
    ..value('deprecated', deprecated);
}
