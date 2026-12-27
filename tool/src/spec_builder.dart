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

import 'package:fiber_app_spec/fiber_app_spec.dart';

import 'fiber_app_reader.dart';
import 'flutter_enums.dart';
import 'source_index.dart';

/// Builds, from a checkout of fiber_app, the description of what it exposes, keeping from a [curated] description
/// what fiber_app does not say: the bounds, units, families, tokens and rendering of the fields, the
/// editors of external values, the content, states, accepted widgets and axes of the widgets, the
/// parts of the theme and of the styles, and the components.
final class SpecBuilder {
  /// The widgets a description starts with when it has none.
  static const List<WidgetSpec> firstWidgets = <WidgetSpec>[
    WidgetSpec(name: 'RawSurface', rawWidget: 'RawSurface', style: 'SurfaceStyle', families: PlatformFamily.values),
    WidgetSpec(
      name: 'Pressable',
      rawWidget: 'RawPressable',
      style: 'SurfaceStyle',
      families: PlatformFamily.values,
      variants: CatalogueVariantsSpec(unnamed: 'pressable'),
    ),
    WidgetSpec(
      name: 'Bounceable',
      rawWidget: 'RawBounceable',
      style: 'SurfaceStyle',
      families: PlatformFamily.values,
      variants: CatalogueVariantsSpec(unnamed: 'bounceable'),
    ),
  ];

  /// The root of the checkout of fiber_app.
  final String fiberApp;

  /// The description the result keeps what fiber_app does not say from.
  final Spec curated;

  /// The enums of Flutter, to list the values of those fiber_app takes, or null to keep those of [curated].
  final FlutterEnums? flutter;

  /// Faults found while reading fiber_app.
  final List<String> faults = <String>[];

  /// The names fiber_app takes from Flutter and Dart, found by the last [build].
  List<String> externalNames = const <String>[];

  /// A builder from the checkout of fiber_app at [fiberApp].
  SpecBuilder({required this.fiberApp, required this.curated, this.flutter});

  /// The version of fiber_app the checkout holds, from its `pubspec.yaml`.
  String get version {
    final pubspec = File('$fiberApp/pubspec.yaml').readAsLinesSync();
    for (final line in pubspec) {
      if (line.startsWith('version:')) return line.substring('version:'.length).trim();
    }
    throw StateError('$fiberApp/pubspec.yaml has no version.');
  }

  /// The description of the checkout.
  Spec build() {
    final externalEnums = <String>[
      ...?flutter?.enums.keys,
      for (final value in curated.enums)
        if (value.origin == EnumOrigin.external) value.name,
    ];
    final reader = FiberAppReader(index: SourceIndex.read(fiberApp), externalEnums: externalEnums);
    final facets = reader.readFacets().map(_curatedFacet).toList();
    final styles = reader.readStyles().map(_curatedStyle).toList();
    final widgets = reader
        .readWidgets(curated.widgets.isEmpty ? firstWidgets : curated.widgets)
        .map(_curatedWidget)
        .toList();
    final seeds = <TypeSpec>[
      for (final facet in facets)
        for (final field in facet.fields) field.type,
      for (final widget in widgets)
        for (final field in <FieldSpec>[...widget.content, ...widget.parameters]) field.type,
      for (final widget in widgets)
        if (widget.slots.isNotEmpty) TypeSpec.parse(source: 'Widget'),
      for (final part in curated.themeParts) ...<TypeSpec>[
        ?part.entryType,
        for (final field in part.fields) field.type,
        for (final group in part.groups) ...<TypeSpec>[?group.entryType, for (final field in group.fields) field.type],
      ],
    ];
    final types = reader.readTypes(
      seeds: seeds,
      described: <String>[for (final facet in facets) facet.className, for (final style in styles) style.name],
    );
    faults
      ..clear()
      ..addAll(reader.faults);
    externalNames = types.externalNames;
    final externalValues = <ValueSpec>[];
    final externalEnumSpecs = <EnumSpec>[];
    for (final name in types.externalNames) {
      final known = flutter?.enums[name] ?? curated.enumNamed(name);
      if (known != null && (flutter != null || known.origin == EnumOrigin.external)) {
        externalEnumSpecs.add(known);
      } else {
        externalValues.add(curated.valueNamed(name) ?? ExternalValueSpec(name: name));
      }
    }
    return Spec(
      fiberApp: version,
      states: reader.readStates(),
      facets: facets,
      styles: styles,
      widgets: widgets,
      themeParts: curated.themeParts,
      values: <ValueSpec>[for (final value in types.values) _curatedValue(value), ...externalValues],
      enums: <EnumSpec>[for (final value in types.enums) _curatedEnum(value), ...externalEnumSpecs],
      components: curated.components,
      platforms: curated.platforms,
      app: curated.app,
    );
  }

  FacetSpec _curatedFacet(FacetSpec facet) {
    final known = curated.facetNamed(facet.name);
    return FacetSpec(
      name: facet.name,
      className: facet.className,
      mixin: facet.mixin,
      families: facet.families,
      doc: facet.doc,
      file: facet.file,
      fields: _curatedFields(fields: facet.fields, known: known?.fields),
    );
  }

  StyleSpec _curatedStyle(StyleSpec style) {
    final known = curated.styleNamed(style.name);
    return StyleSpec(
      name: style.name,
      doc: style.doc,
      file: style.file,
      facets: style.facets,
      parts: known?.parts ?? const <PartSpec>[],
    );
  }

  WidgetSpec _curatedWidget(WidgetSpec widget) {
    final known = curated.widgetNamed(widget.name);
    final contentNames = (known?.content ?? const <FieldSpec>[]).map((field) => field.name).toList();
    final fields = _curatedFields(
      fields: <FieldSpec>[...widget.content, ...widget.parameters],
      known: <FieldSpec>[...?known?.content, ...?known?.parameters],
    );
    return WidgetSpec(
      name: widget.name,
      kind: widget.kind == WidgetKind.raw && known != null ? known.kind : widget.kind,
      rawWidget: widget.rawWidget,
      style: widget.style,
      doc: widget.doc,
      file: widget.file,
      families: widget.families,
      slots: widget.slots
          .map(
            (slot) => SlotSpec(
              name: slot.name,
              doc: slot.doc,
              isRequired: slot.isRequired,
              isMultiple: slot.isMultiple,
              accepts: known?.slotNamed(slot.name)?.accepts ?? const <String>[],
            ),
          )
          .toList(),
      content: <FieldSpec>[
        for (final field in fields)
          if (contentNames.contains(field.name)) field,
      ],
      parameters: <FieldSpec>[
        for (final field in fields)
          if (!contentNames.contains(field.name)) field,
      ],
      states: known?.states ?? const <String>[],
      variants: switch (widget.variants) {
        CatalogueVariantsSpec(:final unnamed) => CatalogueVariantsSpec(unnamed: unnamed, axes: _knownAxes(known)),
        TokenVariantsSpec(:final tokens, :final parameter, :final unnamed) => TokenVariantsSpec(
          tokens: tokens,
          parameter: parameter,
          unnamed: unnamed,
          axes: _knownAxes(known),
        ),
        IconVariantsSpec(:final parameter, :final unnamed) => IconVariantsSpec(
          parameter: parameter,
          unnamed: unnamed,
          axes: _knownAxes(known),
        ),
        null => known?.variants,
      },
    );
  }

  static List<VariantAxisSpec> _knownAxes(WidgetSpec? known) => known?.variants?.axes ?? const <VariantAxisSpec>[];

  EnumSpec _curatedEnum(EnumSpec value) {
    final known = curated.enumNamed(value.name);
    return EnumSpec(
      name: value.name,
      origin: value.origin,
      doc: value.doc,
      file: value.file,
      values: value.values
          .map(
            (item) => EnumValueSpec(
              name: item.name,
              doc: item.doc,
              availability:
                  _enumValueNamed(value: known, name: item.name)?.availability ?? const <HostPlatform, Availability>{},
              fallback: _enumValueNamed(value: known, name: item.name)?.fallback ?? const <HostPlatform, String>{},
            ),
          )
          .toList(),
    );
  }

  static EnumValueSpec? _enumValueNamed({required EnumSpec? value, required String name}) {
    for (final item in value?.values ?? const <EnumValueSpec>[]) {
      if (item.name == name) return item;
    }
    return null;
  }

  ValueSpec _curatedValue(ValueSpec value) {
    final known = curated.valueNamed(value.name);
    return switch (value) {
      DataValueSpec(:final fields) => DataValueSpec(
        name: value.name,
        typeParameters: value.typeParameters,
        doc: value.doc,
        file: value.file,
        fields: _curatedFields(fields: fields, known: known is DataValueSpec ? known.fields : null),
      ),
      SealedValueSpec(:final variants) => SealedValueSpec(
        name: value.name,
        typeParameters: value.typeParameters,
        doc: value.doc,
        file: value.file,
        variants: variants.map((variant) {
          final knownVariant = known is SealedValueSpec ? known.variantNamed(variant.name) : null;
          return VariantSpec(
            name: variant.name,
            constructor: variant.constructor,
            doc: variant.doc,
            fields: _curatedFields(fields: variant.fields, known: knownVariant?.fields),
            rendering: knownVariant?.rendering,
          );
        }).toList(),
      ),
      ExtendedValueSpec() => value,
      ExternalValueSpec() => known ?? value,
    };
  }

  static List<FieldSpec> _curatedFields({required List<FieldSpec> fields, required List<FieldSpec>? known}) => fields
      .map(
        (field) => curatedField(
          field: field,
          known: _fieldNamed(fields: known, name: field.name),
        ),
      )
      .toList();

  static FieldSpec? _fieldNamed({required List<FieldSpec>? fields, required String name}) {
    for (final field in fields ?? const <FieldSpec>[]) {
      if (field.name == name) return field;
    }
    return null;
  }

  /// [field] as fiber_app gives it, with what [known] says on its own: the bounds, the unit, the families, the
  /// tokens and the rendering. How the raw widget takes it comes from fiber_app too.
  static FieldSpec curatedField({required FieldSpec field, required FieldSpec? known}) => FieldSpec(
    name: field.name,
    type: field.type,
    doc: field.doc,
    isRequired: field.isRequired,
    isPositional: field.isPositional,
    defaultValue: field.defaultValue,
    min: known?.min,
    max: known?.max,
    unit: known?.unit,
    families: known?.families,
    tokens: known?.tokens ?? const <String>[],
    rendering: known?.rendering,
    rawParameter: field.rawParameter,
  );
}
