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

/// What is wrong in a description that reads well but does not hold together, carried by a `SpecProblem`.
enum SpecProblemCode {
  /// Two facets, values, enums, styles, widgets, parts or fields of one place have the same name, or a widget of the
  /// catalogue lists one of its editable facets twice.
  duplicateName,

  /// A type names a type the description does not declare.
  unknownType,

  /// A style names a facet the description does not declare, or a widget of the catalogue lists as editable a facet
  /// its style and its parts do not take.
  unknownFacet,

  /// A widget or a part names a style the description does not declare.
  unknownStyle,

  /// The variants of a widget come from a part of the theme the description does not declare.
  unknownThemePart,

  /// A default does not fit the type of its field, such as a number for a `bool`.
  defaultMismatch,

  /// The bounds or the unit of a field do not fit, such as a minimum above the maximum or a unit on a text.
  invalidBounds,

  /// A field is written for a family its facet, widget or part is not written for.
  familyOutsideOwner,

  /// A standard value names a token the parts of the theme do not hold, such as `colors.action.unknown`.
  unknownToken,

  /// A standard value gives a field its type does not have, or names a value its enum does not have.
  unknownMember,

  /// A widget names a state the description does not declare.
  unknownState,

  /// A slot accepts, or a node builds, a widget or a component the description does not declare.
  unknownWidget,

  /// A setting is a fallback or has no effect on a platform, and does not say what happens there.
  missingFallback,

  /// A setting names a native target the description does not declare.
  unknownTarget,

  /// The catalogue writes a duration or a curve by hand where it must name a token of the theme, so that a change of
  /// the theme moves every animation.
  literalMotion,

  /// The catalogue builds a part of the theme, such as `const Spacing()`, where it must read it through `Theme`.
  partInstance,

  /// The catalogue names a variant a widget does not have, or gives variants to a widget that takes them elsewhere.
  unknownVariant,

  /// The catalogue gives no value to a token of the theme on a family that has it.
  missingValue,

  /// The catalogue sets a facet, or a parameter, that its widget does not list among the facets the user can edit in
  /// fiber forge, so that the inspector could not show the value.
  unlistedFacet,

  /// A value of the catalogue of mobile or desktop gives no value for a platform of its family, such as `ios`.
  missingPlatform,

  /// A value of the catalogue names a key that is not a platform of its family, such as `all` or `macos` on mobile.
  unknownPlatform,

  /// The catalogue writes a value per platform around an object or a list, whose own values are the ones written per
  /// platform.
  platformMapOnStructure,

  /// The catalogue writes a value per platform inside a value, such as the alpha of a token, rather than around the
  /// whole value.
  nestedPlatformMap,

  /// A value of the catalogue of mobile or desktop is written once, where it must be written for every platform of
  /// its family, even when they are the same.
  missingPlatformMap,

  /// A value of the catalogue of the web is written per platform, where the web takes each value once.
  platformMapOnWeb,
}
