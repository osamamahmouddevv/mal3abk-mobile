# Home entrance motion storyboard

This choreography runs once when Home is first entered in a fresh app session.
Returning to Home must restore scroll position and must not replay the entrance.

| Element | Delay | Duration | Curve | Transform and purpose |
|---|---:|---:|---|---|
| Header | 0 ms | 260 ms | `standard` | Fade in while moving down 8 logical pixels into place. Establishes location and communication actions first. |
| Search card | 60 ms | 420 ms | `emphasizedDecelerate` | Fade in, rise 18 logical pixels, and scale from 0.96 to 1. A separate shadow overlay fades in to imply the shadow growing without animating elevation. |
| Search headline | 150 ms | 260 ms per word | `standard` | Reveal words in reading order with opacity and a 6-pixel upward settle. Keep the phrase understandable throughout. |
| Date, time, and format chips | 270 ms | 260 ms each | `emphasizedDecelerate` | Fade and scale from 0.96 to 1, staggered by 40 ms in RTL reading order. Cap the stagger at eight items. |
| Search CTA | 470 ms | 260 ms | `snappy` | Fade and rise 8 logical pixels; settle with a restrained spring. It is the final entrance and remains tappable throughout. |
| CTA shine | 760 ms | 600 ms | `standard` | One subtle opacity/transform sweep after the CTA lands; never repeat on tab return. |
| CTA idle emphasis | After shine | 2,400 ms cycle | `standard` | Barely visible opacity-only breathing glow. Stop while off-screen and disable under Reduce Motion. |

Below-the-fold sections do not participate in this entrance. Each section reveals
once when at least 20% enters the viewport. Skeletons use the final content's
exact geometry; replacement is an opacity crossfade with 40 ms sibling stagger.

## Motion constraints

- Animate transform and opacity only during the Home entrance. Shadow growth is
  represented by an opacity-only shadow layer, avoiding animated elevation.
- Keep entrance effects interruptible and preserve pointer input during motion.
- Mirror all horizontal motion for RTL; vertical movement is unchanged.
- Under Reduce Motion, omit scale, travel, shine, and breathing; use a 120 ms
  opacity fade only.
- Do not stagger more than eight siblings. Do not use the bouncy spring here.
