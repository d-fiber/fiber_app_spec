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
import 'package:fiber_app_spec/src/values/enum_origin.dart';
import 'package:fiber_app_spec/src/values/enum_value_spec.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// One enum a field takes, with each of its values, so that an editor offers them as a choice.
///
/// ```dart
/// final style = Spec.current.enumNamed('StrokeStyle')!;
/// style.valueNames; // ['solid', 'dashed', 'dotted', ...]
/// ```
final class EnumSpec with Parity {
  /// The name of the enum, such as `StrokeStyle`.
  final String name;

  /// Where the enum comes from.
  final EnumOrigin origin;

  /// What the enum chooses, in a sentence.
  final String doc;

  /// The file of fiber_app that declares it, from `lib/`, or empty for an enum of Flutter or Dart.
  final String file;

  /// The values, in the order of the enum.
  final List<EnumValueSpec> values;

  /// The names the entry had before, the latest last, such as `FiberBorderFacet`, so that a document written with
  /// an older name can be read.
  final List<String> renamedFrom;

  /// Why the entry is deprecated and what replaces it, or null when it is not.
  final String? deprecated;

  /// The enum [name] with [values].
  const EnumSpec({
    required this.name,
    required this.origin,
    required this.values,
    this.doc = '',
    this.file = '',
    this.renamedFrom = const <String>[],
    this.deprecated,
  });

  /// Reads an enum from the JSON of a description.
  @internal
  factory EnumSpec.read(JsonReader json) => EnumSpec(
    name: json.string('name'),
    origin: json.has('origin')
        ? json.optionalEnum('origin', EnumOrigin.values) ?? EnumOrigin.external
        : throw json.missing('origin'),
    doc: json.optionalString('doc') ?? '',
    file: json.optionalString('file') ?? '',
    values: json.objects('values', EnumValueSpec.read),
    renamedFrom: json.strings('renamedFrom'),
    deprecated: json.optionalString('deprecated'),
  );

  /// The names of the values, in the order of the enum.
  List<String> get valueNames => <String>[for (final value in values) value.name];

  /// The enum as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'origin': origin.name,
    if (doc.isNotEmpty) 'doc': doc,
    if (file.isNotEmpty) 'file': file,
    'values': <Map<String, Object?>>[for (final value in values) value.toJson()],
    if (renamedFrom.isNotEmpty) 'renamedFrom': renamedFrom,
    if (deprecated case final value?) 'deprecated': value,
  };

  @override
  void props(ParityProps props) => props
    ..value('name', name)
    ..value('origin', origin)
    ..value('doc', doc)
    ..value('file', file)
    ..value('values', values)
    ..value('renamedFrom', renamedFrom)
    ..value('deprecated', deprecated);
}
