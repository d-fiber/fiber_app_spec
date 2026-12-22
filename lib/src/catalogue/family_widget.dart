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
import 'package:fiber_app_spec/src/catalogue/catalogue_values.dart';
import 'package:fiber_app_spec/src/catalogue/catalogue_variant.dart';
import 'package:fiber_app_spec/src/catalogue/catalogue_widget.dart';
import 'package:fiber_app_spec/src/catalogue/editable_facet.dart';
import 'package:fiber_app_spec/src/catalogue/family_variant.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/platform_family.dart';
import 'package:fiber_app_spec/src/platforms/host_platform.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// What the file of a family sets for one generated widget: the facets the user can edit in fiber forge, the values
/// its raw widget takes by default, and its variants.
///
/// [editableFacets] is what the inspector of fiber forge shows when an element of the widget is selected, in that
/// order, and the values may set only those facets:
///
/// ```json
/// "Button": {
///   "doc": "The buttons of the app.",
///   "facets": [{"name": "spacing"}, {"name": "background", "group": "Fill"}, {"name": "foreground", "group": "Fill"}],
///   "variants": {
///     "primary": {"all": {"object": {"type": "ButtonStyle", "fields": {"spacing": ..., "background": ...}}}}
///   }
/// }
/// ```
///
/// ```dart
/// final button = FamilyCatalogue.parse(File('mobile.json').readAsStringSync()).widgets['Button']!;
/// button.editableFacets.map((facet) => facet.name); // (spacing, background, foreground)
/// button.valuesOf(variant: 'primary', platform: HostPlatform.ios); // ObjectStandard(ButtonStyle ...)
/// ```
final class FamilyWidget with Parity {
  /// What the widget is for, written as the doc of the generated class.
  final String doc;

  /// The doc of the constructor without a name, when the widget has one.
  final String constructorDoc;

  /// The facets the user can edit, in the order the inspector shows them.
  final List<EditableFacet> editableFacets;

  /// The values the raw widget takes when a screen gives none, such as the color of a text.
  final CatalogueValues defaults;

  /// The variants, in the order their constructors are written.
  final Map<String, FamilyVariant> variants;

  /// A widget with [variants].
  const FamilyWidget({
    this.doc = '',
    this.constructorDoc = '',
    this.editableFacets = const <EditableFacet>[],
    this.defaults = const CatalogueValues(),
    this.variants = const <String, FamilyVariant>{},
  });

  /// Reads a widget from the JSON of the file of a family.
  @internal
  factory FamilyWidget.read(JsonReader json) {
    final defaults = json.optionalObject('defaults');
    final variants = json.optionalObject('variants');
    return FamilyWidget(
      doc: json.optionalString('doc') ?? '',
      constructorDoc: json.optionalString('constructorDoc') ?? '',
      editableFacets: json.objects('facets', EditableFacet.read),
      defaults: defaults == null ? const CatalogueValues() : CatalogueValues.read(defaults),
      variants: <String, FamilyVariant>{
        if (variants != null)
          for (final name in variants.keys) name: FamilyVariant.read(variants.object(name)),
      },
    );
  }

  /// The names of [editableFacets], in their order, such as `spacing` and `track.shape`.
  List<String> get facetNames => <String>[for (final facet in editableFacets) facet.name];

  /// The values of the variant [variant] on [platform], a platform of the family of the file: those of the variants
  /// it extends first, each with its values for every platform, then those for [platform]; null when neither it nor
  /// a variant it extends gives values, or when it extends itself.
  ObjectStandard? valuesOf({required String variant, required HostPlatform platform}) =>
      toCatalogueWidget(platform.family).valuesOf(variant: variant, platform: platform);

  /// The values the raw widget takes by default on [platform], a platform of the family of the file, or null when the
  /// file gives none.
  ObjectStandard? defaultsOf(HostPlatform platform) => defaults.valuesOf(platform);

  /// The widget as a catalogue of every family holds it, with its values under [family].
  CatalogueWidget toCatalogueWidget(PlatformFamily family) => CatalogueWidget(
    doc: doc,
    constructorDoc: constructorDoc,
    defaults: <PlatformFamily, CatalogueValues>{if (!defaults.isEmpty) family: defaults},
    variants: <String, CatalogueVariant>{
      for (final MapEntry(key: name, value: variant) in variants.entries)
        name: CatalogueVariant(
          doc: variant.doc,
          extendsVariant: variant.extendsVariant,
          families: <PlatformFamily, CatalogueValues>{if (!variant.values.isEmpty) family: variant.values},
        ),
    },
    editableFacets: <PlatformFamily, List<EditableFacet>>{if (editableFacets.isNotEmpty) family: editableFacets},
  );

  /// The widget as the JSON of the file of a family writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    if (doc.isNotEmpty) 'doc': doc,
    if (constructorDoc.isNotEmpty) 'constructorDoc': constructorDoc,
    if (editableFacets.isNotEmpty) 'facets': <Map<String, Object?>>[for (final facet in editableFacets) facet.toJson()],
    if (!defaults.isEmpty) 'defaults': defaults.toJson(),
    if (variants.isNotEmpty)
      'variants': <String, Object?>{for (final MapEntry(:key, :value) in variants.entries) key: value.toJson()},
  };

  @override
  void props(ParityProps props) => props
    ..value('doc', doc)
    ..value('constructorDoc', constructorDoc)
    ..value('editableFacets', editableFacets)
    ..value('defaults', defaults)
    ..value('variants', variants);
}
