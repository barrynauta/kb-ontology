# kb: a slim core ontology for a personal knowledge base

[![License](https://img.shields.io/badge/License-CC%20BY%204.0-blue)](LICENSE)

Namespace: `https://ns.nauta.be/kb#` · prefix `kb:` · version 0.4 · licence [CC BY 4.0](LICENSE)

A small vocabulary for giving a personal, LLM-maintained knowledge base of markdown files some
structure: **people, organisations, projects, conversations, messages, events and trips,
places, documents and notes, todos, commitments, decisions, ideas and the work that produced
them**, plus **lenses** to reflect on situations with, with provenance throughout, so that "why is this on my list?" always has an answer.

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
| `kb:Topic` | `skos:Concept` | subjects, instead of free-form tags; a topic may have a file of its own |
| `kb:Trip` | `kb:Event`, `schema:Trip` | days away: when, where (`schema:location`), with whom (`kb:participant`) |
| `kb:Place` | `schema:Place` | towns, regions, venues, nested with `schema:containedInPlace` |
| `kb:Document` | `schema:CreativeWork`, `foaf:Document` | written works, typed by `kb:documentKind` |
| `kb:Note` | `kb:Document` | the owner's own writing |
| `kb:Commitment` | `prov:Entity` | a promise, yours or someone else's, with `kb:due` and an outcome |
| `kb:Idea` | `prov:Entity` | not a project yet: idea, explored, then promoted or dropped |
| `kb:Activity` | `prov:Activity` | a work log entry, a session, a handoff |
| `kb:Lens` | `skos:Concept` | an idea to look at a situation through: from a book, a law, a maxim, a fallacy or your own practice |

## Lenses for reflection

A `kb:Lens` is an idea to look at a situation through. Keep lenses in a concept scheme of your
own; each has a `kb:family` (book, fallacy or bias, law, maxim, archetype, practice) and a
`kb:evidenceStatus` (solid, contested, misattributed, satirical label), cites its source with
`dcterms:source`, and says with `kb:misleadsWhen` where it leads you astray.

Lenses link to each other with eight relations, all under `skos:related` except
`kb:instanceOf`, which is a `skos:broader`: `kb:sameIdeaAs`, `kb:tensionWith`,
`kb:mechanismBehind`, `kb:remedyFor`, `kb:instanceOf`, `kb:personalVersionOf`,
`kb:becomesFallacyWhen` and `kb:testFor`.

A situation (a decision, conversation, note or event) points at the lens that fits it with
`kb:lens`. Never the other way round: the lenses stay general and can be shared, the situations
stay private and can age out. Lenses are for reflection, never labels to put on people.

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
  class Topic {
    definition
  }
  class Trip {
    startDate, endDate
  }
  class Place
  class Document {
    documentKind «DocumentKind»
  }
  class Note
  class Commitment {
    due date
    status «Status»
  }
  class Idea {
    status «Status»
  }
  class Activity {
    startedAtTime
    status «Status»
  }
  class Lens {
    family «LensFamily»
    evidenceStatus «EvidenceStatus»
    misleadsWhen
  }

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

  Event <|-- Trip
  Trip --> "*" Place : location
  Trip --> "*" Person : participant
  Place --> Place : containedInPlace
  Document <|-- Note
  Note ..> Topic : about
  Topic --> Topic : related, broader
  Commitment --> Person : promisedBy, promisedTo
  Commitment ..> Conversation : source
  Idea --> Project : becameProject
  Activity --> Document : generated (PROV)
  Activity --> Activity : wasInformedBy (PROV)

  Decision ..> Lens : lens
  Conversation ..> Lens : lens
  Note ..> Lens : lens
  Lens --> Lens : sameIdeaAs, tensionWith, remedyFor, ...
```

Any resource can also point at people, projects or topics with `kb:mentions` and `kb:about`.
The concept schemes are: Channels (email, meeting, messaging, call, AI chat), Priorities
(urgent Q1, important Q2, follow-up Q3, low Q4; a todo without one is unsorted), Relations (self, family, partner, friend, colleague,
public figure), Statuses (idea, proposed, active, paused, decided, done, revoked, and for ideas
and commitments explored, promoted, dropped, kept, missed) and Document kinds (reference,
architecture, contract, sprint, manual, legislation), and for lenses the Lens families (book,
fallacy or bias, law, maxim, archetype, practice) and Evidence statuses (solid, contested,
misattributed, satirical label).

A **handoff** is a `kb:Activity` left with status `paused`; the session that picks it up points
back with `prov:wasInformedBy`, and the handoff becomes `done`. A **commitment** stays `active`
until it is `kept`, `missed` or `dropped`.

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

### Filtering in a search index

The `class:` line is what an index filters on. [qmd](https://github.com/tobi/qmd), for example,
only filters on a `qmd: metadata:` block in the frontmatter, so a small job mirrors the plain
lines into one (the plain lines stay the source):

```yaml
---
type: meeting
class: kb:Conversation
date: 2026-12-18
project: data-bridge
qmd:
  metadata:
    class: "kb:Conversation"
    type: "meeting"
    date: "2026-12-18"
    project: "data-bridge"
---
```

```bash
# only decisions
qmd search "api contract" --filter '{"field":"class","operator":"eq","value":"kb:Decision"}'

# meetings in December 2026
qmd search "release" --filter '{"operator":"and","operands":[
  {"field":"type","operator":"eq","value":"meeting"},
  {"field":"date","operator":"prefix","value":"2026-12"}]}'

# what classes and values are there to filter on
qmd collection metadata notes
```

A filter on a class matches that class only; an index does no reasoning, so a search for
`kb:Event` does not find the subclasses of `kb:Event` unless you list them with `in`.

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

Candidates: Procedure, Recipe, LearningSession, Observation. Also planned: a JSON-LD context
that maps the kb terms to FOAF, ORG, Dublin Core and PROV. (The lens scheme on the earlier
list arrived in 0.4.)

## Changes

- **0.3** (20 Dec 2026): `kb:Document` with a `kb:documentKind` scheme, `kb:Note`, `kb:Commitment`
  (`kb:promisedBy`, `kb:promisedTo`), `kb:Idea` (`kb:becameProject`), `kb:Activity` for work log
  entries and handoffs, `kb:Trip` and `kb:Place`. Topics may have a file of their own. `kb:due`
  has no domain any more, so it also serves commitments. Five new statuses: explored, promoted,
  dropped, kept, missed. Shapes and the fictional example cover every new class.
- **0.2** (19 Dec 2026): `kb:priority` is optional; a todo without one is unsorted. Priorities
  carry their quadrant (`skos:notation`) and board tag (`skos:altLabel`). The SHACL shape no
  longer requires a priority.
- **0.1** (19 Dec 2026): first version.

## Licence

© 2026 Barry Nauta. Licensed under [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/).
