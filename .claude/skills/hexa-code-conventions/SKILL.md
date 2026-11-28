---
name: hexa-code-conventions
description: HexaBlock Suite's conventions for Dart code under packages/ and the app. They cover naming (I prefix on interfaces, T plus role for type parameters, snake_case files), one main type per file, class modifiers that favor composition, immutable values and clonable mutable states, the pattern role in doc comments, and citing AI-provided or third-party algorithms (AI-02). It also requires asking the team before introducing any new name. Use it whenever HexaBlock Dart code is written, reviewed or renamed, for example a new class, interface, file, folder or type parameter, a question like "is this name right?" or "why snake_case?", a review of the team's code, or a borrowed algorithm such as a random generator, even if conventions aren't mentioned.
---

# hexa-code-conventions

The team writes HexaBlock's code; Claude explains and reviews it. This skill is the yardstick for both. When reviewing, report each deviation with the convention it breaks and let the team decide; don't rewrite their code unless they ask.

## Why these conventions

The defense grades whether the team can explain its generics, patterns and layers (§7.1). Code that reads like the assignment helps: the `I` prefix and `T` names match §3.1, pattern roles stated in comments make the README's pattern table checkable, and clonable states with immutable values inside are what make Prototype and undo simple. Naming is the team's own: they defend the names, so they choose them.

## Naming

| What | Convention | Source |
|---|---|---|
| Interfaces | `I` prefix: `IShape`, `IGameRules`, `IUseCase` | team decision |
| Type parameters | `T` plus the role: `TCell`, `TMove`, `TState`, `TPiece`, `TInput`, `TOutput` | team decision |
| Classes, enums, extension types | UpperCamelCase | Effective Dart |
| Members, variables, parameters | lowerCamelCase | Effective Dart |
| Files and folders | snake_case, named after the main type: `IShape` → `i_shape.dart`, `Board<TCell>` → `board.dart` | Effective Dart, the `file_names` lint |
| Identifiers and comments | English | Course rule (README and commits in English, §6) |

Snake_case file names are Dart's convention, not a compiler rule. Effective Dart asks for them because some file systems ignore case while import URIs don't, and the `file_names` lint in `package:lints` (which the domain's `analysis_options.yaml` uses) flags anything else. Classes stay UpperCamelCase inside those files.

**Ask before naming.** Any new name (class, interface, file, folder, package, type parameter) is the team's choice. Offer two or three options with one recommended, and prefer the assignment's names when one fits (§3.1 says its names are indicative). Applying an agreed rule to an existing name, such as the `I` prefix, isn't a new name. Names that change the design are the team's decision.

## Files and folders

- Domain code lives in `packages/domain/lib/<folder>/`, with no `lib/src/`. The folders are `contracts`, `capabilities`, `geometry`, `board`, `engine`, `shared` and `variants/<name>`. `hexa-clean-architecture-check` checks their import order.
- One main public type per file. Small private helpers it alone uses may share the file.
- Tests mirror `lib/` under `test/`; their conventions belong to `hexa-test-conventions`.

## Classes

- **Interfaces** are `abstract interface class`, so they can be implemented but not extended. This is the team rule of composition over inheritance.
- **Concrete classes** are `final class` unless the design asks for extension. The only classes meant to be extended are `TurnTemplate`, the Template Method of §3.3, `ScoringPolicyDecorator`, the Decorator base of the scoring policies, and `UseCaseDecorator`, the Decorator base of the use cases in `packages/application`. All three are `abstract base class`.
- **Boards, stacks and game states are mutable and implement `IClonable<T>`;** code that keeps a copy (undo, previews, iterators) clones first. This is how the code does Prototype and undo. **Coordinates, shapes, pieces and small values stay immutable:** `final` fields, and operations such as `rotated` return a new object.
- **Value objects** (`HexCoord`, the IDs) override `==` and `hashCode`, or are extension types, so they can be map keys.
- **Constructors take abstractions.** A class receives its ports and strategies. Only `main` chooses which factory, repository, adapter and aspect is used; a factory builds its own products and scoring decorators, and a use case builds domain entities but receives every other use case, repository and adapter.
- **No language shortcuts, only SOLID design** (`AGENTS.md`, hard rule 7). A case the design must handle gets a type, not a language trick: an always-present collaborator with a Null Object (`NoRandom`) instead of a nullable one, and a value that is only sometimes there with `Optional<T>` and its `fold` (never an `isPresent`/`value` check); a named concept instead of a positional record read through `$1`/`$2`; an interface every implementation can honour instead of a type check (`is`) or an override that narrows a return type.
- **Parameters ask only for what they use** (`AGENTS.md`, hard rule 8). Pass the field, not the object that holds it (`MergeRules(super.scoring, this._directions, {int target = 2048})`, not a whole `MergeTile` read for its number), and give a parameter a default value instead of making it nullable to mean "use the default".

## Doc comments

- Every public type gets a `///` comment that says what it is, in one sentence a teammate can repeat at the defense.
- A type that plays a role in a design pattern says so in its comment, one line per pattern, in this form:

  ```dart
  /// A set of hex coordinates: a board outline, a level figure or a piece
  /// footprint.
  ///
  /// Composite pattern: the component. Leaves and composites answer the same
  /// questions, so callers never ask which kind of shape they hold.
  abstract interface class IShape {
  ```

  `hexa-design-docs` links the README's pattern table to these comments, so the pattern and role names must match the names in the assignment's §3.3.

## Citations (AI-02)

Any non-trivial algorithm, formula or explanation that came from an AI tool, a website, a book or another project gets a comment where it's used (§7.3; copying without citing is plagiarism under §9):

```dart
// mulberry32 pseudo-random generator.
// Source: <URL or reference>. Suggested by Claude (Opus 5.5); reviewed and tested by the team.
```

Name the original source, not only the AI. If nobody knows the original source, say so in the comment and ask the team to find it before delivery. `hexa-ai-usage-log` records the session in which the AI supplied it.

## Reviewing

1. Run `dart analyze` in the package. The `analysis_options.yaml` uses `package:lints` with strict casts, inference and raw types; fix nothing yourself.
2. Read the changed files against the sections above.
3. Report each deviation as: file and line, the convention, and why it matters. Group naming questions separately, as choices for the team.

Layer boundaries are `hexa-clean-architecture-check`'s job, and test style is `hexa-test-conventions`'.
