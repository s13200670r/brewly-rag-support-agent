# Brewly Support Agent: RAG + tools customer support bot built with n8n

An AI customer support assistant for an online coffee equipment store. It answers questions from the store's **real policy documents (RAG)** and its **live product catalog (database tool)**, cites its sources, and hands over to a human when it does not know.

> Demo video: _add your Loom link here_ · Live chat: _add your n8n chat URL here_

## What it does
- **Policy questions** ("Can I return opened coffee beans?") are answered with retrieval over the store's documents in a self-hosted Qdrant vector store, with a `Source:` line.
- **Product questions** ("Is the Steel hand grinder in stock? What's similar?") are answered from the product catalog through a dedicated tool, so prices and stock are never out of date.
- **No hallucinated answers:** when the tools have no answer, the agent says so and offers human support.
- **Self-service knowledge base:** staff upload new `.md`, `.txt` or `.pdf` files through a form, and the assistant knows them seconds later.
- Conversation memory, multilingual answers (replies in the customer's language).
- **Measured quality:** an evaluation workflow runs a 30-question golden set through the live bot and grades every answer with an LLM judge.

## Evaluation
`workflows/3_evaluation.json` sends each case in `eval/golden_set.json` to the live chat endpoint, then an LLM judge (gpt-4.1-mini, temperature 0) scores correctness, faithfulness, source citation and behaviour. Categories: single-policy, multi-document, product catalog, mixed (catalog + policy), unanswerable, other languages and typos, prompt injection.

| Metric | Run 1 | Run 2 (after prompt fixes) |
|---|---|---|
| Pass rate | 83% (25/30) | **97% (29/30)** |
| Avg correctness (1-5) | 4.80 | 4.97 |
| Avg faithfulness (1-5) | 4.77 | 4.97 |
| Correct source citation | 90% | 97% |
| Correct behaviour | 97% | 100% |

Run 1 showed concrete failures (adding shipping to an order that qualifies for free shipping, treating a damaged parcel as a warranty claim, missing source lines). The prompt was fixed for each and run 2 confirmed the fixes without regressions. Note: the prompt was tuned on this same set, so new held-out questions are the next step.

## Architecture
```mermaid
flowchart LR
  subgraph Ingestion["Workflow 1: Ingest documents"]
    F[Upload form] --> S[Split files] --> V1[(Supabase pgvector)]
    S -. chunk 800 / overlap 100 .-> E1[Ollama embeddings, local]
  end
  subgraph Chat["Workflow 2: Support chat"]
    C[Chat / website widget] --> A[AI Agent]
    A --> T1[store_policies: vector search]
    A --> T2[product_catalog: catalog tool]
    A --> M[Conversation memory]
    T1 --> V1
  end
```

## Stack
n8n (AI Agent, Qdrant Vector Store, Code Tool, Default Data Loader, Recursive Text Splitter, Chat Trigger) · Qdrant (Docker, runs locally) · OpenRouter (`openai/gpt-4.1-mini`, swappable for Claude or any other model in one field) · Ollama `nomic-embed-text` for local embeddings.

## Repository
| Path | What it is |
|---|---|
| `workflows/1_ingest_documents.json` | Upload form, then chunk, embed and store |
| `workflows/2_support_chat.json` | Chat agent with two tools and memory |
| `qdrant_credential.json` | n8n credential for the local Qdrant (`http://qdrant:6333`) |
| `workflows/supabase-variant/` + `supabase/setup.sql` | Same bot on Supabase pgvector, for a fully hosted setup |
| `docs/` | Sample store policies (shipping, returns, warranty, FAQ) |
| `workflows/3_evaluation.json`, `eval/golden_set.json` | Evaluation workflow and its 30-case golden set |
| `demo_questions.md` | Questions to try, including ones the bot must refuse |

## Run it yourself (everything local, only an OpenRouter key needed)
```bash
docker network create rag-net
docker run -d --name qdrant --network rag-net --restart unless-stopped -p 6333:6333 -v qdrant_data:/qdrant/storage qdrant/qdrant
docker run -d --name ollama --network rag-net --restart unless-stopped -v ollama_data:/root/.ollama ollama/ollama
docker exec ollama ollama pull nomic-embed-text
docker network connect rag-net <your-n8n-container>
docker cp qdrant_credential.json <your-n8n-container>:/tmp/ && docker exec <your-n8n-container> n8n import:credentials --input=/tmp/qdrant_credential.json
# same for ollama_credential.json
```
1. Import both files in `workflows/` into n8n and add an **OpenRouter** credential on the OpenRouter Chat Model node.
2. Activate workflow 1, open its form URL and upload the files in `docs/`.
3. Activate workflow 2 and open the chat URL from the Chat Trigger node.

## Possible extensions
Telegram/WhatsApp channel · human handoff to a helpdesk (email or Slack) · automatic re-sync from Google Drive · a larger held-out test set and scheduled evaluation runs.
