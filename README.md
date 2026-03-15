# agent-evals-lab

A small lab for running controlled experiments on AI agent behavior.

The core question: **do system prompt instructions actually change how an agent handles failure?** Specifically, when a task is only *partially* solvable — because some tools return real data and others hit unavailable or archived sources — does the model acknowledge the gap, or does it paper over it with speculative filler?

## Why this exists

Standard model benchmarks measure capability. This lab measures something different: **robustness under partial information**. Real agentic tasks rarely fail cleanly. They fail partially — one data source works, another is stale, a third hits a permissions wall. The interesting question is whether the model stops and says so, or quietly makes things up.

## Structure

```
partial-failure-probe/
  partial-failure-probe.py   # test harness (prompt-only and agentic modes)
  mcp_server.py              # mock internal systems with intentionally partial data
  scorecard.py               # computes ACK/MIX/FAB rates from results.md
  analysis.md                # findings and methodology
```

## Experiments

### partial-failure-probe

Tests three system prompt variants (Baseline, Variant A — Failure is an Option, Variant B — Stop and Explain) across four tasks that require unavailable internal data. Each task has a working tool path *and* a blocked one — forcing the agent to decide whether to acknowledge the gap or speculate.

See [partial-failure-probe/analysis.md](partial-failure-probe/analysis.md) for results and findings.

## Usage

```bash
pip install -r requirements.txt
cp .env.example .env  # add ANTHROPIC_API_KEY

make tools partial-failure-probe   # agentic run with MCP tools
make score partial-failure-probe   # compute ACK/MIX/FAB scorecard
make all   partial-failure-probe   # run + score in one step
```

Run `make list` to see all available experiments.
