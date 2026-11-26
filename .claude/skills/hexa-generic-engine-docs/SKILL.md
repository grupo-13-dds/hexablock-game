---
name: hexa-generic-engine-docs
description: Writes and checks the README's Generic Engine section and docs/EXTENSIBILITY.md for HexaBlock Suite. That means the engine's generic types and parameters, the justification of every bound (GEN-06), how each variant instantiates the engine, the step-by-step guide to adding a fifth variant with real class names (GEN-07), and where small rule changes go (GEN-08). Use it whenever generic types, bounds, variant instantiations or extension points change, when someone asks "how would we add a fifth variant?", "why this bound?" or "where would a new board size go?", when preparing the defense's live extensibility question, or when EXTENSIBILITY.md is created or reviewed, even if the file isn't named.
---

# hexa-generic-engine-docs

§2 of the assignment grades one engine, not several games, and at the defense the jury will ask the team, live, how it would add a fifth variant. These two documents are the written answer. They must name real classes and files, and the team must be able to walk through them without notes.

## Rules for both documents

- **Real names only.** Every class, interface and file named exists in the code, linked by relative path. Until a part exists, mark it "planned" and ask the team for its name. Don't present planned names as code.
- **Same vocabulary as the code:** the type parameters `TCell`, `TMove`, `TState`, `TPiece`, the interface names with the `I` prefix, and the engine's extension points.
- **Diagram.** Embed `docs/diagrams/extensibility-diagram.png` (from `hexa-diagrams`) in both documents, with a link to its `.mmd` source.

## README: Generic Engine section

1. **The generic types**, one line each: `Board<TCell>`, `IGameRules<TCell, TMove, TState>`, `GameEngine<TCell, TMove, TState>`, `IPieceSource<TPiece>`, `IScoringPolicy<TState>`, `IProgressModel` and `IGameVariantFactory<TCell, TMove, TPiece, TState, TSession>`, as named in the code.
2. **What each type parameter means:** the content of a cell, a move, a match's state, a level's data, a piece.
3. **Every bound and why (GEN-06).** §3.1 requires the README to justify each bound. For each one, say which capability the engine needs from the type and where it uses it. For example: `TState extends IGameState<TCell, TState>` because the engine clones states and reads their board and score. Check every type parameter for a reason it should *not* be bounded, as the team asked. Diagrams can't show bounds, so this section is where they're explained.
4. **How each variant instantiates the engine:** a table with one row per variant giving its `TCell`, `TMove`, `TPiece`, `TState`, rules, scoring, piece source and factory, checked against the code.
5. **A link to `docs/EXTENSIBILITY.md`**, and the extensibility diagram.

## docs/EXTENSIBILITY.md

Use this outline:

```markdown
# Extending HexaBlock Suite

## What a variant is
<one paragraph: an instantiation of the generic engine plus one factory>

## Adding a fifth variant
<numbered steps, each naming the file to create and the interface it implements>

## What you don't touch
<the files a new variant must not modify, with links>

## Small rule changes
<a table: change → where it goes → why the engine doesn't change>

## Extension points
<a table: interface → what a variant supplies>
```

- **Adding a fifth variant (GEN-07).** Use the assignment's own example, Hexa Fill ("paint cells with constraints"), and give the files in creation order: the domain folder for the variant; its cell, move and state types (the state implements `IGameState<TCell, TState>`); its rules, extending `TurnTemplate`; its scoring policy and progress model, or a reuse of existing ones; its factory implementing `IGameVariantFactory`; its level reader and level files if it has levels; in the adapters its view model with its view-model mapper and its screen's input with its input mapper; its screen; and the one place in `main` that registers the factory, with its active-match slot.
- **What you don't touch.** At least `GameEngine`, `Board`, the generic use cases, the other variants and the shared screens. If adding a variant really does require editing one of these, the document must not hide it. Report it to the team as a design problem.
- **Small rule changes (GEN-08).** Cover the three the jury may propose: a new board size (configuration or level data), a different scoring policy (a new `IScoringPolicy` or a decorator over one) and a new piece shape (the piece catalog or level file). Each row names the class or file that changes.
- **Walk it before delivery.** Follow the steps against the code, or try them on a throwaway branch, and fix the document wherever reality differs.

## Scope

- `hexa-new-variant` is deferred: it is built only if the team wants these steps automated, and until then this document is the guide. If it is built, the two must agree, and this document is the reference.
- README structure is `hexa-readme-structure`'s, and the diagrams are `hexa-diagrams`'.
