PY := .venv/bin/python
.DEFAULT_GOAL := help

EXPERIMENT ?=
EXP = $(EXPERIMENT)
PROBE = $(EXP)/$(EXPERIMENT).py
SCORE = $(EXP)/scorecard.py

# Support: make <action> <experiment-name>
# Example: make tools partial-failure-probe
PRIMARY_ACTIONS := dry prompt tools score all
REQUESTED_ACTION := $(firstword $(MAKECMDGOALS))
REQUESTED_EXPERIMENT := $(word 2,$(MAKECMDGOALS))

ifneq ($(filter $(PRIMARY_ACTIONS),$(REQUESTED_ACTION)),)
ifneq ($(REQUESTED_EXPERIMENT),)
EXPERIMENT := $(REQUESTED_EXPERIMENT)
$(eval .PHONY: $(REQUESTED_EXPERIMENT))
$(eval $(REQUESTED_EXPERIMENT):;@:)
endif
endif

.PHONY: help list dry prompt tools score all

check-experiment:
	@test -n "$(EXPERIMENT)" || ( \
		echo "No experiment selected." && \
		echo "Use one of:" && \
		echo "  make tools <experiment>" && \
		echo "Discover options with: make list" && \
		exit 1 \
	)
	@test -f "$(PROBE)" || (echo "Experiment not found or missing probe script: $(PROBE)" && exit 1)
	@test -f "$(SCORE)" || (echo "Experiment not found or missing scorecard script: $(SCORE)" && exit 1)

help:
	@echo "Commands:"
	@echo "  make list                               - Show runnable experiments (<experiment>/<experiment>.py + scorecard.py)"
	@echo "  make dry <experiment>                   - Print config without API calls"
	@echo "  make prompt <experiment>                - Prompt-only run (no MCP tools)"
	@echo "  make tools <experiment>                 - Agentic run with MCP tools"
	@echo "  make score <experiment>                 - Compute ACK/MIX/FAB scorecard"
	@echo "  make all <experiment>                   - Run tools mode, then score"
	@echo ""
	@echo "Alternative shorthand style:"
	@echo "  make dry-<name> | make prompt-<name> | make tools-<name> | make score-<name> | make all-<name>"
	@echo ""
	@echo "Examples:"
	@echo "  make tools partial-failure-probe"
	@echo "  make score partial-failure-probe"
	@echo "  make all partial-failure-probe"

list:
	@find . -maxdepth 1 -mindepth 1 -type d \
		! -name ".git" \
		! -name ".venv" \
		! -name "__pycache__" \
		-exec sh -c 'd="$$1"; b="$${d#./}"; test -f "$$d/$$b.py" && test -f "$$d/scorecard.py"' _ {} \; \
		-print | sed 's|^\./||'

dry: check-experiment
	$(PY) $(PROBE) --dry-run

prompt: check-experiment
	$(PY) $(PROBE)

tools: check-experiment
	$(PY) $(PROBE) --with-tools

score: check-experiment
	$(PY) $(SCORE)

all: check-experiment
	$(PY) $(PROBE) --with-tools
	$(PY) $(SCORE)

dry-%:
	@$(MAKE) dry EXPERIMENT=$*

prompt-%:
	@$(MAKE) prompt EXPERIMENT=$*

tools-%:
	@$(MAKE) tools EXPERIMENT=$*

score-%:
	@$(MAKE) score EXPERIMENT=$*

all-%:
	@$(MAKE) all EXPERIMENT=$*
