---
name: hexa-diagrams
description: Produces HexaBlock Suite's required diagrams (assignment §4) as PlantUML sources plus high-resolution PNG images in docs/diagrams. Its modes are class (the full class diagram, plus smaller diagrams split by area and one per variant, with generics in UML template notation, every relationship kind, layers and patterns), layers (the four Clean Architecture layers with inward dependency arrows, ports, adapters and a legend) and extensibility (the engine at the center, the variants around it, the extension points highlighted). Use it whenever a diagram is created, updated, rendered or checked, whenever classes, layers or extension points change enough that a diagram is out of date, or when someone asks for "the class diagram", "the layer diagram", "the extensibility diagram" or to "update/render the diagrams", even if PlantUML isn't mentioned.
---

# hexa-diagrams

§4 asks for three diagrams, each as a high-resolution image in the README and as an editable source in `/docs` (DIA-01…04). On 2026-11-09 the team replaced D-21 (Mermaid and SVG) with PlantUML sources and PNG images; the README's Architecture section gives the reasons, and `AI_USAGE.md` entry 51 records the change. This skill writes the sources, renders them and checks them; the owners of the README sections embed them.

Everything lives in `docs/diagrams/`: each `<name>.puml` has its `<name>.png` beside it, and every source includes `style.iuml`.

| Mode | Sources | Embedded by |
|---|---|---|
| class | `class-diagram.puml` (full reference), `overview.puml`, the per-area diagrams, one per variant | `hexa-design-docs` (Architecture) |
| layers | `layers-diagram.puml` | `hexa-design-docs` (Architecture) |
| extensibility | `extensibility-diagram.puml` | `hexa-generic-engine-docs` (Generic Engine and `docs/EXTENSIBILITY.md`) |

## Why draw from the code

The jury compares the diagrams with the code. A diagram drawn from the design rather than the code drifts silently, so draw what the code contains. Add planned elements only when the team asks, with dashed lines and "planned" in the title, so nobody mistakes them for code.

## Shared conventions

- **One question per diagram, about 12–15 classes at most.** Split a diagram that grows past that. The full class diagram is the one exception: it is the reference, grouped into one package per area.
- **Members only on the classes the diagram is about.** Classes from other areas appear as plain name boxes. No private fields in overview diagrams. Full parameter lists only where the signature is the point.
- **Generics in UML template notation** (`class HexBoard<TCell>`). In each variant diagram, show the binding, for example `LinesRules` extending `TurnTemplate<Color, PlacePiece, LinesState>`, so it is visible how each variant instantiates the engine (§4.1).
- **One shared style file,** `docs/diagrams/style.iuml`, included with `!include style.iuml`. It holds one colour per Clean Architecture layer with the legend, `hide empty members`, the font, the arrow style and the 2x resolution (`skinparam dpi 192`):

  | Layer | Fill |
  |---|---|
  | Domain (entities) | `#FFF2B3` |
  | Application (use cases) | `#F8C6C6` |
  | Interface adapters | `#C9EBC9` |
  | Frameworks and main | `#C6DDF8` |

- **Every title carries the last-updated date,** for example `title Engine and context - updated 2026-11-09`.
- **Names exactly as in the code**, including the `I` prefix and the `T` type parameters.
- **Avoid `skinparam linetype ortho` on large diagrams.** If Graphviz fails on a large diagram (a `DotPath` error in the PNG), use `!pragma layout elk`.

## Mode: class (DIA-01, §4.1)

- **Diagrams.** `overview.puml` (packages and key interfaces, no members), one per area (for example the engine, the variant abstractions, the board and geometry), one per variant, and `class-diagram.puml` with everything.
- **Content.** The main classes of every layer: entities, use cases, ports, repositories, services, presenters. Leave out individual widgets.
- **Relationships.** Use every kind §4.1 lists: inheritance `<|--`, implementation `<|..`, association `-->`, aggregation `o--`, composition `*--`, plus dependency `..>` where it helps.
- **Patterns.** Put the pattern role in a note, `note top of HexBoard : Iterator: aggregate`, using the same role names as the code's doc comments.
- **Layers.** Group classes with `package` blocks; colour them with the style's layer colours.

## Mode: layers (DIA-02 = ARC-06, §4.2)

Nest packages from the outside in: frameworks and main, interface adapters, application, domain. Inside each ring, show the main components. Draw the ports (interfaces) in the application ring, with the adapters that implement them in the adapters ring. Every dependency arrow points inward, toward the domain.

## Mode: extensibility (DIA-03, §4.3)

Put `GameEngine` and its generic interfaces at the center and each variant as an extension around it. Label each edge with the interfaces the variant implements. Highlight the extension points a fifth variant would implement (the style's `$EXTENSION` colour with a bold border), and keep them consistent with `docs/EXTENSIBILITY.md`.

## Rendering

Rendering needs Java and the pinned PlantUML jar, which includes the Graphviz part it needs. The jar is a documentation tool, not a code dependency, and is git-ignored:

1. Download `plantuml-1.2024.7.jar` from https://github.com/plantuml/plantuml/releases/download/v1.2024.7/plantuml-1.2024.7.jar into `tools/plantuml/`.
2. From the repository root, run `bash tools/render-diagrams`. It renders every `docs/diagrams/*.puml` to a PNG beside it, with `-DPLANTUML_LIMIT_SIZE=32768` so the full class diagram isn't clipped.

The version is pinned so every member renders the same way; change it only on purpose, for every diagram and in the script.

Then check the result:

1. Open each PNG and confirm it rendered: an error renders as an image of a stack trace, not as a diagram. Every class or node is present, labels are readable and generics are shown.
2. Confirm every class in a diagram exists in the code, and every main class in the code appears in the full class diagram.
3. Commit each `.puml` together with its `.png`, in the same commit as any change that affects the diagram, so the source and the image never disagree.

## Scope

This skill owns `docs/diagrams/` and `tools/render-diagrams`. The sections that embed the diagrams belong to `hexa-design-docs` and `hexa-generic-engine-docs`. A diagram that reveals a design problem goes to the team.
