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
import 'package:fiber_app_spec/src/catalogue/json/catalogue_json.dart';
import 'package:fiber_app_spec/src/catalogue/widgets/editable_facet.dart';
import 'package:fiber_app_spec/src/catalogue/widgets/family_variant.dart';
import 'package:fiber_app_spec/src/catalogue/widgets/standard_merge.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/platforms/host_platform.dart';
import 'package:fiber_app_spec/src/platforms/platform_family.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// What the catalogue of a family sets for one generated widget: the facets the user can edit in fiber forge, the
/// values its raw widget takes by default, and its variants.
///
/// [editableFacets] is what the inspector of fiber forge shows when an element of the widget is selected, in that
/// order, and the values may set only those facets. The variants of a widget with a style, such as `Button`, are
/// objects of its style; those of a widget without one, such as `Spinner`, and the [defaults], are objects of its raw
/// widget, field by parameter. Each value is written for every platform of the family:
///
/// ```json
/// "Button": {
///   "doc": "The buttons of the app.",
///   "facets": [{"name": "spacing"}, {"name": "background", "group": "Fill"}, {"name": "foreground", "group": "Fill"}],
///   "variants": {
///     "primary": {"object": {"type": "ButtonStyle", "fields": {"spacing": ..., "background": ...}}}
///   }
/// }
/// ```
///
/// ```dart
/// final mobile = FamilyCatalogue.parse(mobileText);
/// final button = mobile.resolvedFor(HostPlatform.ios).widgets['Button']!;
/// button.editableFacets.map((facet) => facet.name); // (spacing, background, foreground)
/// button.valuesOf('primary')!.dartSource(tokens: Spec.current.tokenClassOf, isThemeStatic: true); // 'ButtonStyle(...)'
/// ```
final class FamilyWidget with Parity {
  /// What the widget is for, written as the doc of the generated class.
  final String doc;

  /// The doc of the constructor without a name, when the widget has one.
  final String constructorDoc;

  /// The facets the user can edit, in the order the inspector shows them.
  final List<EditableFacet> editableFacets;

  /// The values the raw widget takes when a screen gives none, such as the color of a text, or null when the catalogue
  /// gives none.
  final ObjectStandard? defaults;

  /// The variants, in the order their constructors are written.
  final Map<String, FamilyVariant> variants;

  /// A widget with [variants].
  const FamilyWidget({
    this.doc = '',
    this.constructorDoc = '',
    this.editableFacets = const <EditableFacet>[],
    this.defaults,
    this.variants = const <String, FamilyVariant>{},
  });

  /// Reads a widget from the JSON of the catalogue of a family.
  @internal
  factory FamilyWidget.read(JsonReader json) {
    final defaults = json.optionalObject('defaults');
    final variants = json.optionalObject('variants');
    return FamilyWidget(
      doc: json.optionalString('doc') ?? '',
      constructorDoc: json.optionalString('constructorDoc') ?? '',
      editableFacets: json.objects(key: 'facets', read: EditableFacet.read),
      defaults: defaults == null ? null : readCatalogueObject(json: defaults),
      variants: <String, FamilyVariant>{
        if (variants != null)
          for (final name in variants.keys) name: FamilyVariant.read(variants.object(name)),
      },
    );
  }

  /// The names of [editableFacets], in their order, such as `spacing` and `track.shape`.
  List<String> get facetNames => editableFacets.map((facet) => facet.name).toList();

  /// The values of the variant [variant]: those of the variants it extends first, then its own, field by field; null
  /// when neither it nor a variant it extends gives values, or when it extends itself.
  ///
  /// Each value is written per platform in the catalogue of a family: read the widget of
  /// `FamilyCatalogue.resolvedFor` to get the values of one platform.
  ObjectStandard? valuesOf(String variant) => isCircular(variant) ? null : _valuesOf(variant);

  /// The widget as [platform] takes it: each value of [defaults] and of its variants the one of [platform].
  ///
  /// Throws a [StateError] when a value gives nothing for [platform].
  FamilyWidget resolvedFor(HostPlatform platform) => FamilyWidget(
    doc: doc,
    constructorDoc: constructorDoc,
    editableFacets: editableFacets,
    defaults: defaults?.resolvedFor(platform),
    variants: <String, FamilyVariant>{
      for (final MapEntry(:key, :value) in variants.entries) key: value.resolvedFor(platform),
    },
  );

  /// The widget with each value of [defaults] and of its variants written for every platform of [family], as
  /// [StandardValue.wrappedFor] writes it.
  FamilyWidget wrappedFor(PlatformFamily family) => FamilyWidget(
    doc: doc,
    constructorDoc: constructorDoc,
    editableFacets: editableFacets,
    defaults: defaults?.wrappedFor(family),
    variants: <String, FamilyVariant>{
      for (final MapEntry(:key, :value) in variants.entries) key: value.wrappedFor(family),
    },
  );

  /// The variants [variant] extends, nearest first, stopping before one that comes back.
  List<String> ancestorsOf(String variant) {
    final ancestors = <String>[];
    var parent = variants[variant]?.extendsVariant;
    while (parent != null && parent != variant && !ancestors.contains(parent)) {
      ancestors.add(parent);
      parent = variants[parent]?.extendsVariant;
    }
    return ancestors;
  }

  /// Whether [variant] comes back to a variant it already extends, such as one that extends itself.
  bool isCircular(String variant) {
    final ancestors = ancestorsOf(variant);
    final last = ancestors.isEmpty ? variant : ancestors.last;
    final next = variants[last]?.extendsVariant;
    return next != null && (next == variant || ancestors.contains(next));
  }

  ObjectStandard? _valuesOf(String name) {
    final variant = variants[name];
    if (variant == null) return null;
    final parent = variant.extendsVariant;
    final inherited = parent == null ? null : _valuesOf(parent);
    return mergeObjects(base: inherited, over: variant.values);
  }

  /// The widget as the JSON of the catalogue of a family writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    if (doc.isNotEmpty) 'doc': doc,
    if (constructorDoc.isNotEmpty) 'constructorDoc': constructorDoc,
    if (editableFacets.isNotEmpty) 'facets': editableFacets.map((facet) => facet.toJson()).toList(),
    if (defaults case final value?) 'defaults': value.toJson(),
    if (variants.isNotEmpty)
      'variants': <String, Object?>{for (final MapEntry(:key, :value) in variants.entries) key: value.toJson()},
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'doc', value: doc)
    ..value(name: 'constructorDoc', value: constructorDoc)
    ..value(name: 'editableFacets', value: editableFacets)
    ..value(name: 'defaults', value: defaults)
    ..value(name: 'variants', value: variants);
}
