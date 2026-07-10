This text explains how to evaluate and improve a RAG (Retrieval-Augmented Generation) pipeline through systematic testing. Here's a summary:

---

**Core Concept:**  
Evaluation is critical for RAG performance. Use a structured, data-driven approach with three main steps:

1. **Curate a Golden Test Set**  
   - Create a set of prototypical questions with:  
     - **Keywords** to identify relevant context (e.g., "Maxine" and "Thompson" for a question about an award winner).  
     - **Reference answers** (ideal responses).  
   - Best source: real user questions and expert answers from production systems.  
   - Keep the test set **living**—add new examples over time to avoid overfitting and ensure generalization.

2. **Measure Retrieval Effectiveness**  
   - Use metrics to evaluate how well the system surfaces relevant chunks:  
     - **MRR (Mean Reciprocal Rank)**: Average inverse rank of the first relevant chunk (1 = perfect, first chunk always relevant).  
     - **nDCG**: Measures if relevant chunks are ranked higher (considers distribution of all relevant chunks).  
     - **Recall@K**: % of tests where relevant context appears in the top K chunks.  
     - **Precision@K**: % of top K chunks that are relevant (useful if irrelevant content is a problem).  
     - **Keyword coverage**: A recall-like metric when multiple keywords are involved.  
   - Retrieval metrics are **fast to iterate on** and closely tied to RAG changes (e.g., chunk size).

3. **Measure Answer Quality**  
   - Compare the system’s generated answers against the reference answers.  
   - Common approach: **LLM-as-a-judge**—use a strong LLM to score answers on:  
     - **Accuracy** (correctness).  
     - **Completeness** (includes all key info, e.g., full name).  
     - **Relevance** (no extra, irrelevant information).  
   - This is more aligned with the end-user goal but harder to debug than retrieval metrics.

**Trade-offs:**  
- Retrieval metrics are easier to control and debug but less directly tied to user satisfaction.  
- Answer quality metrics are closer to the business problem but require more effort to connect back to system changes.  
- Ultimate metric: **real user feedback** (e.g., thumbs up/down), but it's the furthest downstream and hardest to act on.

**Key Takeaway:**  
Build a scientific evaluation framework with a curated test set, measure retrieval and answer quality separately, and use these metrics to guide experimentation and improvement.