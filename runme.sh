#!/bin/bash
# Use the specified virtual environment
export VIRTUAL_ENV=/home/archworker1/Project_venvs_py/ai-agent-mcp/
export PATH="$VIRTUAL_ENV/bin:$PATH"

# Run the evaluator using uv
uv run evaluator.py


# VIRTUAL_ENV=/home/archworker1/Project_venvs_py/ai-agent-mcp/ uv run evaluator.py