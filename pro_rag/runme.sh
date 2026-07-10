#!/bin/bash
# Run the full Pro RAG pipeline:
#   Step 1 - Ingest documents into the vector DB
#   Step 2 - Launch the Gradio app

export VIRTUAL_ENV=/home/archworker1/Project_venvs_py/ai-agent-mcp/
export PATH="$VIRTUAL_ENV/bin:$PATH"

# Always run from this script's directory so relative paths resolve correctly
cd "$(dirname "$0")"

echo "=== Step 1: Building vector DB (ingest) ==="
uv run pro_implementation/ingest.py

echo "=== Step 2: Launching Insurellm Expert Assistant ==="
uv run app.py
