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
import 'package:fiber_app_spec/src/types/type_spec.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// How the raw widget behind a generated widget takes one of its parameters.
///
/// A generated widget may take a parameter more loosely than its raw widget: `Icon` takes a `Color?` and passes the
/// default of the design when it is null, while `RawIcon` requires a `Color`. A generator reads this to know when it
/// must give a value of its own:
///
/// ```dart
/// final color = Spec.current.widgetNamed('Icon')!.parameterNamed('color')!;
/// color.type.source; // 'Color?'
/// color.rawParameter!.type.source; // 'Color'
/// color.rawParameter!.isRequired; // true
/// ```
final class RawParameterSpec with Parity {
  /// The type the raw widget takes, with its nullability.
  final TypeSpec type;

  /// Whether the raw widget requires the parameter.
  final bool isRequired;

  /// A parameter of [type] that the raw widget requires when [isRequired] is true.
  const RawParameterSpec({required this.type, this.isRequired = false});

  /// Reads a raw parameter from the JSON of a description.
  @internal
  factory RawParameterSpec.read(JsonReader json) => RawParameterSpec(
    type: TypeSpec.parse(source: json.string('type'), path: json.pathOf('type')),
    isRequired: json.flag('isRequired'),
  );

  /// The raw parameter as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{'type': type.source, if (isRequired) 'isRequired': true};

  @override
  void props(ParityProps props) => props
    ..value(name: 'type', value: type)
    ..value(name: 'isRequired', value: isRequired);
}
