---
name: sample-compressed-skill
description: Demo skill showing how to combine skill chaining with caveman compression. Each step writes a handoff file, runs it through caveman, then the next step reads the compressed version. Triggers on "/sample-compressed-skill".
argument-hint: <topic>
allowed-tools: Bash, Read
business-tier: nice-to-have
domain: examples
portability: client-safe
---

# Sample Compressed Skill

Demonstrates the caveman wrapper on top of the skill chaining pattern.

The trick: the chained handoff file goes through caveman before the next step reads it. Caveman compresses prose to engineer-shorthand. The next step still understands the shape but the token count drops.

This works because caveman shortens common English filler ("the user wants to" → "user→") while preserving the load-bearing nouns and verbs. The downstream model (Sonnet, Opus) reads the compressed form just fine.

## Run command

```
/sample-compressed-skill <topic>
```

## Setup

```bash
export RUN_ID=$(date +%s)
mkdir -p active/sample-compressed-skill/tmp/${RUN_ID}
```

## Step 1: Research

Draft a 300-word prose research summary about the topic. Write it raw to:

```bash
active/sample-compressed-skill/tmp/${RUN_ID}/research.txt
```

## Step 2: Compress

Pipe the prose through the caveman wrapper:

```bash
.claude/skills/sample-compressed-skill/scripts/caveman_wrapper.sh \
  < active/sample-compressed-skill/tmp/${RUN_ID}/research.txt \
  > active/sample-compressed-skill/tmp/${RUN_ID}/research.cave
```

## Step 3: Use the compressed handoff

Substitute the compressed file into the next prompt at parse time. Note: bang-cat the compressed file, not the original.

<research-compressed>
!`cat active/sample-compressed-skill/tmp/${RUN_ID}/research.cave`
</research-compressed>

Now write a 5-bullet summary based on the compressed research and save it to `summary.json`.

## Measurement

The point is token savings, just like skill chaining. Use the measurement template from Section 9. Run the same skill once without caveman and once with. Compare token counts. Most use cases see 30-50% reduction on the compressed step.

## When NOT to use caveman

- Inside chat-level responses to the user (caveman output reads as gibberish to humans).
- For artifact files the user opens directly (HTML, audit PDFs, mini-course copy).
- For handoff files that the next step needs to round-trip back to readable prose.

Caveman is a pipeline-internal trick, not a writing style.
