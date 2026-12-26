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

part of 'catalogue_rule.dart';

/// Checks each widget of the catalogue: a widget fiber_app generates, the facets it lists as editable, its default
/// values and its variants.
@internal
final class WidgetValuesRule extends CatalogueRule {
  /// The rule.
  const WidgetValuesRule();

  @override
  void check(CatalogueContext context) {
    for (final MapEntry(key: name, value: widget) in context.widgets.entries) {
      _widget(widget: widget, context: context, path: 'widgets[$name]', name: name);
    }
  }

  void _widget({
    required FamilyWidget widget,
    required CatalogueContext context,
    required String path,
    required String name,
  }) {
    final spec = context.spec.widgetNamed(name);
    if (spec == null || !spec.isGenerated) {
      context.add(
        code: SpecProblemCode.unknownWidget,
        path: path,
        message: 'names a widget fiber_app does not generate.',
      );
      return;
    }
    EditableFacetsChecker(context).check(facets: widget.editableFacets, path: path, widget: spec);
    if (widget.defaults case final defaults?) {
      _values(
        values: defaults,
        context: context,
        path: '$path.defaults',
        widget: spec,
        type: spec.rawWidget,
        facets: widget.editableFacets,
      );
    }
    _variants(widget: widget, context: context, path: path, name: name, spec: spec);
  }

  void _variants({
    required FamilyWidget widget,
    required CatalogueContext context,
    required String path,
    required String name,
    required WidgetSpec spec,
  }) {
    final variants = spec.variants;
    final isFromCatalogue = variants == null || variants is CatalogueVariantsSpec;
    if (widget.variants.isNotEmpty && !isFromCatalogue) {
      context.add(
        code: SpecProblemCode.unknownVariant,
        path: '$path.variants',
        message: 'gives variants to a widget that takes them from ${variants.sourceName}.',
      );
      return;
    }
    if (variants?.unnamed case final unnamed? when isFromCatalogue) {
      if (!widget.variants.containsKey(unnamed)) {
        context.add(
          code: SpecProblemCode.unknownVariant,
          path: '$path.variants',
          message: 'has no "$unnamed", the variant of the unnamed constructor.',
        );
      }
    }
    for (final MapEntry(key: variantName, value: variant) in widget.variants.entries) {
      final variantPath = '$path.variants[$variantName]';
      if (variant.extendsVariant case final parent?) {
        if (!widget.variants.containsKey(parent)) {
          context.add(
            code: SpecProblemCode.unknownVariant,
            path: '$variantPath.extends',
            message: 'names a variant $name does not have, "$parent".',
          );
        } else if (widget.isCircular(variantName)) {
          context.add(
            code: SpecProblemCode.unknownVariant,
            path: '$variantPath.extends',
            message: 'comes back to $variantName.',
          );
        }
      }
      if (variant.values case final values?) {
        _values(
          values: values,
          context: context,
          path: variantPath,
          widget: spec,
          type: spec.style ?? spec.rawWidget,
          facets: widget.editableFacets,
        );
      }
    }
  }

  void _values({
    required ObjectStandard values,
    required CatalogueContext context,
    required String path,
    required WidgetSpec widget,
    required String type,
    required List<EditableFacet> facets,
  }) {
    final family = context.family;
    if (!widget.families.contains(family)) {
      context.add(
        code: SpecProblemCode.familyOutsideOwner,
        path: path,
        message: 'names ${family.name}, which ${widget.name} is not written for.',
      );
      return;
    }
    EditableFacetsChecker(context).listed(object: values, path: path, widget: widget, facets: facets);
    CatalogueValueChecker(context)
      ..platformMaps(value: values, path: path)
      ..object(object: values, path: path, type: type);
  }
}
