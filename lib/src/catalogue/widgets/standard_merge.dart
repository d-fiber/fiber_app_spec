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
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:meta/meta.dart';

/// [over] written on top of [base]: each field [over] gives takes the place of the one of [base], and an object both
/// give with the same type and constructor is merged the same way, field by field.
///
/// The values given without their name, and the lists, are taken from [over] as a whole when it gives any. Either
/// object may be null:
///
/// ```dart
/// mergeObjects(primary, ObjectStandard(type: 'ButtonStyle', fields: <String, StandardValue>{'background': tint}));
/// ```
@internal
ObjectStandard? mergeObjects({required ObjectStandard? base, required ObjectStandard? over}) {
  if (base == null) return over;
  if (over == null) return base;
  if (base.type != over.type || base.constructor != over.constructor) return over;
  return ObjectStandard(
    type: over.type,
    constructor: over.constructor,
    positional: over.positional.isEmpty ? base.positional : over.positional,
    fields: <String, StandardValue>{
      for (final MapEntry(:key, :value) in base.fields.entries) key: _mergeField(base: value, over: over.fields[key]),
      for (final MapEntry(:key, :value) in over.fields.entries)
        if (!base.fields.containsKey(key)) key: value,
    },
  );
}

StandardValue _mergeField({required StandardValue base, required StandardValue? over}) {
  if (over == null) return base;
  if (base is ObjectStandard && over is ObjectStandard) return mergeObjects(base: base, over: over)!;
  return over;
}
