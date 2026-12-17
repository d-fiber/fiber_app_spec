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

import 'package:fiber_parity/fiber_parity.dart';
import 'package:fiber_spec/src/format/json_reader.dart';
import 'package:meta/meta.dart';

/// One value of an enum, such as `dashed` of `StrokeStyle`.
final class EnumValueSpec with Parity {
  /// The name of the value.
  final String name;

  /// What the value means, in a sentence.
  final String doc;

  /// The names the entry had before, the latest last, such as `FiberBorderFacet`, so that a document written with
  /// an older name can be read.
  final List<String> renamedFrom;

  /// Why the entry is deprecated and what replaces it, or null when it is not.
  final String? deprecated;

  /// The value [name].
  const EnumValueSpec({required this.name, this.doc = '', this.renamedFrom = const <String>[], this.deprecated});

  /// Reads a value from the JSON of a description.
  @internal
  factory EnumValueSpec.read(JsonReader json) => EnumValueSpec(
    name: json.string('name'),
    doc: json.optionalString('doc') ?? '',
    renamedFrom: json.strings('renamedFrom'),
    deprecated: json.optionalString('deprecated'),
  );

  /// The value as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    if (doc.isNotEmpty) 'doc': doc,
    if (renamedFrom.isNotEmpty) 'renamedFrom': renamedFrom,
    if (deprecated case final value?) 'deprecated': value,
  };

  @override
  void props(ParityProps props) => props
    ..value('name', name)
    ..value('doc', doc)
    ..value('renamedFrom', renamedFrom)
    ..value('deprecated', deprecated);
}
