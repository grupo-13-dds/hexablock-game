# Design decisions

The decisions the team took on the design of HexaBlock Suite, with the alternatives considered and the trade-off accepted. The teacher asked that every pattern choice say why it was used and whether a better option existed; the README's Design Patterns section links here for that.

Numbering continues the team's earlier design baseline (D-01…D-29, deleted on 2026-11-04; its decisions now live in the code, `docs/requirements.md` and `AI_USAGE.md`). Entries are never renumbered. A decision that replaces another says so.

## D-30. PlantUML for all diagrams, replacing D-21 (2026-11-09)

**Decision.** Every diagram is a PlantUML source (`.puml`) in [`docs/diagrams/`](diagrams/), rendered to a PNG at twice the normal resolution by [`tools/render-diagrams`](../tools/render-diagrams). Every source includes the shared [`style.iuml`](diagrams/style.iuml): one colour per Clean Architecture layer with its legend, the fonts and the arrows.

**Replaces** D-21 (Mermaid sources exported to SVG), recorded in the deleted baseline and in `AI_USAGE.md` entry 19.

**Why.**
- §4.1 asks for generics in UML template notation. PlantUML draws `HexBoard<TCell>` as UML does; Mermaid could only write `HexBoard~TCell~` in the class name.
- One tool draws every diagram: class, layers and extensibility.
- The sources are text, so they are reviewed in pull requests like code.

**Alternatives considered.**
- *Keep Mermaid.* It renders on GitHub without a tool, but it has no template notation, and its layout of the 150-relationship class diagram had to be read zoomed in (entry 19).
- *draw.io.* Its files are XML edited by hand in a GUI, so a change can't be reviewed as text.

**Trade-off accepted.** Rendering needs Java and the pinned PlantUML jar, a documentation tool outside the code (it is git-ignored in `tools/plantuml/`; the `hexa-diagrams` skill gives its download URL). PNGs don't render on GitHub from source, so each PNG is committed beside its source.
