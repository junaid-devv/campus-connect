# Campus Connect UI guide

The supplied references establish a cool grey campus interface, deep teal controls, mint selection states, dark ink typography, compact cards, and line icons. The gate logo in `assets/images/campus-connect-logo.png` is shared by the wordmark, detail bars and launcher icon generator.

| Element | Treatment |
| --- | --- |
| App background | Cool grey `#F2F4F7` |
| Primary action | Teal `#00675D` with a white label |
| Feature emphasis | Deep teal `#005A51` on the next-class card |
| Selection | Mint `#D9EDE7` with dark teal text |
| Text | Dark navy `#11182B`, muted labels `#505967` |
| Cards | Near-white surface `#FBFCFD` with a thin border |
| Navigation | Home, Timetable, Lost & Found, Events and Papers. The account button provides access to Profile and Help & Feedback. |

`CampusBody`, `CampusWordmark`, `CampusLogo`, detail app bars, button themes, inputs, chips, and status components share a single Material 3 theme. Keep the logo consistent when adding another route. Use the section next-class display and event or item imagery only where the content supports them. Forms scroll on small screens and list pages provide loading, empty and retry states.

Account screens use email/password until an official registration-to-account mapping is confirmed. The student explicitly selects their section. Guest calls to restricted actions show the shared sign-in sheet.

## Gate logo source

The 1,254 × 1,254 transparent PNG was redrawn from the supplied gate image with built-in ImageGen in image-edit mode.

```text
Use case: logo-brand. Redraw the attached Campus Connect gate emblem as a sharp, production-quality app mark. Faithfully preserve its front-facing symmetrical silhouette: a shallow domed canopy with a tiny finial, taller central gateway with a pointed opening, two slim shorter pilasters, and a low horizontal plinth. Simplify the blurry interior to a few clean, sturdy architectural lines that remain readable at 24 pixels. Flat solid deep campus teal (#00675D), smooth clean edges. Center the gate on a square transparent canvas with about 9% clear padding on each side along its widest dimension and balanced vertical whitespace. The openings and background must be transparent. Output the emblem alone. Omit text, gradients, shadows, texture, borders, and badges.
```
