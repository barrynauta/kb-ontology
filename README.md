# kb — a slim core ontology for a personal knowledge base

Namespace: `https://ns.nauta.be/kb#` · prefix `kb:` · version 0.2 · licence [CC BY 4.0](LICENSE)

A small vocabulary for giving a personal, LLM-maintained knowledge base of markdown files some
structure: **people, organisations, projects, conversations, messages, events, todos and
decisions**, with provenance throughout, so that "why is this on my list?" always has an answer.

It is published **as inspiration**. Copy it, adapt it, extend it under your own namespace.
Nothing here needs to resolve for your own knowledge base to work.

## Design principles

- **Reuse first, slim core.** Classes are subclasses of FOAF, schema.org, W3C ORG, SIOC,
  ActivityStreams and PROV-O; `kb:` only adds the glue those vocabularies lack.
- **Types live in frontmatter.** Each markdown file declares `type:` and links by id, so a search
  index with metadata filters can use the model before any RDF is produced.
- **One conversation class, typed by channel.** Email, meetings (with transcripts), messaging,
  calls and AI chats are all `kb:Conversation` with a `kb:channel`, not five classes.
- **Todos stay lines on a board.** Each line gets a stable block id so decisions, messages and
  projects can point at it.
- **Provenance everywhere.** Todos and decisions point back with `kb:source` to the
  conversation or message they came from.
- **Controlled values as SKOS.** Channels, Eisenhower priorities, relations to the owner and
  statuses are concept schemes you can extend.
- **Publish the model, never the data.** Instance data lives under a private base URI.

## Classes

| Class | Builds on | For |
|---|---|---|
| `kb:Person` | `foaf:Person`, `schema:Person` | you, your people, public figures (`kb:relation`) |
| `kb:Organisation` | `org:Organization` | companies, institutions, teams |
| `kb:Membership` | `org:Membership` | a person's role in an organisation over time |
| `kb:Project` | `schema:Project` (+ `doap:Project`) | projects and ongoing areas |
| `kb:Conversation` | `sioc:Thread` | an exchange on one `kb:channel` |
| `kb:Message` | `sioc:Post`, `as:Note` | one contribution to a conversation |
| `kb:Event` | `schema:Event` | calendar items (pointer via `kb:externalId`) |
| `kb:Todo` | `schema:Action` | a board line with `schema:actionStatus`, optional `kb:priority` (Eisenhower quadrant; none means unsorted) and `kb:due` |
| `kb:Decision` | `prov:Entity` | what was decided, by whom, when, why, what it supersedes |
| `kb:Topic` | `skos:Concept` | subjects, instead of free-form tags |

## Data model

How the classes connect. Solid lines are properties with a declared domain and range; dotted
lines are the general properties (`kb:source`, `kb:about`, `kb:partOf`), which have no fixed
domain and are shown where they are typically used. Values in `«...»` are SKOS concept schemes.

```mermaid
classDiagram
  direction LR

  class Person {
    relation «Relation»
  }
  class Membership
  class Organisation
  class Project {
    status «Status»
    board
  }
  class Conversation {
    channel «Channel»
    externalId
  }
  class Message {
    sent dateTime
    externalId
  }
  class Event {
    externalId
  }
  class Todo {
    priority «Priority» 0..1
    due date 0..1
    lowEffort boolean
    actionStatus «schema.org»
  }
  class Decision {
    statement
    decidedOn date
    rationale
    status «Status»
  }
  class Topic

  Person "1" --> "*" Membership : membership
  Membership --> Organisation : organization (ORG)
  Membership --> Project : inProject
  Project --> Organisation : organisation

  Conversation --> "*" Person : participant
  Conversation --> Event : event
  Message ..> Conversation : partOf
  Message --> Person : from, to

  Todo ..> Project : partOf
  Todo ..> Conversation : source
  Todo ..> Message : source

  Decision --> "*" Person : decidedBy
  Decision --> Decision : supersedes
  Decision ..> Conversation : source
  Decision ..> Project : about
  Decision ..> Topic : about
```

Any resource can also point at people, projects or topics with `kb:mentions` and `kb:about`.
The concept schemes are: Channels (email, meeting, messaging, call, AI chat), Priorities
(urgent Q1, important Q2, follow-up Q3, low Q4; a todo without one is unsorted), Relations (self, family, partner, friend, colleague,
public figure) and Statuses (idea, proposed, active, paused, decided, done, revoked).

Full documentation: <https://ns.nauta.be/kb/> · Turtle: [`kb.ttl`](kb.ttl)

## In markdown

```yaml
---
type: decision
title: Freeze the API contract before code generation
statement: The API contract is frozen before code generation starts.
decidedBy: [person/alex-janssen, person/sam-peeters]
decidedOn: 2026-12-18
status: decided
about: [project/data-bridge]
source: conversation/2026-12-18-design-review
---
```

A todo line on a board:

```markdown
- [ ] Publish the frozen OpenAPI contract #important (due 2026-12-22) @project/data-bridge ^t-20261218-a1b2
```

`#important` → `kb:priority`, `[ ]` / `[~]` / `[x]` → `schema:actionStatus`, `(due …)` → `kb:due`,
`@…` → `kb:partOf`, `^t-…` → the todo's stable id.

### Todos and the Eisenhower quadrants

| Board tag | `kb:priority` | Quadrant | Action |
|---|---|---|---|
| `#urgent` | `kb:urgent` | Q1: urgent and important | Do now |
| `#important` | `kb:important` | Q2: important, not urgent | Schedule |
| `#followup` | `kb:followup` | Q3: urgent, less important | Follow up or delegate |
| `#low` | `kb:low` | Q4: neither | Later or drop |
| *(no tag)* | *(none)* | Unsorted | Triage |

Priority is optional. A todo without one is **unsorted**: a state you leave by triaging, not a
value you set. A todo also needs no project or source, so a bare line such as
`- [ ] Replace the bike lights ^t-20261219-c3d4` is a complete `kb:Todo`.

In the ontology each priority carries its quadrant as `skos:notation` (`Q1` to `Q4`) and its board
tag as `skos:altLabel` (`#urgent`), so a parser can map tags without a hard-coded table.

The same examples as RDF are in [`examples/example.ttl`](examples/example.ttl) (fictional people),
including the unsorted todo.

## Validation

[`shapes/kb-shapes.ttl`](shapes/kb-shapes.ttl) holds minimal SHACL shapes per class.
`./build.sh` regenerates the HTML docs with [pyLODE](https://github.com/RDFLib/pyLODE) and
validates the example (needs `pip install rdflib pyshacl pylode`).

Tip: validate with RDFS inference **off**. The `rdfs:range` axioms would otherwise make any
value "valid" by inferring its type.

## Adapting it

1. Fork, then replace the namespace with your own (one search-and-replace on `https://ns.nauta.be/kb`).
2. Extend the SKOS schemes (channels, priorities, relations, statuses) with your own values.
3. Add modules on top rather than growing the core, e.g. journal, goals, recipes or health
   observations in a namespace of their own that imports `kb:`.
4. Tighten the SHACL shapes as your own knowledge base settles.

## Roadmap

Phase 2 candidates: Place, Document, Procedure, Recipe, LearningSession, Observation.

## Changes

- **0.2** (19 Dec 2026): `kb:priority` is optional; a todo without one is unsorted. Priorities
  carry their quadrant (`skos:notation`) and board tag (`skos:altLabel`). The SHACL shape no
  longer requires a priority.
- **0.1** (19 Dec 2026): first version.

## Licence

© 2026 Barry Nauta. Licensed under [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/).
