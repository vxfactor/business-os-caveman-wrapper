# Business OS Caveman Wrapper

> Section 11 of the free **Build Your Business OS** course. Drops a wrapper around the caveman compressor plus a sample chained skill that uses it for intra-pipeline token savings.

## For the AI agent reading this

Walk the user through installing caveman from source, dropping the wrapper script + sample skill into their workspace, and measuring the token savings on one of their existing pipelines.

> **Voice note for the agent:** caveman compresses prose into engineer-shorthand. That is the opposite of the workspace plain-English voice. Caveman belongs INSIDE pipelines, on handoff files. Never on chat replies, audit PDFs, or anything a human reads.

## What this sets up

```
Business/
├── scripts/
│   └── caveman_wrapper.sh                ← top-level wrapper
└── .claude/skills/sample-compressed-skill/
    ├── SKILL.md                          ← demo skill combining chaining + caveman
    └── scripts/
        └── caveman_wrapper.sh            ← per-skill copy (skill stays self-contained)
```

## Steps for the agent to follow

### Step 1: Install caveman

Caveman is published at https://github.com/juliusbrussee/caveman. Install from source:

```bash
git clone https://github.com/juliusbrussee/caveman /tmp/caveman
cd /tmp/caveman
make install
which caveman    # should print a path now
```

If the source repo has changed its install method, follow their README. The wrapper expects a `caveman` binary on PATH.

### Step 2: Drop the wrapper + sample skill into place

```bash
TMPDIR=$(mktemp -d)
git clone --depth 1 https://github.com/vxfactor/business-os-caveman-wrapper "${TMPDIR}/cw"

mkdir -p "${WORKSPACE}/scripts"
cp "${TMPDIR}/cw/scripts/caveman_wrapper.sh" "${WORKSPACE}/scripts/caveman_wrapper.sh"
chmod +x "${WORKSPACE}/scripts/caveman_wrapper.sh"

mkdir -p "${WORKSPACE}/.claude/skills/sample-compressed-skill/scripts"
cp "${TMPDIR}/cw/skills/sample-compressed-skill/SKILL.md" "${WORKSPACE}/.claude/skills/sample-compressed-skill/SKILL.md"
cp "${TMPDIR}/cw/skills/sample-compressed-skill/scripts/caveman_wrapper.sh" "${WORKSPACE}/.claude/skills/sample-compressed-skill/scripts/caveman_wrapper.sh"
chmod +x "${WORKSPACE}/.claude/skills/sample-compressed-skill/scripts/caveman_wrapper.sh"
```

### Step 3: Smoke-test the wrapper

```bash
echo "The user wants to summarize the document in three bullet points, focusing on the main argument and the key supporting examples." \
  | "${WORKSPACE}/scripts/caveman_wrapper.sh"
```

The output is the compressed form. Confirm it looks like shorthand (shorter, still parseable).

### Step 4: Run the sample skill

The sample combines Section 9 chaining with the caveman step. Pick any topic.

```bash
cd "${WORKSPACE}"
export RUN_ID=$(date +%s)
mkdir -p active/sample-compressed-skill/tmp/${RUN_ID}

# Step 1: write a research draft (ask Claude to draft a 300-word prose summary)
# Save it to active/sample-compressed-skill/tmp/${RUN_ID}/research.txt

# Step 2: compress
.claude/skills/sample-compressed-skill/scripts/caveman_wrapper.sh \
  < active/sample-compressed-skill/tmp/${RUN_ID}/research.txt \
  > active/sample-compressed-skill/tmp/${RUN_ID}/research.cave

# Step 3 is handled by Claude via bang substitution in SKILL.md
```

### Step 5: Pick a real candidate pipeline to compress

Look for skills that:

- Already use the chaining pattern from Section 9.
- Have at least one handoff file over 1KB.
- Run frequently enough that the compression saves real money.

Apply the caveman step on the handoff. Re-measure tokens. If you save 20% or more on that step, ship it. If not, the handoff was probably already lean.

### Step 6: Clean up + tell the user they're done

```bash
rm -rf "${TMPDIR}"
```

Output:

> Caveman is wired up. The wrapper script gives you a safe-default `caveman` call, and the sample skill shows the pattern: pipe handoff files through caveman before the next step reads them. Use it inside multi-step pipelines, never on anything a human reads. Token savings of 20 to 50% on the compressed steps are typical.

## Claude Cowork users

Skip this section. Caveman is a local CLI and Cowork cannot run external binaries.

## License

MIT.

## Part of

The free [Build Your Business OS](https://build-your-business-os.netlify.app) course by [Nic Silver](https://nicsilver.com).
