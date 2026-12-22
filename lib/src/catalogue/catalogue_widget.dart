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
import 'package:fiber_app_spec/src/catalogue/catalogue_families.dart';
import 'package:fiber_app_spec/src/catalogue/catalogue_values.dart';
import 'package:fiber_app_spec/src/catalogue/catalogue_variant.dart';
import 'package:fiber_app_spec/src/catalogue/editable_facet.dart';
import 'package:fiber_app_spec/src/catalogue/standard_merge.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/platform_family.dart';
import 'package:fiber_app_spec/src/platforms/host_platform.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// What the catalogue sets for one generated widget: the values its raw widget takes by default, and its variants.
///
/// The variants of a widget with a style, such as `Button`, are objects of its style; those of a widget without one,
/// such as `Spinner`, and the [defaults], are objects of its raw widget, field by parameter:
///
/// ```dart
/// final primary = catalogue.widgets['Button']!.valuesOf(variant: 'primary', platform: HostPlatform.ios);
/// primary!.dartSource(tokens: Spec.current.tokenClassOf, isThemeStatic: true); // 'ButtonStyle(...)'
/// ```
final class CatalogueWidget with Parity {
  /// What the widget is for, written as the doc of the generated class.
  final String doc;

  /// The doc of the constructor without a name, when the widget has one.
  final String constructorDoc;

  /// The values the raw widget takes when a screen gives none, by family, such as the color of a text.
  final Map<PlatformFamily, CatalogueValues> defaults;

  /// The variants, in the order their constructors are written.
  final Map<String, CatalogueVariant> variants;

  /// The facets the user can edit in fiber forge, in the order the inspector shows them, by family; a family it does
  /// not list is not checked against a list, as in a catalogue written before the lists.
  ///
  /// The file of a family, a `FamilyCatalogue`, gives the list of its family as `FamilyWidget.editableFacets`.
  final Map<PlatformFamily, List<EditableFacet>> editableFacets;

  /// A widget with [variants].
  const CatalogueWidget({
    this.doc = '',
    this.constructorDoc = '',
    this.defaults = const <PlatformFamily, CatalogueValues>{},
    this.variants = const <String, CatalogueVariant>{},
    this.editableFacets = const <PlatformFamily, List<EditableFacet>>{},
  });

  /// Reads a widget from the JSON of a catalogue.
  @internal
  factory CatalogueWidget.read(JsonReader json) {
    final defaults = json.optionalObject('defaults');
    final variants = json.optionalObject('variants');
    final facets = json.optionalObject('facets');
    return CatalogueWidget(
      doc: json.optionalString('doc') ?? '',
      constructorDoc: json.optionalString('constructorDoc') ?? '',
      defaults: defaults == null ? const <PlatformFamily, CatalogueValues>{} : readFamilies(defaults),
      variants: <String, CatalogueVariant>{
        if (variants != null)
          for (final name in variants.keys) name: CatalogueVariant.read(variants.object(name)),
      },
      editableFacets: <PlatformFamily, List<EditableFacet>>{
        if (facets != null)
          for (final name in facets.keys)
            familyNamed(name, path: facets.pathOf(name)): facets.objects(name, EditableFacet.read),
      },
    );
  }

  /// The values of the variant [variant] on [platform]: those of the variants it extends first, each with its values
  /// for every platform of the family, then those for [platform]; null when neither it nor a variant it extends
  /// gives values for the family, or when it extends itself.
  ObjectStandard? valuesOf({required String variant, required HostPlatform platform}) =>
      isCircular(variant) ? null : _valuesOf(variant, platform);

  /// The values the raw widget takes by default on [platform], or null when the catalogue gives none.
  ObjectStandard? defaultsOf(HostPlatform platform) => defaults[platform.family]?.valuesOf(platform);

  /// The variants written for [family]: those that give values for it, or extend one that does.
  List<String> variantsOf(PlatformFamily family) => <String>[
    for (final name in variants.keys)
      if (HostPlatform.of(family).any((platform) => valuesOf(variant: name, platform: platform) != null)) name,
  ];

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

  ObjectStandard? _valuesOf(String name, HostPlatform platform) {
    final variant = variants[name];
    if (variant == null) return null;
    final parent = variant.extendsVariant;
    final inherited = parent == null ? null : _valuesOf(parent, platform);
    return mergeObjects(inherited, variant.families[platform.family]?.valuesOf(platform));
  }

  /// The widget as the JSON of a catalogue writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    if (doc.isNotEmpty) 'doc': doc,
    if (constructorDoc.isNotEmpty) 'constructorDoc': constructorDoc,
    if (editableFacets.isNotEmpty)
      'facets': <String, Object?>{
        for (final family in PlatformFamily.values)
          if (editableFacets[family] case final facets?)
            family.name: <Map<String, Object?>>[for (final facet in facets) facet.toJson()],
      },
    if (defaults.isNotEmpty) 'defaults': familiesJson(defaults),
    if (variants.isNotEmpty)
      'variants': <String, Object?>{for (final MapEntry(:key, :value) in variants.entries) key: value.toJson()},
  };

  @override
  void props(ParityProps props) => props
    ..value('doc', doc)
    ..value('constructorDoc', constructorDoc)
    ..value('defaults', defaults)
    ..value('variants', variants)
    ..value('editableFacets', editableFacets);
}
