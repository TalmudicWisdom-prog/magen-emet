# Design system

The visual language is a quiet academic reading room. Navy establishes hierarchy, warm ivory gives text contrast, and gold is used for the illustrated folio and shield. The shield contains a small six-pointed star. The drawing is decorative. All navigation has a text label or tooltip.

## Tokens and layout

[theme.dart](../lib/core/design/theme.dart) holds shared colors, typography, spacing, corner radius and module icon choices. [components.dart](../lib/core/design/components.dart) provides the responsive page, masthead mark, surface, headings, back control, empty states and icon tiles.

| Token | Use |
| --- | --- |
| Navy #192E40 | Primary ink, identity mark and dark banner |
| Gold #C4A26B | Decorative emphasis against navy |
| Ivory #F8F7F2 | Light page background |
| Edge #DEDDD4 | Light section boundaries |
| 14 logical pixels | Standard surface corner radius |
| 16 logical pixels | Base spacing and compact horizontal inset |
| 820–880 / 1240 logical pixels | Reading and directory width limits |

Home adapts from one to three columns according to available width. List mode offers a single-column alternative. The persistent bottom bar centers on larger displays. SafeArea protects the main screen and DisplayFeatureSubScreen avoids rendering across a hinge. A single unobstructed pane is used on a foldable device.

## Type and accessibility

Noto Serif Display sets headings. Noto Sans provides body text and supports Greek and Latin. Noto Serif Hebrew and Noto Sans Imperial Aramaic provide additional script coverage. The Flutter renderer also has a local Roboto fallback. Keep Hebrew and Greek combining marks intact on screen and in exported files. Original Hebrew and Aramaic passages use right-to-left layout. Embedded words retain Unicode bidirectional behavior.

The system text scaler is composed with the reader’s selected size, from 90% to 150%. Light, dark and system settings are persisted. Semantic headers, accessible action names, normal Material hit regions and keyboard-focusable controls support assistive technologies. Visible labels convey status independently of color. The first interface locale is English. Common labels use a localization delegate, and additional feature strings require extraction before translating the interface.

Verify changes at phone and tablet widths, with larger type and both color schemes. Check real-device TalkBack and VoiceOver behavior, very high operating-system scale factors, and hinge configurations during mobile validation.

## Evidence and interaction

Start with concise evidence and the title. Highlight exact words in bold on translucent gold and keep the wording readable without color. Paired passages use equal columns with at least 585 logical pixels of content width at standard scale. The threshold increases with type size. Smaller widths stack labeled passages. A selected category replaces the chip list. All categories or system Back restores the directory position.

Use inline expansions for argument, alternative readings, sources and cross-links. Study & notes holds personal writing, collections and record details. Keep the compact response and actions above the quoted panels during a live debate. Source links expose page numbers and an explicit original download.

The tutorial uses a scrollable tip region, spoken progress and a gold outline around the active control. It has no countdown. Preserve the ability to leave with Skip tutorial or a bottom tab. Check the semantic tree whenever adding a navigator so its route barrier cannot hide the instructions.
