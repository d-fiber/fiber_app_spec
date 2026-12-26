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

import 'package:fiber_app_spec/src/format/errors/spec_error_code.dart';

/// An error thrown when a description does not follow the format, with the place of the fault.
///
/// The [path] starts at `$`, the root of the JSON, and names each key and index on the way:
///
/// ```dart
/// try {
///   Spec.fromJson(jsonDecode(text));
/// } on SpecFormatException catch (error) {
///   print(error); // SpecFormatException: $.facets[2].fields[0].type: ...
/// }
/// ```
final class SpecFormatException implements Exception {
  /// Why the description could not be read.
  final SpecErrorCode code;

  /// Where the fault is, such as `$.facets[2].fields[0].type`.
  final String path;

  /// What is wrong, in a sentence.
  final String message;

  /// An error of [code] at [path].
  const SpecFormatException({required this.code, required this.path, required this.message});

  @override
  String toString() => 'SpecFormatException: $path: $message';
}
