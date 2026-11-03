---
name: hexa-diagrams
description: Produces HexaBlock Suite's three required diagrams (assignment §4) as Mermaid sources plus exported SVG images in /docs. Its modes are class (main classes, generics, every relationship kind, layers and patterns), layers (the four Clean Architecture layers with inward dependency arrows, ports, adapters and a legend) and extensibility (the engine at the center, the variants around it, the extension points highlighted). Use it whenever a diagram is created, updated, exported or checked, whenever classes, layers or extension points change enough that a diagram is out of date, or when someone asks for "the class diagram", "the layer diagram", "the extensibility diagram" or to "update/export the diagrams", even if Mermaid isn't mentioned.
---

# hexa-diagrams

§4 asks for three diagrams, each as a high-resolution image in the README and as an editable source in `/docs` (DIA-01…04). The team chose Mermaid and SVG (D-21). This skill writes the sources, exports them and checks them; the owners of the README sections embed them.

| Mode | Source | Image | Embedded by |
|---|---|---|---|
| class | `docs/class-diagram.mmd` | `docs/class-diagram.svg` | `hexa-design-docs` (Architecture) |
| layers | `docs/layers-diagram.mmd` | `docs/layers-diagram.svg` | `hexa-design-docs` (Architecture) |
| extensibility | `docs/extensibility-diagram.mmd` | `docs/extensibility-diagram.svg` | `hexa-generic-engine-docs` (Generic Engine and `docs/EXTENSIBILITY.md`) |

## Why draw from the code

The jury compares the diagrams with the code. A diagram drawn from the design rather than the code drifts silently, so draw what the code contains. Add planned elements only when the team asks, with dashed lines and "planned" in the title, so nobody mistakes them for code.

## Shared conventions

- **One color per layer, the same in every diagram**, with a legend (§4.1, §4.2):

  | Layer | Fill |
  |---|---|
  | Domain (entities) | `#FFF2B3` |
  | Application (use cases) | `#F8C6C6` |
  | Interface adapters | `#C9EBC9` |
  | Frameworks and main | `#C6DDF8` |

- **Mermaid's limits, accepted in D-21:** generics go in the class name (`HexBoard~TCell~`) instead of UML template boxes; bounds aren't drawn (the README's Generic Engine section explains them); each class gets at most one stereotype (`<<interface>>` or `<<abstract>>`). The layer is shown by color, not by stereotype.
- **Names exactly as in the code**, including the `I` prefix and the `T` type parameters.

## Mode: class (DIA-01, §4.1)

- **Content.** The main classes of every layer: entities, use cases, ports, repositories, services, presenters. Leave out individual widgets. Show the generic types and how each variant instantiates them, for example `LinesRules --|> TurnTemplate~Color, PlacePiece, LinesState~`.
- **Relationships.** Use every kind §4.1 lists: inheritance `<|--`, implementation `<|..`, association `-->`, aggregation `o--`, composition `*--`, plus dependency `..>` where it helps.
- **Patterns.** Put the pattern role in a note, `note for HexBoard~TCell~ "Iterator: aggregate"`, using the same role names as the code's doc comments.
- **Layers.** Group classes with `namespace Domain { … }` blocks, or color them with `classDef` and `:::`.
- **Size.** If one diagram becomes unreadable, ask the team whether to split it (for example one diagram per layer). Splitting adds files, so the names are theirs to choose.

## Mode: layers (DIA-02 = ARC-06, §4.2)

Mermaid has no concentric circles, so nest subgraphs from the outside in:

```mermaid
flowchart TB
  subgraph Frameworks["Frameworks and main"]
    subgraph Adapters["Interface adapters"]
      subgraph Application["Application: use cases and ports"]
        subgraph Domain["Domain: entities and the generic engine"]
        end
      end
    end
  end
```

Inside each ring, show the main components. Draw the ports (interfaces) in the application ring, with the adapters that implement them in the adapters ring. Every dependency arrow points inward, toward the domain. Add a legend subgraph with the four colors.

## Mode: extensibility (DIA-03, §4.3)

Put `GameEngine` and its generic interfaces at the center and each variant as an extension around it. Label each edge with the interface the variant implements (`IGameRules`, `IVariantFactory`, `IScoringPolicy`, …). Highlight the extension points a fifth variant would implement with a distinct `classDef`, and keep them consistent with `docs/EXTENSIBILITY.md`.

## Exporting

From the repository root, with Node.js installed (the first run downloads a headless browser):

```bash
npx -y @mermaid-js/mermaid-cli@12.0.0 -i docs/class-diagram.mmd -o docs/class-diagram.svg
```

Repeat for each diagram. The version is pinned so every member renders the same way; change it only on purpose and for all three diagrams.

Then check the result:

1. Open each SVG (or the README preview) and confirm it renders: every class or node present, labels readable, and generics shown. Generics with several parameters are the most likely place for Mermaid to fail. If one does, try removing the spaces after the commas before simplifying the name.
2. Confirm every class in the diagram exists in the code, and every main class in the code appears.
3. Commit each `.mmd` together with its `.svg`, so the source and the image never disagree.

## Scope

This skill owns the files in the table. The sections that embed them belong to `hexa-design-docs` and `hexa-generic-engine-docs`. A diagram that reveals a design problem goes to `hexa-baseline-keeper`.
