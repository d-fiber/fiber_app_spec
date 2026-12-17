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

/// The editor that changes a value of a type the description does not open, such as `Color` or `TextStyle`.
///
/// The list is closed: an editor for a type of Flutter or Dart is one of these.
enum ValueEditor {
  /// A point inside a box, such as `Alignment.center`, or a directional one.
  alignment,

  /// An image or a file of the app, named by its asset.
  asset,

  /// The radius of each corner.
  borderRadius,

  /// A method of the provider the widget calls.
  callback,

  /// A color, or a token of the colors of the theme.
  color,

  /// A filter of the colors, such as a tint or a matrix.
  colorFilter,

  /// An easing curve, or a token of the easings of the theme.
  curve,

  /// The shape of the mouse pointer, one of the system ones.
  cursor,

  /// A duration, or a token of the durations of the theme.
  duration,

  /// A file copied into the project as it is, such as the `.icon` of Icon Composer.
  file,

  /// The weight of the letters, from 100 to 900.
  fontWeight,

  /// A linear, radial or sweep gradient.
  gradient,

  /// Space around the four sides, by side or by start and end.
  insets,

  /// A language and its region.
  locale,

  /// A text in each language of the app, or the key of a string.
  localizedText,

  /// A move across and down.
  offset,

  /// The radius of a corner, round or elliptical.
  radius,

  /// A box, by its sides.
  rect,

  /// Something the app gives while it runs, such as a focus node, that an editor does not set.
  runtime,

  /// One shadow.
  shadow,

  /// A key or a chord of keys.
  shortcut,

  /// A width and a height.
  size,

  /// A widget, given by the tree of the document.
  slot,

  /// The minimum height of the lines of a text.
  strut,

  /// A style of text, or a token of the fonts of the theme.
  textStyle,

  /// Where the first and last lines of a text take their height.
  textHeightBehavior,

  /// Where a text sits inside its field, from the top to the bottom.
  verticalAlignment,
}
