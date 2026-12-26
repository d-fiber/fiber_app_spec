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

/// One part of a composed widget, such as the placeholder of a text field, styled by a style of its own.
///
/// ```dart
/// const PartSpec(name: 'placeholder', style: 'TextPartStyle');
/// ```
final class PartSpec with Parity {
  /// The name of the part, which is also its parameter in the generated widget, such as `placeholder`.
  final String name;

  /// The style of the part, the name of a style of the description.
  final String style;

  /// What the part is, in a sentence.
  final String doc;

  /// The part [name] styled by [style].
  const PartSpec({required this.name, required this.style, this.doc = ''});

  /// Reads a part from the JSON of a description.
  @internal
  factory PartSpec.read(JsonReader json) =>
      PartSpec(name: json.string('name'), style: json.string('style'), doc: json.optionalString('doc') ?? '');

  /// The part as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{'name': name, 'style': style, if (doc.isNotEmpty) 'doc': doc};

  @override
  void props(ParityProps props) => props
    ..value(name: 'name', value: name)
    ..value(name: 'style', value: style)
    ..value(name: 'doc', value: doc);
}
