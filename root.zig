//! Looks as plain data: a theme, fonts and design values every app reads.

const std = @import("std");

/// Every design decision of a kosmos: a theme, fonts and the design values.
pub const Look = @import("Look.zig");
/// A look's fonts: families in fallback order, a size and the deltas of text with a role.
pub const Fonts = @import("Fonts.zig");
/// A look's design values beyond colors and fonts, read by every app having such a setting.
pub const Values = @import("Values.zig");
/// How `Look.fromTraits` turns a source's traits into the look's values: each a mix of traits,
/// through a curve, into a range.
pub const Mapping = @import("Mapping.zig");

test {
    std.testing.refAllDecls(@This());
}
