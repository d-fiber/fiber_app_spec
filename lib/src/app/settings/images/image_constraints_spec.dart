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

import 'package:fiber_app_spec/src/app/settings/images/safe_area_shape.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// What an image a setting takes must be, so that an editor checks it and shows it under the masks of the systems.
///
/// ```dart
/// // The foreground of an adaptive icon of Android: 108 dp, its content in a circle of 66 dp.
/// const ImageConstraintsSpec(minPixels: 432, formats: <String>['svg', 'png'], safeAreaShape: SafeAreaShape.circle,
///     safeAreaFraction: 66 / 108);
/// ```
final class ImageConstraintsSpec with Parity {
  /// The smallest side the source may have, in pixels, or null for any.
  final int? minPixels;

  /// The sides, in pixels, the image is written at for the systems, such as 16, 32 and 48 for a Windows icon.
  final List<int> sizes;

  /// Whether the image must have no transparent pixel.
  final bool isOpaque;

  /// The formats it may be given in, such as `png` or `svg`, empty for any.
  final List<String> formats;

  /// The width divided by the height, or null for any, such as 1 for an icon.
  final num? aspectRatio;

  /// The shape inside which the content stays visible, or null when nothing masks it.
  final SafeAreaShape? safeAreaShape;

  /// The share of the side the safe area spans, from 0 to 1.
  final num? safeAreaFraction;

  /// Constraints with nothing required.
  const ImageConstraintsSpec({
    this.minPixels,
    this.sizes = const <int>[],
    this.isOpaque = false,
    this.formats = const <String>[],
    this.aspectRatio,
    this.safeAreaShape,
    this.safeAreaFraction,
  });

  /// Reads the constraints from the JSON of a description.
  @internal
  factory ImageConstraintsSpec.read(JsonReader json) {
    final safeArea = json.optionalObject('safeArea');
    final sizes = json.raw('sizes');
    return ImageConstraintsSpec(
      minPixels: json.optionalNumber('minPixels')?.toInt(),
      sizes: <int>[
        if (sizes is List<Object?>)
          for (final size in sizes)
            if (size is num) size.toInt(),
      ],
      isOpaque: json.flag('isOpaque'),
      formats: json.strings('formats'),
      aspectRatio: json.optionalNumber('aspectRatio'),
      safeAreaShape: safeArea?.optionalEnum(key: 'shape', values: SafeAreaShape.values),
      safeAreaFraction: safeArea?.optionalNumber('fraction'),
    );
  }

  /// The constraints as the JSON of a description writes them.
  Map<String, Object?> toJson() => <String, Object?>{
    if (minPixels case final value?) 'minPixels': value,
    if (sizes.isNotEmpty) 'sizes': sizes,
    if (isOpaque) 'isOpaque': true,
    if (formats.isNotEmpty) 'formats': formats,
    if (aspectRatio case final value?) 'aspectRatio': value,
    if (safeAreaShape != null || safeAreaFraction != null)
      'safeArea': <String, Object?>{
        if (safeAreaShape case final value?) 'shape': value.name,
        if (safeAreaFraction case final value?) 'fraction': value,
      },
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'minPixels', value: minPixels)
    ..value(name: 'sizes', value: sizes)
    ..value(name: 'isOpaque', value: isOpaque)
    ..value(name: 'formats', value: formats)
    ..value(name: 'aspectRatio', value: aspectRatio)
    ..value(name: 'safeAreaShape', value: safeAreaShape)
    ..value(name: 'safeAreaFraction', value: safeAreaFraction);
}
