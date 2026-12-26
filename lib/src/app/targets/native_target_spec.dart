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

import 'package:fiber_app_spec/src/app/targets/native_target_kind.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/platforms/host_platform.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// One place of a native file a setting of the app is written to.
///
/// The Fiber CLI and Fiber Forge write the same files from the same targets: the id is the contract between them,
/// and a setting names the targets it is written to rather than a path.
///
/// ```json
/// {
///   "id": "android.theme.windowSplashScreenBackground",
///   "platform": "android",
///   "file": "android/app/src/main/res/values/styles.xml",
///   "path": "resources/style[@name='LaunchTheme']/item[@name='windowSplashScreenBackground']",
///   "kind": "xmlElement"
/// }
/// ```
final class NativeTargetSpec with Parity {
  /// The id settings name it by, such as `ios.assets.launchBackground`: the platform, the file, then the key.
  final String id;

  /// The platform whose file it is.
  final HostPlatform platform;

  /// The file, from the root of the project, such as `ios/Runner/Info.plist`.
  final String file;

  /// Where in the file, written the way [kind] reads it: a key path for a property list or JSON, an XPath for XML,
  /// empty for a whole file.
  final String path;

  /// How it is written.
  final NativeTargetKind kind;

  /// What the target holds, in a sentence.
  final String doc;

  /// The target [id] at [path] of [file].
  const NativeTargetSpec({
    required this.id,
    required this.platform,
    required this.file,
    required this.kind,
    this.path = '',
    this.doc = '',
  });

  /// Reads a target from the JSON of a description, or null for a platform this version does not know.
  @internal
  static NativeTargetSpec? read(JsonReader json) {
    final platform = JsonReader.enumNamed(name: json.string('platform'), values: HostPlatform.values);
    if (platform == null) return null;
    return NativeTargetSpec(
      id: json.string('id'),
      platform: platform,
      file: json.string('file'),
      path: json.optionalString('path') ?? '',
      kind: json.optionalEnum(key: 'kind', values: NativeTargetKind.values) ?? NativeTargetKind.other,
      doc: json.optionalString('doc') ?? '',
    );
  }

  /// The target as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'platform': platform.name,
    'file': file,
    if (path.isNotEmpty) 'path': path,
    'kind': kind.name,
    if (doc.isNotEmpty) 'doc': doc,
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'id', value: id)
    ..value(name: 'platform', value: platform)
    ..value(name: 'file', value: file)
    ..value(name: 'path', value: path)
    ..value(name: 'kind', value: kind)
    ..value(name: 'doc', value: doc);
}
