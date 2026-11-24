---
name: hexa-diagrams
description: Produces HexaBlock Suite's required diagrams (assignment §4) as Mermaid sources plus high-resolution PNG images in docs/diagrams. Its modes are class (the full class diagram, plus smaller diagrams split by area and one per variant, with generics written Name~T~, every relationship kind, layers and patterns), layers (the four Clean Architecture layers with inward dependency arrows, ports, adapters and a legend) and extensibility (the engine at the center, the variants around it, the extension points highlighted). Use it whenever a diagram is created, updated, rendered or checked, whenever classes, layers or extension points change enough that a diagram is out of date, or when someone asks for "the class diagram", "the layer diagram", "the extensibility diagram", "the sequence diagram" or to "update/render the diagrams", even if Mermaid isn't mentioned.
---

# hexa-diagrams

§4 asks for three diagrams, each as a high-resolution image in the README and as an editable source in `/docs` (DIA-01…04). On 2026-11-11 the team moved back to Mermaid sources with PNG images rendered by the pinned Mermaid CLI; the README's Architecture section gives the reasons. This skill writes the sources, renders them and checks them; the owners of the README sections embed them.

Everything lives in `docs/diagrams/`: each `<name>.mmd` has its `<name>.png` beside it, and every render uses the shared config `mermaid-config.json`.

| Mode | Sources | Embedded by |
|---|---|---|
| class | `class-diagram.mmd` (full reference), `engine`, `variants`, `states`, `rules`, `moves`, `board` and one per variant (`lines`, `fit`, `merge`) | `hexa-design-docs` (Architecture) |
| layers | `layers-diagram.mmd` | `hexa-design-docs` (Architecture) |
| extensibility | `extensibility-diagram.mmd` | `hexa-generic-engine-docs` (Generic Engine and `docs/EXTENSIBILITY.md`) |

## Why draw from the code

The jury compares the diagrams with the code. A diagram drawn from the design rather than the code drifts silently, so draw what the code contains. Add planned elements only when the team asks, with dashed lines and "planned" in the title, so nobody mistakes them for code.

## Shared conventions

- **One question per diagram, about 12–15 classes at most.** Split a diagram that grows past that. The full class diagram is the one exception: it is the reference, grouped into one package per area.
- **Members only on the classes the diagram is about.** Classes from other areas appear as plain name boxes. No private fields in overview diagrams. Full parameter lists only where the signature is the point.
- **Generics as `Name~T~`** (`class Board~TCell~`), which Mermaid renders as `Board<TCell>` in class diagrams. In a flowchart label write `&lt;TCell&gt;` instead, because `~` is not converted there, and avoid `~` in edge labels (write "Piece of Color"). In each variant diagram, show the binding, for example `LinesRules` extending `TurnTemplate~Color, PlacePiece, LinesState~`, so it is visible how each variant instantiates the engine (§4.1).
- **One shared config,** `docs/diagrams/mermaid-config.json`, passed to the Mermaid CLI by the render script. It holds the base theme in the domain yellow, the font and the layout. Do not copy styling into a source, except the layer colours of the layers and extensibility diagrams, which the source applies with `classDef`:

  | Layer | Fill |
  |---|---|
  | Domain (entities) | `#FFF2B3` |
  | Application (use cases) | `#F8C6C6` |
  | Interface adapters | `#C9EBC9` |
  | Frameworks and main | `#C6DDF8` |

- **Every title carries the last-updated date,** in the front matter: `---
title: Engine and context - updated 2026-11-11
---`.
- **Names exactly as in the code**, including the `I` prefix and the `T` type parameters.

## Mode: class (DIA-01, §4.1)

- **Diagrams.** one per area (`engine`, `variants`, `states`, `rules`, `moves`, `board`), one per variant (`lines`, `fit`, `merge`) and `class-diagram.mmd` with everything. The team dropped the sequence diagrams on 2026-11-12. Update a diagram only when the team asks for it.
- **Content.** The main classes of every layer: entities, use cases, ports, repositories, services, presenters. Leave out individual widgets.
- **Relationships.** Use every kind §4.1 lists: inheritance `<|--`, implementation `<|..`, association `-->`, aggregation `o--`, composition `*--`, plus dependency `..>` where it helps. Mark stereotypes with `<<interface>>`, `<<abstract>>` and `<<factory>>` inside the class body.
- **Patterns.** Put the pattern role as a stereotype inside the class box, using the same role names as the code's doc comments: `class GameSession { <<State context · Observer subject>> }`. Mermaid shows one annotation per class, so join roles, and the `interface`, `abstract` or `factory` mark, with " · ": `<<interface · Strategy>>`. No notes: the diagrams carry no explanatory text, because the README and the doc comments explain.
- **Layers.** Group classes with `namespace` blocks; colour them with the layer colours (`cssClass`/`classDef`).

## Mode: layers (DIA-02 = ARC-06, §4.2)

Draw a `flowchart` with nested `subgraph` blocks, from the outside in: frameworks and main, interface adapters, application, domain. Inside each ring, show the main components. Draw the ports (interfaces) in the application ring, with the adapters that implement them in the adapters ring. Every dependency arrow points inward, toward the domain.

## Mode: extensibility (DIA-03, §4.3)

Put `GameEngine` and its generic interfaces at the center and each variant as an extension around it. Label each edge with the interfaces the variant implements. Highlight the extension points a fifth variant would implement (`classDef` with fill `#FFD27F` and a thick border), and keep them consistent with `docs/EXTENSIBILITY.md`.

## Rendering

Rendering needs Node.js. The pinned Mermaid CLI (`@mermaid-js/mermaid-cli@12.0.0`) is run through `npx`; the first run downloads it and a headless Chrome. It is a documentation tool, not a code dependency.

From the repository root, run `bash tools/render-diagrams` for every `docs/diagrams/*.mmd`, or name some, for example `bash tools/render-diagrams lines layers-diagram`. Each PNG lands beside its source, rendered with `mermaid-config.json`. The CLI fits a PNG to an 800px page, which would shrink a wide diagram until its text can't be read, so the script first renders an SVG to read the diagram's natural width and then draws the PNG at that width, at scale 2, so every image has the same text size. The headless Chrome draws nothing past about 16,000px, so a diagram wider than that at scale 2 (today only the full class diagram) is drawn at scale 1 instead; at scale 2 most of its PNG came out blank.

The version is pinned so every member renders the same way; change it only on purpose, in the script.

Then check the result:

1. Open each PNG and confirm it rendered: an error renders as an image of a stack trace, not as a diagram. Every class or node is present, labels are readable and generics are shown.
2. Confirm every class in a diagram exists in the code, and every main class in the code appears in the full class diagram.
3. Commit each `.mmd` together with its `.png`, in the same commit as any change that affects the diagram, so the source and the image never disagree.

## Scope

This skill owns `docs/diagrams/` and `tools/render-diagrams`. The sections that embed the diagrams belong to `hexa-design-docs` and `hexa-generic-engine-docs`. A diagram that reveals a design problem goes to the team.
