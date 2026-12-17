# kosm_look

Looks as plain data. A look holds every design decision of a kosmos: a theme, fonts, and the
design values (rounding, borders, gaps, padding, shadow, glow, blur, cursor, icons). It knows no
app, so any app reads it: `kosm_base` hands it to every desktop app, and a project's app (a
site's Starlight theme) reads the same look. This package depends only on `kosm`.

```zig
const kosm = @import("kosm");
const kosm_look = @import("kosm_look");

pub const look: kosm_look.Look = .{
    .theme = .from(.{ .palette = .{ .black = kosm.hex("041c26"), .white = kosm.hex("a3c5cc"), .cyan = kosm.hex("2e9990") }, .mode = .dark }),
    .fonts = .{ .families = &.{ "Maple Mono", "Noto Sans" }, .size = 13 },
    .values = .{ .rounding = 10, .padding = 10 },
};
```

A look of its own lives in a package, `kosm_<look>` (what projects pin). The changes it makes
to single apps of the official base, beyond what the look says, live in `kosm_<look>_base`,
which depends on it and on `kosm_base`.

`Look.default` is the literal look: pure black, white and hues (`#ff0000`, ...), monospace at
13, square corners, every other value the program's own.

## Look

| Field | Meaning |
|---|---|
| `theme` | the colors every app is built from |
| `fonts` | the fonts below |
| `values` | the design values below; default: none set |

## Fonts

| Field | Meaning |
|---|---|
| `families` | family names in fallback order; the first is the main font. Empty: only sizes are handed out, so each program keeps its font |
| `size` | the size in points |
| `deltas.large` | points added for short text read at a glance (a which-key menu); default +3 |
| `deltas.small` | points added for secondary text; default -4 |
| `deltas.heading` | points added for the largest headings; default +12 |
| `deltas.subheading` | points added for second-level headings; default +3 |

`fonts.plus(delta)` is the size of text with that role, `fonts.wholePlus(delta)` the same in
whole points.

## Values

A value left null is not written, so each program's own default applies. Which app takes which
value is up to the app; `kosm_base`'s README lists its apps for each.

| Field | Meaning |
|---|---|
| `border_size` | width of borders and frames in pixels |
| `borders.active` | the focused window's border and the frame of menus and notifications: `.{ .role = .accent }` follows the worn theme, `.{ .inactive_role = .secondary }` follows it dimmed through its `state.inactive`, `.{ .color = ... }` is fixed; null: each app's accent |
| `borders.inactive` | unfocused windows' borders, as `borders.active`; null: derived from `borders.active` through the theme's `state.inactive` |
| `rounding` | corner radius in pixels |
| `rounding_power` | how round corners are, 2 a circle's curve, higher nearer a square |
| `gaps.inner`, `gaps.outer` | space between windows, and between windows and the screen's edges, in pixels |
| `padding` | space between content and its window's edge, in pixels |
| `shadow.enabled` | whether windows cast shadows at all, apart from how far |
| `shadow.range`, `shadow.render_power` | how far shadows reach in pixels, and how fast they fade (1 to 4) |
| `shadow.active`, `shadow.inactive` | the shadows' colors, as `borders.active`; null inactive: the active one dimmed; both null: each app's own |
| `glow.enabled` | whether windows glow at all, apart from how far; null: worn with a picture's traits, on when the picture glows |
| `glow.range`, `glow.render_power` | how far a glow inside windows reaches, and how fast it fades |
| `glow.active`, `glow.inactive` | the glow's colors, as `borders.active`; null: the borders' colors |
| `blur.enabled`, `blur.size`, `blur.passes` | whether translucent windows blur what is behind them, how far in pixels, and how many passes; translucency itself is the theme's `background_alpha` |
| `cursor.name`, `cursor.size` | the cursor theme and its size in pixels; null name: an app drawing its own cursor theme names it |
| `icon_theme` | the icon theme's name; null: an app drawing its own icon theme names it |

## A look from traits

A theme taken from an image carries the image's traits (`kosm.Traits`: how busy, soft, glowing,
flat, blurry it is, and how opaque a window must be at each blur for text to read).
`look.fromTraits(theme, mapping)` wears `look` in that theme and derives its translucency and
values from the traits; `look.fromImage(image, options, mapping)` does the same with the theme
taken from `image` (a `kosm.Image` in the kosmos' `Params`) as `options` (`kosm.Image.Options`)
says. A theme without traits keeps the look's values. Fonts and every value not derived stay
the look's; assign any value afterwards to override it.

Each value of `Mapping` is a `Rule`: the traits in `from` (a `Mix`, one optional `Contributor`
per trait with its `weight` and the trait values `low` and `high` its part rises between,
`Mapping.rising` or `Mapping.falling`) averaged by weight, bent by `curve` (a
`kosm.Curve.Bezier`, straight by default) and placed within `range` (`n..n` pins the value).

| Field | Derived value, default mix and range |
|---|---|
| `alpha` | the theme's `background_alpha`: higher for busy, lower for flat or blurry pictures, 0.6..1; raised, at most to the max, until text reads at the strongest blur in range |
| `blur_size`, `blur_passes` | ranges, not rules: the least blur at which text reads at that alpha; 0..10 and 2..4 |
| `rounding` | rounder for softer and blurrier pictures, square for crisp ones; 0..16 |
| `rounding_power` | nearer a square for crisper pictures, 2 a circle; 2..4 |
| `gaps_inner`, `gaps_outer` | smaller for busier pictures; 2..6 and 4..12 |
| `border_size` | thinner for softer pictures; 1..3 |
| `padding` | roomier for softer pictures; 6..14 |
| `shadow_range`, `shadow_render_power` | wider and slower to fade for softer pictures; 4..20 and 2..4 |
| `glow_range`, `glow_render_power` | wider and slower to fade the more the picture glows; 0..15 and 2..4; a range above 0 also turns `glow.enabled` on, and 0 off, unless the look sets it |
| `glow_color` | `bool`: `glow.active` takes the color of what glows in the picture, `glow.inactive` following it; default false, so glows match the borders |

# ☦

```
   Ὤ
 Ὁ   Ν
Ι̅Ϲ̅ │ Χ̅Ϲ̅
───┼───
ΝΙ │ ΚΑ
   ☦
```

Εἰς δόξαν τοῦ Θεοῦ<br>
*To the glory of God*

Τῇ Ὑπεραγίᾳ Θεοτόκῳ δόξα<br>
*Glory to the Most Holy Theotokos*

Δόξα τῷ Θεῷ πάντων ἕνεκεν<br>
*Glory to God for all things*

ΑΜΗΝ

☦
