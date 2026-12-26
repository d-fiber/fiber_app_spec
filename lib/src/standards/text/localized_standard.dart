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

part of '../standard_value.dart';

/// A text a native file shows in the language of the user, such as the name of the app or the reason it asks for
/// the camera, written `{"localized": {"key": "app.cameraReason"}}` to take it from the strings of the app, or
/// `{"localized": {"texts": {"en": "Scan a code", "fr": "Scanner un code"}}}`.
final class LocalizedStandard extends StandardValue {
  /// The key of the text in the strings of the app, or null when [texts] give it.
  final String? key;

  /// The text in each language, by the code of the language, empty when [key] gives it.
  final Map<String, String> texts;

  /// The text of [key] in the strings of the app.
  const LocalizedStandard.key(String this.key) : texts = const <String, String>{};

  /// The text in each language of [texts].
  const LocalizedStandard.texts(this.texts) : key = null;

  factory LocalizedStandard._read(JsonReader json) {
    final localized = json.object('localized');
    final texts = localized.optionalObject('texts');
    if (texts == null) return LocalizedStandard.key(localized.string('key'));
    return LocalizedStandard.texts(<String, String>{
      for (final language in texts.keys) language: texts.string(language),
    });
  }

  @override
  bool get isConstant => key == null;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    if (key case final value?) return 'Strings.of(context).$value';
    final entries = <String>[for (final MapEntry(:key, :value) in texts.entries) "'$key': ${_quote(value)}"];
    return '${StandardValue._const(value: this, isInConstant: isInConstant)}<String, String>{${entries.join(', ')}}';
  }

  static String _quote(String text) => "'${text.replaceAll(r'\', r'\\').replaceAll("'", r"\'")}'";

  @override
  Object toJson() => <String, Object?>{
    'localized': key == null ? <String, Object?>{'texts': texts} : <String, Object?>{'key': key},
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'key', value: key)
    ..value(name: 'texts', value: texts);
}
