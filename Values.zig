//! A look's design values beyond colors and fonts: shapes, spacing, depth, translucency, the
//! pointer and icons. Every app having such a setting reads it from here, so one value sets it
//! everywhere. Every value left null is not written, so each program's own default applies.

const kosm = @import("kosm");

/// Width of borders and frames in pixels: windows, menus, the launcher, notifications.
/// null: not written.
border_size: ?u32 = null,
/// Colors of borders and frames.
borders: Borders = .{},
/// Corner radius in pixels of windows, panels, menus, notifications and widgets; an app with
/// small elements too may round them less. null: not written.
rounding: ?u32 = null,
/// How round corners are, 2 being a circle's curve and higher nearer a square (Hyprland's
/// `decoration.rounding_power`). null: not written.
rounding_power: ?f64 = null,
/// Space between windows and around them.
gaps: Gaps = .{},
/// Space in pixels between content and its window's edge, such as a terminal's text.
/// null: not written.
padding: ?u32 = null,
/// Shadows of windows and menus.
shadow: Shadow = .{},
/// A glow inside windows.
glow: Glow = .{},
/// How translucent windows blur what is behind them. Translucency itself is the theme's
/// `background_alpha`.
blur: Blur = .{},
/// The pointer.
cursor: Cursor = .{},
/// The icon theme's name. null: an app drawing its own icon theme names it, else not written.
icon_theme: ?[]const u8 = null,

/// Space between windows and around them.
pub const Gaps = struct {
    /// Between windows, in pixels. null: not written.
    inner: ?u32 = null,
    /// Between windows and the screen's edges, in pixels. null: not written.
    outer: ?u32 = null,
};

/// Colors of borders and frames.
pub const Borders = struct {
    /// The focused window's border, and the frame of menus, the launcher and notifications.
    /// A role follows the theme the look is worn with. null: each app's own, the accent role.
    active: ?BorderColor = null,
    /// Unfocused windows' borders. null: derived from `active` through the theme's
    /// `state.inactive`, as each app does from the accent.
    inactive: ?BorderColor = null,
};

/// A border's color: a role of the theme the look is worn with, so it follows that theme (one
/// taken from an image too), as it is or dimmed for unfocused windows, or a fixed color.
pub const BorderColor = union(enum) {
    /// This role's color in the worn theme: `.{ .role = .accent }`.
    role: kosm.Theme.Roles.Name,
    /// This role's color in the worn theme through its `state.inactive`, dimmer as unfocused
    /// windows are, so they stand apart even when the role equals the focused one's:
    /// `.{ .inactive_role = .secondary }`.
    inactive_role: kosm.Theme.Roles.Name,
    /// This color, whatever the theme: `.{ .color = kosm.hex("2e8799") }`.
    color: kosm.Color,

    /// The color in `theme`.
    pub fn resolve(border_color: BorderColor, theme: kosm.Theme) kosm.Color {
        return switch (border_color) {
            .role => |name| theme.roles.get(name),
            .inactive_role => |name| theme.variations.state.inactive.apply(theme.roles.get(name)),
            .color => |color| color,
        };
    }
};

/// How translucent windows blur what is behind them.
pub const Blur = struct {
    /// Whether windows blur at all, apart from how far. null: not written.
    enabled: ?bool = null,
    /// How far the blur reaches, in pixels; turns nothing on or off. null: not written.
    size: ?u32 = null,
    /// How many times the blur is applied, each spreading it further (1 to 4 look good).
    /// null: not written.
    passes: ?u32 = null,
};

/// Shadows of windows and menus.
pub const Shadow = struct {
    /// Whether windows cast shadows at all, apart from how far. null: not written.
    enabled: ?bool = null,
    /// How far the shadow reaches, in pixels; turns nothing on or off. null: not written.
    range: ?u32 = null,
    /// How fast the shadow fades, 1 to 4. null: not written.
    render_power: ?u32 = null,
    /// The focused window's shadow color. A role follows the theme the look is worn with.
    /// null: each app's own.
    active: ?BorderColor = null,
    /// Unfocused windows' shadow color. null: derived from `active` through the theme's
    /// `state.inactive` when that is set, else each app's own.
    inactive: ?BorderColor = null,
};

/// A glow inside windows.
pub const Glow = struct {
    /// Whether windows glow at all, apart from how far. null: a look worn with a picture's
    /// traits glows when the picture does, else not written.
    enabled: ?bool = null,
    /// How far the glow reaches into the window, in pixels; turns nothing on or off.
    /// null: not written.
    range: ?u32 = null,
    /// How fast the glow fades, 1 to 4. null: not written.
    render_power: ?u32 = null,
    /// The focused window's glow. A role follows the theme the look is worn with. null: the
    /// active border's color.
    active: ?BorderColor = null,
    /// Unfocused windows' glow. null: derived from `active` through the theme's
    /// `state.inactive` when that is set, else the inactive border's color, so glows and
    /// borders match.
    inactive: ?BorderColor = null,
};

/// The pointer.
pub const Cursor = struct {
    /// The cursor theme's name. null: an app drawing its own cursor theme names it, else not
    /// written.
    name: ?[]const u8 = null,
    /// The cursor's size in pixels. null: not written.
    size: ?u32 = null,
};

const std = @import("std");
const testing = std.testing;

test "a border color follows the worn theme's role, dimmed for an inactive role, or stays fixed" {
    const theme: kosm.Theme = .from(.{ .palette = .{ .black = kosm.hex("041c26"), .white = kosm.hex("a3c5cc"), .cyan = kosm.hex("2e9990") }, .mode = .dark });
    try testing.expectEqual(theme.roles.accent, (BorderColor{ .role = .accent }).resolve(theme));
    try testing.expectEqual(theme.variations.state.inactive.apply(theme.roles.accent), (BorderColor{ .inactive_role = .accent }).resolve(theme));
    try testing.expectEqual(kosm.hex("2e8799"), (BorderColor{ .color = kosm.hex("2e8799") }).resolve(theme));
}
