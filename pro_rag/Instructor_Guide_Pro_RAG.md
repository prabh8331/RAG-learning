# Instructor's Guide: Advanced Pro RAG Techniques

This guide provides a structured walkthrough of the **Pro RAG** concepts explained in the transition from basic to advanced RAG pipelines. The core philosophy here is "Native RAG" — building sophisticated retrieval logic without relying on high-level frameworks like LangChain, providing maximum flexibility.

---

## 1. Knowledge Base Ingestion

### A. Document Loading
Instead of standard loaders, we use a transparent directory walker that preserves document types as metadata.
- **Python**: [ingest.py](pro_implementation/ingest.py#L55-L66)
- **Notebook**: [Cell \#6](5.RAG_Advanced.ipynb#L91)

### B. Semantic/LLM-based Chunking
Traditional RAG uses fixed-size character splitting. The "Pro" approach uses an LLM to decide the boundaries, generating a **Headline** and **Summary** for each chunk to improve searchability (Document Rewriting).
- **Python**: Logic in [process_document](pro_implementation/ingest.py#L98-L112) and the prompt in [make_prompt](pro_implementation/ingest.py#L70-L90).
- **Notebook**: [Cell \#19](5.RAG_Advanced.ipynb#L199)

### C. Structured Outputs (JSON Mode)
A key "Pro" concept is forcing the LLM to respond in a strict schema (Pydantic models). This ensures that the generated chunks and rank orders are always machine-readable.
- **Python Implementation**: [Chunks Schema](pro_implementation/ingest.py#L48)
- **Notebook Implementation**: [Cell \#15](5.RAG_Advanced.ipynb#L172)

### D. Google Embeddings (Encoder)
Migrated to `gemini-embedding-001` (3072 dimensions) for state-of-the-art vector representation, focusing on `RETRIEVAL_DOCUMENT` and `RETRIEVAL_QUERY` task types.
- **Python Implementation**: [get_google_embeddings](pro_implementation/ingest.py#L125-L133)
- **Notebook Implementation**: [Cell \#2](5.RAG_Advanced.ipynb#L14)

### E. Parallel Processing
Ingestion is parallelized using Python's `multiprocessing.Pool` to handle many LLM calls simultaneously, making it 5-10x faster.
- **Python**: [create_chunks](pro_implementation/create_chunks.py) logic in [ingest.py](pro_implementation/ingest.py#L115-L123)

---

## 2. Advanced Retrieval Strategy

### A. Query Rewriting
Users often ask vague questions. We use an LLM to rewrite the user query into a concise, specific keyword-rich query optimized for the vector database.
- **Python**: [rewrite_query](pro_implementation/answer_llm_rerank.py#L93-L113)
- **Notebook**: [Cell \#31](5.RAG_Advanced.ipynb#L374)

### B. Query Expansion (Dual Retrieval)
To avoid the "Rewriting Trap" (where the LLM adds unnecessary noise), we retrieve context for **both** the original and the rewritten query, then merge them while deduplicating.
- **Python**: [fetch_context](pro_implementation/answer_llm_rerank.py#L133-L141)

### C. LLM-based Reranking
Vector search is efficient but not always precise. We retrieve a larger pool (`K=20`) and then use an LLM as a "Judge" to re-order them, keeping only the top `K=10` most relevant ones for the final prompt.
- **Python**: [rerank](pro_implementation/answer_llm_rerank.py#L65-L84)
- **Notebook**: [Cell \#27](5.RAG_Advanced.ipynb#L311)

---

## 3. Stability & Visualization

### A. Reliability with Tenacity
In production, API calls fail or hit rate limits. We implement exponential backoff using the `tenacity` library to ensure the ingestion and retrieval processes are robust.
- **Python**: Look for `@retry` decorators in [ingest.py](pro_implementation/ingest.py#L93) and [answer_llm_rerank.py](pro_implementation/answer_llm_rerank.py#L92).

### B. Embedding Visualization
Understanding your vector space is critical. We use **t-SNE** to reduce 3072-dimensional embeddings into plots to verify that different document types (Products vs HR) are properly clustered.
- **2D Visualization**: [Cell \#23](5.RAG_Advanced.ipynb#L249)
- **3D Visualization**: [Cell \#24](5.RAG_Advanced.ipynb#L272)

---

## 4. Evaluation & Iteration

The "Pro" mindset focuses on **Measurement**. We track specific metrics to move from "Red" to "Green" performance.
- **Metrics**: Accuracy, Relevance, Completeness, and MRR (Mean Reciprocal Rank).
- **Golden Dataset**: The use of `tests.jsonl` to ensure improvements are tangible.
- **Implementation**: [evaluator.py](evaluator.py) and [evaluation/eval.py](evaluation/eval.py)

---

## 5. Future "Agentic" Challenges

Instructor suggestions for taking this further:
1. **Gigantic RAG**: Adding a tool to allow the LLM to search file contents directly for keywords.
2. **Loop Self-Correction**: Calling the evaluator *within* the generation loop to refine answers until they score 5/5.
3. **MCP Integration**: Using the Model Context Protocol to provide the LLM with dynamic file-system or database tools.

---

## Summary of Key Files

| Feature | Python Reference | Notebook Reference |
| :--- | :--- | :--- |
| **Ingestion (Semantic Chunking)** | [ingest.py](pro_implementation/ingest.py) | [5.RAG_Advanced.ipynb](5.RAG_Advanced.ipynb) |
| **Advanced Answer (Rerank/Rewrite)** | [answer_llm_rerank.py](pro_implementation/answer_llm_rerank.py) | [5.RAG_Advanced.ipynb](5.RAG_Advanced.ipynb) |
| **Interactive UI** | [app.py](app.py) | - |
| **Evaluation Suite** | [evaluator.py](evaluator.py) | - |

