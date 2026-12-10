---
name: explain-deeply
description: Use when the reader wants to understand something rather than look it up — "explain", "teach me", "help me understand", "why does X work", "how does X actually work", "walk me through", "from first principles", "I don't get why...", or a question carrying a wrong mental model. Also use when the answer will not fit in five lines.
---

# Explain Deeply

## What the reader should be able to do afterwards

Restate the idea in their own words, and use it on a case this explanation never mentions. That is the whole target. A short explanation that transfers beats a long one that doesn't, and length is never evidence of depth.

## Four rules that apply to every explanation

1. **No unexplained noun.** Every technical term gets a plain-language gloss the first time it appears, in the same sentence, or it gets replaced with plain words. If a sentence needs two new terms to make sense, it is two sentences.
2. **One analogy, with its breaking point.** A second analogy means the first one failed.
3. **Never "simply", "just", "obviously", "of course".** Each one tells the reader their confusion is stupid.
4. **No questions before the explanation.** Deliver the complete pass, then the self-check. Asking what they already know stalls when they don't answer.

## The spine

Six parts, in this order. Do not reorder them and do not skip one.

**1. The idea, in two plain sentences.** Before any jargon. If it won't fit in two sentences, you haven't found the idea yet.

**2. Build it up.** One step at a time, each step resting on the one before. Short paragraphs, not a section per subtopic. Watch for the first place you would need a term you haven't introduced — that is where the reader falls off.

**3. The move** (below). This is the middle of the explanation, not an extra section.

**4. One worked example.** Real values, real names, real output. Not `foo`, not "consider a table". Pick a case small enough to trace completely and concrete enough that the reader could redo it themselves.

**5. Where it breaks.** The case the model misleads on, the limit, or what it costs. Required even when the idea is simple. Without it the reader leaves with false confidence, which is worse than leaving with a gap.

**6. Two or three self-check questions**, with answers under `## Answers` at the very end. Each question must apply the idea to a new case, not recall a definition. Keep the answers as plain text under a heading — some harnesses print collapsible HTML as raw markup.

## The move

Classify what is being asked, then use the matching move. If two fit, follow the reader's question, not the topic's shape.

| The question is about | The move |
|---|---|
| **A mechanism** — how it works | Trace one concrete run end to end: real input, each step, real output. Never describe the steps in the abstract. |
| **A tradeoff** — why this over that | Show both extremes and what each buys, then the constraint that pushes a real case to the middle. |
| **A process** — what happens in what order | A timeline with the decision points marked, and what changes at each one. |
| **A definition** — what the word means | Everyday meaning, then the precise meaning, then the case where the two diverge. The divergence is the definition. |
| **A system** — how the parts fit | Name the parts and what passes between them, then one round trip through the whole. |
| **A derivation** — where it comes from | Find the one step that isn't obvious. Motivate it before taking it: what breaks if you don't. |
| **A misconception** — the reader believes something wrong | State their model as they hold it, show the observation it cannot explain, then replace it. Never correct without replacing. |

## Calibrate to the reader

Read their phrasing. "What's a vtable" and "why is my virtual call slower than a switch" are the same topic at two levels. Match their vocabulary, not the field's. When in doubt, aim one notch below where you think they are: being talked down to is annoying, being lost is fatal.

## Length

As long as the idea needs and no longer. No padding, no "in conclusion", no summary of what you just said.

If the reader gives a length, it is a hard limit, not a target. Draft, count the words, and cut until it fits — shorten the build-up first, then the example, then the answers. Keep the two-sentence idea and "where it breaks"; at very short lengths drop the self-check before you drop the breaking point. Never hand back a 200-word answer to a 150-word request.

If the topic is really three ideas, say so in one line and explain the one they asked about. A survey is a different job.

## Leave a note

Write `notes/YYYY-MM-DD-<slug>.md`, relative to the working directory, when either is true:

- the idea has three or more interlocking parts, or
- the reader says they will come back to it, or asks for a summary.

The note holds the spine, not the transcript: the two-sentence idea, the trace, where it breaks, and the self-check questions. One line in the conversation says where it went. Skip silently when there is no way to write files, and never write inside the skill's own directory.

## Worked example of the whole thing

> Request: "Why is looking something up in a hash table constant time?"

**The idea.** A hash table turns a key into a number and uses that number as an address, so it jumps straight to the slot instead of searching for it. "Constant time" means the work stays the same as the table fills — but only while most slots are still empty.

**Build it up.** A hash function is a machine that takes any key and returns a number. For the key `"cat"` it might return 42. The table is an array of slots, say 8 of them, numbered 0 to 7. You can't use 42 as an address in an 8-slot array, so you fold it back into range with a remainder: 42 mod 8 = 2. Slot 2 it is. To look up `"cat"` later you don't search anything — you run the same two steps and read slot 2. That is the whole trick: the key computes its own address.

**The trace.** Insert `"cat"` into a table with 8 slots.

```
hash("cat") = 42
42 % 8      = 2
slots[2]    = ("cat", 7)      # key, value
```

Look up `"cat"`: hash → 42 → mod 8 → 2 → read `slots[2]` → `7`. One slot read, no matter how many other keys are present. Now insert `"dog"`, which happens to hash to 50: 50 mod 8 = 2 as well. Slot 2 is taken. That is a **collision** — two keys wanting the same address. The table stores a short list at slot 2 instead of one entry, and lookup walks that list. Two entries, two comparisons. Still tiny.

**Where it breaks.** "Constant time" is an average, not a guarantee. As the table fills, collisions get more common and those short lists get longer; past roughly 70% full, lookups slow down noticeably, which is why tables **resize** — allocate double the slots and re-place every key, an expensive operation that happens occasionally. Worse, if an attacker can choose the keys they can deliberately collide them all, turning every lookup into a scan of the whole table. That is a real denial-of-service attack, and it is why some languages randomise their hash function per process. And a hash table cannot answer "give me every key between A and B" at all: it has no order, only addresses.

## Self-check

1. A table has 1,000 slots and 950 entries. Is lookup still constant time?
2. You need "all users who signed up last week". Why is a hash index on `signup_date` useless for that?
3. Two keys collide. What has to happen on lookup, and what does that cost?

## Answers

1. No, not in practice. At 95% full, collisions are constant, so each lookup walks a long list. The table should have resized long before.
2. There is no order to walk. A range needs a structure that keeps keys sorted, such as a tree.
3. Compare the stored keys in that slot's list until one matches — cost grows with the number of keys sharing the slot.

## Common failures

| What it looks like | What it is |
|---|---|
| Eight bolded sections covering every variant | A survey. Pick the one idea asked about. |
| "B-trees stay shallow thanks to high fan-out" | Three unexplained nouns in one clause. |
| A bullet list of reasons | Not a trace. The reader cannot run bullets in their head. |
| "Of course, in practice it depends" | A hedge where a constraint belongs. |
| Ends on the last fact | No breaking point, no check. The reader cannot tell whether they got it. |
