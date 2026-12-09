# FindSIT – AI-Integrated Lost and Found Information Retrieval System

**FindSIT** is a campus-level Information Retrieval (IR) micro-project built for **Siddaganga Institute of Technology (SIT), Tumakuru** (Course: *Information Retrieval*, S5CCSPE01, V Sem B.E. AI&DS / AIML). It helps students report, search, and recover lost belongings using classical IR algorithms combined with AI semantic embeddings.

---

## 1. Abstract, Problem Statement & Objectives

- **Problem Statement:** Students frequently misplace wallets, ID cards, calculators, water bottles, and electronics across campus. Traditional notice boards or unindexed chat groups rely on exact keyword matches and fail when descriptions use synonyms or conceptual phrasing.
- **Objectives:**
  1. Implement a modular 4-layer IR web application using Python, Flask, SQLite, Scikit-learn, and Sentence Transformers.
  2. Support four retrieval modes: Basic Keyword Matching, TF-IDF + Cosine Similarity, Weighted Zone Scoring, and AI Hybrid Semantic Retrieval.
  3. Provide explainable IR metrics (preprocessed tokens, inverted index hits, component scores, execution time) in the UI.
  4. Protect user privacy using hashed management/claim codes and manual ownership verification.

---

## 2. Technology Stack

- **Frontend:** HTML5, CSS3, Vanilla JavaScript (Fetch API)
- **Backend:** Python 3.13, Flask
- **Database:** SQLite (`findsit.db`, initialized from `setup.sql`) — chosen over MySQL for zero-configuration local execution on a standard laptop.
- **IR & ML:** Scikit-learn (`TfidfVectorizer`, `cosine_similarity`), NumPy, `difflib`
- **AI Semantic Model:** `sentence-transformers` (`all-MiniLM-L6-v2`, CPU-friendly)

---

## 3. System Architecture & Workflows

```mermaid
flowchart TD
    UI["Presentation Layer (HTML / CSS / Vanilla JS)"] -->|Fetch API| API["Application Layer (Flask REST APIs)"]
    API --> IR["IR & AI Layer (ir_engine.py)"]
    API --> DB["Data Storage Layer (database.py + SQLite)"]
    IR -->|Inverted Index + TF-IDF + Zone + MiniLM| API
```

### Database ER Diagram

```mermaid
erDiagram
    ITEMS ||--o{ CLAIMS : has
    ITEMS {
        int id PK
        string item_name
        string category
        string colour
        string shape
        string brand
        string description
        string location
        string event_date
        string report_type
        string reporter_name
        string mobile_number
        string email_address
        string collection_point
        string return_instructions
        string status
        string management_code_hash
    }
    CLAIMS {
        int id PK
        int item_id FK
        string claimant_name
        string mobile_number
        string email_address
        string proof_details
        string status
        string claim_ref_hash
    }
```

---

## 4. Project Directory Structure

```text
FindSIT/
├── app.py              # Flask routes, validation, API endpoints
├── ir_engine.py        # Preprocessing, Inverted Index, TF-IDF, Zone Scoring, MiniLM
├── database.py         # SQLite connection, CRUD, SHA-256 code hashing
├── setup.sql           # Schema + 75 synthetic SIT campus records
├── templates/
│   └── index.html      # Single-page responsive UI
├── static/
│   ├── style.css       # Clean campus styling
│   ├── script.js       # Fetch API & dynamic rendering
│   └── images/         # SIT logo & campus photos
├── .env.example
├── .gitignore
├── requirements.txt
└── README.md
```

---

## 5. Core IR Algorithms & Formulas

1. **Text Preprocessing:** Lowercasing → punctuation removal → tokenization → stop-word removal → synonym normalization (`grey→gray`, `mobile→phone`, `circular→round`, `spectacles→glasses`, `rucksack→backpack`) → `difflib` spelling correction.
2. **Inverted Index & Boolean OR Retrieval:** Python `dict[str, set[int]]` mapping each token to item IDs. Queries retrieve the union of posting lists.
3. **TF-IDF & Cosine Similarity:** Combines `item_name`, `category`, `colour`, `shape`, `brand`, `description`, and `location` into a document, vectorized with `TfidfVectorizer`.
4. **Weighted Zone Scoring:**
   $$\text{ZoneScore}(q, d) = 0.30\,S_{\text{name}} + 0.20\,S_{\text{desc}} + 0.15\,S_{\text{colour}} + 0.15\,S_{\text{loc}} + 0.10\,S_{\text{cat}} + 0.05\,S_{\text{shape}} + 0.05\,S_{\text{brand}}$$
5. **AI Hybrid Semantic Retrieval:** Uses `all-MiniLM-L6-v2` to encode natural item descriptions and queries, clamping negative cosine similarities to `0.0`:
   $$\text{FinalScore} = 0.6 \times \text{TF-IDF Score} + 0.4 \times \text{Semantic Similarity Score}$$
   If the AI model fails to load, the system automatically falls back to TF-IDF retrieval.

---

## 6. API Endpoints

| Endpoint | Method | Description |
|---|---|---|
| `/api/health` | GET | System status, AI availability, indexed item count |
| `/api/search` | GET | Search open items (`q`, `mode`, `report_type`, `category`) |
| `/api/items` | GET / POST | List open items or submit a new Lost/Found report |
| `/api/claims` | POST | Submit an ownership claim (returns `claim_id` & `claim_ref`) |
| `/api/manage/item` | POST | Verify `item_id` + `management_code` and view claims |
| `/api/manage/item/update` | POST | Update collection instructions or mark as `Returned` |
| `/api/manage/claim` | POST | Accept or Reject a pending claim |
| `/api/claims/status` | POST | Check claim status; reveals contact details if `Accepted` |

---

## 7. Installation & Execution

```bash
cd FindSIT
pip install -r requirements.txt
python app.py
```
Open `http://127.0.0.1:5000` in your browser. The SQLite database (`findsit.db`) is automatically initialized from `setup.sql` on first run.

---

## 8. Measured Evaluation Results (12 Test Queries)

Evaluated across 72 open synthetic campus records:

| Retrieval Mode | Avg Precision@5 | Avg Recall@5 | Avg Query Time |
|---|---:|---:|---:|
| Basic Keyword Matching | 0.417 | 0.723 | 1.69 ms |
| TF-IDF + Cosine Similarity | 0.467 | 0.783 | 1.38 ms |
| Weighted Zone Scoring | 0.450 | 0.778 | 1.54 ms |
| **AI Hybrid Semantic (Default)** | **0.567** | **0.861** | **11.99 ms** |

**Observation:** AI Hybrid Semantic Retrieval achieves the highest Precision@5 (0.567) and Recall@5 (0.861) because it retrieves conceptual queries without exact keyword overlap (e.g., *"something used for calculations"* → *Scientific Calculator*) while remaining fast (~12 ms per query on CPU).

---

## 9. Limitations & Future Enhancements

- **Limitations:** Single-node SQLite storage; in-memory TF-IDF/embedding rebuilds on item updates (fast for <10k items).
- **Future Enhancements:** Image-based similarity search (CLIP), campus map pinpointing, and MySQL/PostgreSQL migration for multi-campus deployment.

---

## 9. Technical Viva Questions (Quick Reference)

1. **Why use Hybrid Retrieval instead of pure TF-IDF?** TF-IDF requires exact lexical overlap, whereas `all-MiniLM-L6-v2` captures semantic meaning (e.g., *"something used for calculations"* → *Scientific Calculator*).
2. **Why exclude returned items and private contact details from the IR index?** Returned items clutter active search results, and private contact/hash fields must never be exposed or searchable.
3. **How does Weighted Zone Scoring improve accuracy?** Matching a term in `item_name` (30%) or `colour` (15%) is stronger evidence than a passing mention in `description` (20%).
