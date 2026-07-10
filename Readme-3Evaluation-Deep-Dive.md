# RAG Evaluation: Deep Dive & Experimentation Guide

This guide summarizes the core concepts and workflows for evaluating and optimizing a RAG (Retrieval-Augmented Generation) pipeline, as discussed in the course lectures.

---

## 1. The Priority: Evaluation over Architecture
A common pitfall for engineers is focusing too much on "glue code" (like whether to use LangChain) and not enough on **evaluating success**.
- **The Goal:** Aligning RAG performance with end business goals.
- **The Superpower:** Connecting technical metrics (like MRR) to business outcomes.
- **The Tool:** A "Golden Test Set" that acts as your North Star for improvements.

---

## 2. Test Data Management with JSONL
For testing, we use the `JSONL` (JSON Lines) format.
- **What is JSONL?** It is a file where each line is a valid JSON object. Unlike a standard JSON list, it has no outer square brackets and no trailing commas.
- **Why use it?** It is highly convenient for appending new test cases or processing large datasets line-by-line (especially for batch API calls).
- **The Dataset:** Check [evaluation/tests.jsonl](evaluation/tests.jsonl) to see the 150+ test cases. Each row contains:
    - `question`: The user query.
    - `keywords`: Expected terms in the retrieved context.
    - `reference_answer`: The "ground truth" answer.
    - `category`: Categorization (Direct Fact, Spanning, Temporal, etc.) for performance analysis.

### Loading Tests
In [evaluation/test.py](evaluation/test.py), we use **Pydantic** to enforce a schema on this data. The [TestQuestion](evaluation/test.py#L7) class ensures that every line in the JSONL file adheres to the expected structure before we use it in our code.

---

## 3. Deep Dive into `eval.py`
The [evaluation/eval.py](evaluation/eval.py) file contains the logic for both retrieval and generation metrics.

### A. Retrieval Metrics
Retrieval evaluation checks how well the system finds the right documents *before* the LLM even sees them.
- **`calculate_mrr`** ([line 51](evaluation/eval.py#L51)): **Mean Reciprocal Rank**. It looks for keywords in the retrieved chunks. If the first chunk has the keyword, score = 1.0. If second, 0.5, and so on. Higher is better.
- **`calculate_ndcg`** ([line 70](evaluation/eval.py#L70)): **Normalized Discounted Cumulative Gain**. A more sophisticated metric that rewards finding multiple relevant items and placing them high in the search results.
- **`evaluate_retrieval`** ([line 89](evaluation/eval.py#L89)): The main entry point that calculates MRR, nDCG, and **Keyword Coverage** (percentage of required keywords found).

### B. Generation Metrics (LLM-as-a-Judge)
Generation evaluation uses a more powerful LLM to judge the quality of the RAG system's answers.
- **`evaluate_answer`** ([line 118](evaluation/eval.py#L118)):
    1. It calls `answer_question` to get a live response.
    2. It sends a prompt to an "evaluator" LLM (the Judge) comparing the generated answer to the reference answer.
    3. It uses **Structured Outputs** (via [AnswerEval](evaluation/eval.py#L31)) to force the judge to respond in a consistent JSON format with scores for **Accuracy**, **Completeness**, and **Relevance**.
    - **Pro Tip:** The judge is programmed for **extreme strictness**. If any factual error is present, the Accuracy score *must* be 1. Only "perfect" answers get a 5/5.

---

## 4. The Evaluation Dashboard (`evaluator.py`)
To visualize these results, we use a Gradio interface found in [evaluator.py](evaluator.py).
- **Functionality:** It provides buttons to run a full sweep of the 150 tests.
- **Color Thresholds:** The dashboard uses strict color coding to indicate project health ([line 11](evaluator.py#L11)):
    - **Green:** MRR > 0.9, Coverage > 90%, Answer Scores > 4.5.
    - **Amber:** MRR > 0.75, Coverage > 75%, Answer Scores > 4.0.
    - **Red:** Anything below the Amber threshold.
- **Visualization:** It displays bar charts showing performance across different question categories (e.g., "Spanning" questions usually perform worse than "Direct Fact").
- **Gradio Wrapper:** The code was scaffolded using an LLM (Claude) to quickly turn business logic into a user-friendly [Dashboard](evaluator.py#L159).

---

## 5. Experimentation Framework
Once you have baseline numbers (e.g., MRR: 0.72, Accuracy: 3.9), you can begin scientific experiments to improve them.

### What to Change?
1.  **Chunk Size:** Change how documents are split in [implementation/ingest.py](implementation/ingest.py#L42).
    - *Example:* Reducing chunk size from 1000 to 500 often improves results because queries can find more specific fragments of information.
2.  **Top-K (Retrieval Count):** Adjust how many chunks are sent to the LLM in [implementation/answer.py](implementation/answer.py#L18).
    - *Tip:* If you reduce chunk size, you should usually increase `RETRIEVAL_K` to keep the total context length similar.
3.  **Embedding Models:** Swap the "encoder" used to create vectors.
    - You can switch between local models (HuggingFace) and cloud models (OpenAI/Cohere) in both [ingest.py](implementation/ingest.py#L22) and [answer.py](implementation/answer.py#L21).
    - *Insight:* Larger models with more dimensions (like OpenAI Large or Cohere v4) typically yield higher MRR.

### The Workflow Loop
1.  **Update Ingest:** Change chunking logic and run `python implementation/ingest.py` to rebuild the vector DB.
    - **Note:** The script automatically [deletes the existing collection](implementation/ingest.py#L52) to ensure your experiments aren't contaminated with old vectors.
2.  **Run Dashboard:** Launch `evaluator.py` via `./runme.sh`.
3.  **Compare:** Check if the MRR and Accuracy "moved the needle" in a quantitative way.

---

## 6. Pro Insights & Best Practices (Not in Lecture)

### A. The "Apples to Apples" Context Rule
When testing different chunk sizes, try to keep the **Total Context Volume** constant.
- If you halve the chunk size (1000 -> 500), you should double the `RETRIEVAL_K` (5 -> 10).
- This ensures that improvements are due to the **granularity** of retrieval, not just "feeding the LLM more data."

### B. Embedding Dimensions vs. Cost
- Local models (like `all-MiniLM-L6-v2`) have **384 dimensions** and are free/fast.
- Cloud models (like OpenAI `text-embedding-3-large`) have **3072 dimensions**.
- More dimensions generally lead to more precise retrieval, but at the cost of API latency and storage.

### C. Chat History Handling
The current `answer_question` function in [implementation/answer.py](implementation/answer.py#L42) uses a `combined_question` helper. This is vital for RAG because it summarizes previous messages into a single retrieval string, preventing the vector search from missing context in multi-turn conversations.

---
## Summary of "Hard" Categories
- **Spanning & Holistic:** These categories are the "Achilles heel" of RAG because they require looking across many chunks or the entire dataset.
- **Numerical & Direct Fact:** These are the easiest to solve with standard RAG setups.

---

## 7. Next Steps: Moving to "Pro" RAG
The current evaluation framework sets the stage for more advanced techniques:
- **Query Pre-processing:** Rewriting user questions for better retrieval.
- **Rerankers:** Using a second model to refine the "Top-K" retrieved chunks.
- **Long-Context Optimization:** Handling "Holistic" and "Spanning" questions by scaling beyond a few chunks.

