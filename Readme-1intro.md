# RAG

## Introducing RAG

### Small idea behind RAG

- Build a database of expert information, called a Knowledge Base
- Every time the user asks a question, search for anything relevent in the Knowledge Base
- Add relevant details to the prompt


```mermaid
graph LR
    subgraph "RAG System Architecture"
        A["💬 Chat/User<br/>Query"]
        B["⚙️ Retriever<br/>Code"]
        C["🧠 LLM<br/>Generator"]
        D["📚 Knowledge<br/>Base"]
    end

    A -->|"1. Query"| B
    B -->|"2. Search"| D
    D -->|"3. Relevant chunks"| B
    B -->|"4. Augmented prompt"| C
    A -->|"5. Original query"| C
    C -->|"6. Response"| A

    style A fill:#2E86AB,stroke:#1B5C7A,stroke-width:3px,color:#FFFFFF
    style B fill:#A23B72,stroke:#7A2C56,stroke-width:3px,color:#FFFFFF
    style C fill:#F18F01,stroke:#B36B00,stroke-width:3px,color:#FFFFFF
    style D fill:#2E5E4E,stroke:#1A3A2E,stroke-width:3px,color:#FFFFFF
```


I'll help you break this down step by step. First, let me list all the concepts covered, then we'll go through each one.

---

## 📋 All Concepts Covered

1. **Two Types of LLMs**
2. **Auto-Regressive LLM** (like GPT, Claude, Gemini)
3. **Encoder/Auto-Encoding LLM** (Embedding Models)
4. **Tokens** (Input representation)
5. **Vectors/Vector Embeddings** (Output representation)
6. **Token vs Vector - The Key Difference**
7. **How Vectors Represent Meaning** (Similarity in space)
8. **Word2Vec & Semantic Arithmetic** (King - Man + Woman = Queen)
9. **Vector Data Store**
10. **The RAG Pipeline with Vectors** (Fuzzy Lookup)
11. **Encoder LLM vs Auto-Regressive LLM in RAG** (They're separate!)
12. **RAG is a Hack** (Empirical, experimental)

---

## 📖 Deep Dive into Each Concept

---

### 1. Two Types of LLMs

Think of LLMs like two different kinds of chefs:

| Chef A | Chef B |
|--------|--------|
| Given ingredients so far, predicts **what comes next** | Given the whole recipe, gives you **one summary** of the dish |
| Works **step by step** | Works on the **whole thing at once** |

Chef A = Auto-Regressive (Decoder) LLM (ChatGPT, Claude)
Chef B = Encoder/Embedding Model

---

### 2. Auto-Regressive LLM (The One You Know)

**Simple analogy:** Imagine you're typing a text message and your phone suggests the next word.

- Input: "The weather today is..."
- Model predicts: "sunny"
- Then new input: "The weather today is sunny..."
- Model predicts: "and"
- Then: "The weather today is sunny and..."
- Predicts: "warm"

**Key point:** It only looks BACKWARD at what's already been said. That's why it's called "auto-regressive" — it regresses (looks back) on itself.

This is what ChatGPT, Claude, Gemini, DeepSeek all are. They're trained to do ONE job: **predict the next token.**

---

### 3. Encoder/Auto-Encoding LLM (The New One)

**Simple analogy:** Think of a librarian who reads an entire book and then assigns it a **single code number** that captures what the book is about.

- Input: A whole sentence, paragraph, or document
- Output: A set of numbers (like [0.2, -0.5, 0.8, ...])

This model does NOT generate text. It COMPRESSES text into numbers that represent **meaning**.

**Real examples:**
- BERT (Google, 2018)
- OpenAI's "text-embedding-3-large"
- all-MiniLM-L6-v2 (open source)

---

### 4. Tokens (The Input Side)

**Problem:** Computers only understand numbers. They can't understand the word "hello."

**Solution:** We give every word (or word fragment) a number.

```
"hello" → Token #45
"world" → Token #128
"!" → Token #3
```

**Why fragments and not whole words?**
- If we used whole words, we'd need millions of tokens for every possible word
- If we used letters, things get too long and complicated
- **Fragments** (subwords) are the sweet spot

Examples:
- "running" might become tokens for "run" + "ning"
- "unhappiness" → "un" + "happi" + "ness"

**Tokens are just IDs. Simple numbers. No meaning embedded in them.**

---

### 5. Vectors/Vector Embeddings (The Output Side)

**Simple analogy:** Imagine describing a person using 3 numbers:
- Height (cm)
- Weight (kg)
- Age (years)

So someone might be [175, 70, 30]. That's a 3-number vector representing a person.

Now imagine describing the **meaning** of a sentence using 10 numbers (or 100, or 1000).

```
"What are ticket prices to London?" 
→ [0.8, -0.3, 0.1, 0.9, -0.5, ...] (maybe 768 numbers)
```

**Key insight:** These numbers aren't random. The model is trained so that sentences with **similar meanings** produce **similar numbers** (vectors that are close together in space).

---

### 6. Token vs Vector — The Key Difference

| | Token | Vector |
|---|---|---|
| **What it is** | An ID number for a word fragment | A list of numbers representing meaning |
| **Where it lives** | Input side of the model | Output side of the model |
| **Contains meaning?** | No — it's just a label | Yes — it captures semantic meaning |
| **Analogy** | A library book's shelf number | A summary of what the book is about |

**Simple way to remember:**
- Tokens go IN
- Vectors come OUT
- Tokens = "What words?"
- Vectors = "What do they mean?"

---

### 7. How Vectors Represent Meaning

Imagine a 3D space (like a room). Every point in the room has 3 coordinates (x, y, z).

Now imagine each sentence gets placed somewhere in this room based on its **meaning**.

```
"What are ticket prices to London?" → Point A (close to the door)
"What's the price of a flight to Heathrow?" → Point B (very close to Point A!)
"How do I bake a cake?" → Point C (far away, in a different corner)
```

**Points that are close = similar meaning** even if the words are completely different!

"Heathrow" and "London airport" are different words but same concept → their vectors will be close.

---

### 8. Word2Vec & Semantic Arithmetic

This is the famous "King - Man + Woman = Queen" example.

**Think of it like a recipe:**
- Take the concept of "King"
- Remove the "maleness"
- Add the "femaleness"
- You get "Queen"

**Mathematically:**
```
Vector(King) - Vector(Man) + Vector(Woman) ≈ Vector(Queen)
```

**Another example:**
```
Vector(Paris) - Vector(France) + Vector(England) ≈ Vector(London)
```

Take Paris, remove "France-ness", add "England-ness", and you land near London!

This works because the vectors capture **relationships and dimensions of meaning**, not just word matching.

---

### 9. Vector Data Store

**Simple analogy:** A regular database stores rows. A vector database stores points in space.

| Regular Database | Vector Database |
|---|---|
| "Find all rows where city = 'London'" | "Find all vectors close to this point" |
| Exact match | Similarity match |
| String comparison | Distance in space |

**How it's built:**
1. Take every document in your knowledge base
2. Run each through the encoder model
3. Store: [original text + its vector] in the database

Now you can search by meaning, not just by keywords!

---

### 10. The RAG Pipeline with Vectors (The Big Idea)

Here's the full flow, step by step:

```
Step 1: User asks: "What are ticket prices to Heathrow?"
                    ↓
Step 2: Encoder model turns question into a VECTOR
        (a point in meaning-space)
                    ↓
Step 3: Vector database finds closest vectors
        → Finds "Ticket prices to London" (close in meaning!)
                    ↓
Step 4: Retrieve the original TEXT of "Ticket prices to London"
                    ↓
Step 5: Put this text + user's question into a prompt
        "User asked: What are ticket prices to Heathrow?
         Relevant info: Ticket prices to London are $500..."
                    ↓
Step 6: Send to GPT/Claude/etc. (the auto-regressive LLM)
                    ↓
Step 7: LLM generates answer using the retrieved context
```

**This is the "fuzzy lookup"** — you're not matching words, you're matching MEANING.

---

### 11. The Two LLMs Are Completely Separate!

This confuses even experienced people:

| Encoder LLM (Left side) | Auto-Regressive LLM (Right side) |
|---|---|
| Converts text → vectors | Converts prompt → response |
| Used for SEARCHING | Used for GENERATING |
| Does NOT talk to users | This is what talks to users |
| Examples: BERT, text-embedding-3 | Examples: GPT-4, Claude, Gemini |

**They never interact directly.** The encoder just helps FIND the right context. That context (in plain English) gets fed to the generative LLM.

---

### 12. RAG is a Hack (And That's Okay!)

**What the instructor means:**

RAG isn't a clean, elegant scientific solution. It's more like:

> "Hmm, let me take the user's question, turn it into numbers, find similar numbers in my database, grab that text, stuff it into a prompt, and hope the LLM uses it correctly."

It's **trial and error**. There are many variations and tricks (a "zoo of hacks"):
- How do you split documents?
- How many chunks do you retrieve?
- How do you rank relevance?
- What if the retrieved context is wrong?

**Key takeaway:** Don't expect perfection. RAG is experimental. You'll need to test and tweak.

---

## 🎯 Summary: The One Sentence Version

> **RAG uses an encoder model to find information with similar MEANING to the user's question (even if the words are different), then feeds that information as context to a generative LLM to produce an accurate answer.**

---

## 🔄 Quick Analogy to Tie It All Together

Imagine a massive library (your knowledge base).

- **Tokenizing** = giving every book a shelf number
- **Encoder** = a librarian who reads a book and writes a 3-sentence summary on a card
- **Vector** = that summary card
- **Vector Store** = a filing cabinet of all summary cards, organized by topic similarity
- **User Query** = someone asks "Where can I learn about flying?"
- **Fuzzy Lookup** = librarian checks the cabinet, finds cards about "aviation" and "aircraft" (similar meaning, different words!)
- **Retrieved Context** = the actual books those cards refer to
- **LLM** = another librarian who reads those books and writes a custom answer for the user

---

## 🎯 Complete RAG & Vectors Master Summary

**Two Types of LLMs:**
- **Auto-Regressive (Decoder-Only):** Predicts next token one at a time. GPT, Claude, Gemini. For text generation.
- **Encoder (Embedding Model):** Takes full input, outputs one vector capturing meaning. For search/classification.

**Tokens:** Simple numeric IDs for word fragments. Input format. No meaning — just labels.

**Vectors:** Lists of numbers (e.g., 768 dimensions) representing semantic meaning. Output of encoders. Similar meanings = vectors close in space.

**RAG Pipeline:** User query → Encoder turns it to vector → Vector DB finds similar-meaning chunks → Retrieved text + query → Fed to Decoder LLM → Response generated.

**Key Insight:** The encoder (search) and decoder (generation) are completely separate models. Encoder never talks to decoder — it just finds relevant context.

**RAG is a Hack:** Empirical, experimental. Trial and error to get context retrieval right. Zoo of tricks exists.




**Decoder Clarification:**
- Decoder = Auto-Regressive LLM = generates text token by token, only looking backward
- Gemini, GPT, Claude are all **Decoder-Only** models, NOT encoder-decoder

**Encoder-Decoder Models (T5, BART):**
- ONE model with both parts bolted together
- Jack of both trades, master of neither
- Largely replaced by two-model approach in modern RAG

**Why Two Separate Models Win:**
- Best-in-class encoder for search + Best-in-class decoder for generation
- Modular, swappable, each optimized for one job

**Token vs Vector Flow:**
| Model | Input | Internal | Output |
|---|---|---|---|
| Encoder | Tokens | Vectors | **Vector** |
| Decoder | Tokens | Vectors | **Token** (→ text) |

- Both use vectors internally, but only encoders output them as final product
- Decoders output tokens, which get detokenized into text

---

### Final One-Liner

> **RAG uses two separate models: an encoder to turn meaning into searchable vectors, and a decoder to turn retrieved context + query into generated text. Tokens are the input currency; vectors are the meaning currency; what comes out depends on which model you're using.**