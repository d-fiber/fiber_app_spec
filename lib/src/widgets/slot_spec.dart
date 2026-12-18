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
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// A place of a widget that takes other widgets, such as the `child` of a surface or the `children` of a frame.
///
/// An editor offers in it only the widgets and components [accepts] names, or any when it names none:
///
/// ```dart
/// const SlotSpec(name: 'leading', accepts: <String>['Icon', 'Avatar']);
/// const SlotSpec(name: 'children', isMultiple: true);
/// ```
final class SlotSpec with Parity {
  /// The name of the parameter, such as `child`.
  final String name;

  /// What the slot holds, in a sentence.
  final String doc;

  /// Whether the widget requires it.
  final bool isRequired;

  /// Whether it takes a list of widgets rather than one.
  final bool isMultiple;

  /// The widgets and components it takes, by name, or empty when it takes any.
  final List<String> accepts;

  /// The names the entry had before, the latest last, so that a document written with an older name can be read.
  final List<String> renamedFrom;

  /// Why the entry is deprecated and what replaces it, or null when it is not.
  final String? deprecated;

  /// The slot [name].
  const SlotSpec({
    required this.name,
    this.doc = '',
    this.isRequired = false,
    this.isMultiple = false,
    this.accepts = const <String>[],
    this.renamedFrom = const <String>[],
    this.deprecated,
  });

  /// Reads a slot from the JSON of a description.
  @internal
  factory SlotSpec.read(JsonReader json) => SlotSpec(
    name: json.string('name'),
    doc: json.optionalString('doc') ?? '',
    isRequired: json.flag('isRequired'),
    isMultiple: json.flag('isMultiple'),
    accepts: json.strings('accepts'),
    renamedFrom: json.strings('renamedFrom'),
    deprecated: json.optionalString('deprecated'),
  );

  /// The slot as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    if (doc.isNotEmpty) 'doc': doc,
    if (isRequired) 'isRequired': true,
    if (isMultiple) 'isMultiple': true,
    if (accepts.isNotEmpty) 'accepts': accepts,
    if (renamedFrom.isNotEmpty) 'renamedFrom': renamedFrom,
    if (deprecated case final value?) 'deprecated': value,
  };

  @override
  void props(ParityProps props) => props
    ..value('name', name)
    ..value('doc', doc)
    ..value('isRequired', isRequired)
    ..value('isMultiple', isMultiple)
    ..value('accepts', accepts)
    ..value('renamedFrom', renamedFrom)
    ..value('deprecated', deprecated);
}
