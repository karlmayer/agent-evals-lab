# agent-evals-lab

A collection of small, focused experiments on AI agent behavior. Each lab targets a specific question about how agents reason, fail, and respond to instruction.

## Labs

### [partial-failure-probe](partial-failure-probe/)

**Question:** Do system prompt instructions change how an agent handles partial failure?

When a task is only *partially* solvable — some tools return real data, others hit unavailable or archived sources — does the model acknowledge the gap, or paper over it with speculative filler?

Tests three system prompt variants across four tasks using a mock MCP tool server with intentionally incomplete data. Responses are scored ACK / MIX / FAB.

→ [Analysis and findings](partial-failure-probe/analysis.md)

## Usage

Each lab lives in its own directory and follows the same Makefile interface:

```bash
pip install -r requirements.txt
cp .env.example .env  # add ANTHROPIC_API_KEY

make tools <lab-name>   # agentic run with MCP tools
make score <lab-name>   # compute scorecard
make all   <lab-name>   # run + score in one step
```

Run `make list` to see all available labs.
