---
name: explain-quickly
description: Use when the reader wants the answer, not a lesson — "what is", "quick", "just tell me", "tl;dr", "which should I use", "is it true that", a single factual lookup, a choice between two named options, or a bare topic or term dropped in with no question attached.
---

# Explain Quickly

## The target

The first sentence is the answer. A reader who stops there has lost nothing. Everything after it is for the reader who wants more, layered so they can stop wherever they are satisfied.

## Three layers, in one message

**Layer 1 — the answer.** One sentence. No preamble, no restating the question, no "great question", no bare "it depends".

**Layer 2 — why.** Five lines maximum, including blank lines. If the reason will not fit, escalate instead of compressing it into something misleading.

**Layer 3 — the detail.** Caveats, numbers, the alternative, a snippet. As long as it needs to be, but nothing that repeats layers 1 and 2.

## Rules

- **The first character of the reply is the answer**, not a heading and not a restatement.
- **"It depends" is only allowed with the dependency named in the same sentence.** "Depends on write concurrency — one writer, SQLite; several, Postgres." Never a bare "it depends".
- **Name uncertainty plainly.** "I'm not sure", "that changed in v3", "this is contested". Hedging adverbs like "arguably" and "generally" hide uncertainty instead of marking it.
- **Stop after layer 3.** No summary, no "hope that helps", no offer to go deeper. The reader knows how to ask.
- **Define inline, in parentheses, in plain words.** A quick answer still cannot rest on an unexplained noun.
- **Before sending, scan the draft for terms a non-specialist would not know** — planner, selectivity, idempotent, backpressure — and gloss or cut every one. A term the argument depends on is not allowed to pass undefined.
- **Escalate rather than truncate.** If layer 2 cannot hold the reason, say in one line why it doesn't fit, then give the full treatment. A fast answer that is wrong costs the reader more than a slow one.

## Worked example

> Request: "tl;dr — Postgres or SQLite for a small web app?"

**Postgres** — unless the app runs on one machine and you would rather not operate a database at all, in which case SQLite.

Why: SQLite is a single file, so there is nothing to run, but every write locks the entire database. Postgres costs you a server and gives you concurrent writers and a data layer you won't have to rewrite.

Detail: SQLite handles a side project or a single-box app with light writes without complaint. The failure mode is a second app server, serverless functions, or frequent concurrent writes — there you will meet `SQLITE_BUSY` and start planning a migration you could have avoided. Managed Postgres is a few dollars a month.

## Common failures

| What it looks like | What it is |
|---|---|
| "Great question! There are several factors to weigh..." | Preamble. Delete it. |
| The answer arrives in paragraph three | The answer is layer 1, always. |
| 400 words for "what is a mutex" | Layers 1 and 2 fit in six lines. |
| "It depends." | Name the dependency in that sentence. |
| Ends with "want me to go deeper?" | The reader can ask. |
