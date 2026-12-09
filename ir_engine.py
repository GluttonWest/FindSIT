"""
ir_engine.py - Information Retrieval & AI Semantic Layer for FindSIT
Implements:
1. Text Preprocessing (lowercasing, punctuation removal, tokenization, stop-words, synonyms, difflib)
2. Inverted Index & Boolean OR Retrieval
3. TF-IDF Vector Space Model & Cosine Similarity
4. Weighted Zone Scoring (30% name, 20% desc, 15% colour, 15% location, 10% category, 5% shape, 5% brand)
5. AI Semantic Retrieval using SentenceTransformer ('all-MiniLM-L6-v2')
6. Hybrid Ranking: Final Score = 0.6 * TF-IDF + 0.4 * Semantic Similarity
"""

import difflib
import re
import time
import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

# Standard English stop words (lightweight, no external NLTK download needed)
STOP_WORDS = {
    "a", "an", "and", "are", "as", "at", "be", "by", "for", "from", "has",
    "he", "in", "is", "it", "its", "of", "on", "that", "the", "to", "was",
    "were", "will", "with", "i", "my", "me", "near", "around", "inside",
    "used", "something", "someone", "lost", "found", "item", "please"
}

# Synonym dictionary for query & document normalization
SYNONYM_MAP = {
    "grey": "gray",
    "mobile": "phone",
    "smartphone": "phone",
    "cellphone": "phone",
    "circular": "round",
    "spectacles": "glasses",
    "eyeglasses": "glasses",
    "rucksack": "backpack",
    "bagpack": "backpack",
    "pendrive": "usb",
    "flashdrive": "usb",
    "earphones": "headphones",
    "earbuds": "headphones",
    "headset": "headphones",
    "purse": "wallet",
    "flask": "bottle",
}

# Weighted Zone Scoring weights (sum = 1.00)
ZONE_WEIGHTS = {
    "item_name": 0.30,
    "description": 0.20,
    "colour": 0.15,
    "location": 0.15,
    "category": 0.10,
    "shape": 0.05,
    "brand": 0.05,
}

SEMANTIC_THRESHOLD = 0.25


def preprocess_text(text: str, vocab: set = None) -> list[str]:
    """
    Preprocess text: lowercase, remove punctuation, tokenize,
    remove stop words, normalize synonyms, and optionally spell-correct.
    """
    if not text:
        return []
    text = text.lower()
    text = re.sub(r"[^a-z0-9\s]", " ", text)
    raw_tokens = text.split()

    tokens = []
    for tok in raw_tokens:
        if tok in STOP_WORDS or len(tok) <= 1:
            continue
        tok = SYNONYM_MAP.get(tok, tok)
        if vocab and tok not in vocab and len(tok) > 3:
            matches = difflib.get_close_matches(tok, vocab, n=1, cutoff=0.82)
            if matches:
                tok = matches[0]
        tokens.append(tok)
    return tokens


class IREngine:
    """Encapsulates traditional IR indexes and AI semantic embeddings."""

    def __init__(self, model_name: str = "all-MiniLM-L6-v2"):
        self.items = []
        self.item_id_to_idx = {}
        self.inverted_index = {}  # term -> set of item IDs
        self.vocab = set()
        self.zone_tokens = {}  # item_id -> {zone: set(tokens)}

        self.tfidf_vectorizer = TfidfVectorizer()
        self.tfidf_matrix = None

        # AI Semantic Model
        self.semantic_model = None
        self.semantic_available = False
        self.semantic_embeddings = None
        self.semantic_error = None

        try:
            from sentence_transformers import SentenceTransformer
            self.semantic_model = SentenceTransformer(model_name)
            self.semantic_available = True
        except Exception as exc:
            self.semantic_available = False
            self.semantic_error = str(exc)

    def build_index(self, items: list[dict]):
        """Build inverted index, TF-IDF matrix, zone tokens, and semantic embeddings."""
        self.items = items
        self.item_id_to_idx = {item["id"]: idx for idx, item in enumerate(items)}
        self.inverted_index = {}
        self.vocab = set()
        self.zone_tokens = {}

        if not items:
            self.tfidf_matrix = None
            self.semantic_embeddings = None
            return

        preprocessed_docs = []
        semantic_texts = []

        for item in items:
            item_id = item["id"]
            # Combine searchable attributes
            combined_text = " ".join([
                item.get("item_name", ""),
                item.get("category", ""),
                item.get("colour", ""),
                item.get("shape", ""),
                item.get("brand", ""),
                item.get("description", ""),
                item.get("location", ""),
            ])
            tokens = preprocess_text(combined_text)
            preprocessed_docs.append(" ".join(tokens))

            # Update inverted index & vocabulary
            for tok in set(tokens):
                self.vocab.add(tok)
                if tok not in self.inverted_index:
                    self.inverted_index[tok] = set()
                self.inverted_index[tok].add(item_id)

            # Precompute tokens per zone for Weighted Zone Scoring
            self.zone_tokens[item_id] = {
                zone: set(preprocess_text(item.get(zone, "")))
                for zone in ZONE_WEIGHTS
            }

            # Natural, readable text for semantic embeddings
            natural_desc = (
                f"{item.get('colour', '')} {item.get('brand', '')} "
                f"{item.get('item_name', '')} ({item.get('category', '')}, "
                f"{item.get('shape', '')}) - {item.get('description', '')}. "
                f"Location: {item.get('location', '')}."
            ).strip()
            semantic_texts.append(natural_desc)

        # Build TF-IDF matrix
        self.tfidf_matrix = self.tfidf_vectorizer.fit_transform(preprocessed_docs)

        # Build semantic embeddings if model is available
        if self.semantic_available and self.semantic_model is not None:
            self.semantic_embeddings = self.semantic_model.encode(
                semantic_texts, normalize_embeddings=True
            )

    def _get_matched_attributes(self, item: dict, query_tokens: list[str]) -> tuple[list[str], list[str]]:
        """Return (matched_keywords, highlighted_attributes) for explainability."""
        if not query_tokens:
            return [], []
        q_set = set(query_tokens)
        matched_keywords = set()
        highlighted_attrs = []

        for zone in ZONE_WEIGHTS:
            z_tokens = self.zone_tokens.get(item["id"], {}).get(zone, set())
            overlap = q_set.intersection(z_tokens)
            if overlap:
                matched_keywords.update(overlap)
                highlighted_attrs.append(zone)

        return sorted(matched_keywords), highlighted_attrs

    def search(
        self,
        query: str,
        mode: str = "hybrid",
        report_type: str = None,
        category: str = None,
    ) -> dict:
        """
        Execute search using one of 4 modes:
        - 'keyword': Basic Inverted Index OR-based matching
        - 'tfidf': TF-IDF + Cosine Similarity
        - 'weighted': Weighted Zone Scoring
        - 'hybrid': 0.6 * TF-IDF + 0.4 * Semantic Similarity (default)
        """
        start_time = time.perf_counter()
        query = (query or "").strip()
        query_tokens = preprocess_text(query, vocab=self.vocab)

        # Handle empty query gracefully
        if not query:
            return {
                "query": query,
                "preprocessed_tokens": [],
                "mode": mode,
                "semantic_available": self.semantic_available,
                "inverted_index_matches": 0,
                "candidate_count": 0,
                "total_results": 0,
                "execution_time_ms": round((time.perf_counter() - start_time) * 1000, 2),
                "results": [],
            }

        # Filter indices by report_type and category
        valid_indices = []
        for idx, item in enumerate(self.items):
            if report_type in ("Lost", "Found") and item["report_type"] != report_type:
                continue
            if category and category.lower() != "all" and item["category"].lower() != category.lower():
                continue
            valid_indices.append(idx)

        # Step 1: Inverted Index Boolean OR Retrieval
        inverted_match_ids = set()
        for tok in query_tokens:
            if tok in self.inverted_index:
                inverted_match_ids.update(self.inverted_index[tok])

        # Step 2: TF-IDF Cosine Similarity
        tfidf_scores = np.zeros(len(self.items))
        if self.tfidf_matrix is not None and query_tokens:
            q_vec = self.tfidf_vectorizer.transform([" ".join(query_tokens)])
            tfidf_scores = cosine_similarity(q_vec, self.tfidf_matrix).flatten()

        # Step 3: Semantic Similarity
        semantic_scores = np.zeros(len(self.items))
        if mode == "hybrid" and self.semantic_available and self.semantic_embeddings is not None:
            q_emb = self.semantic_model.encode([query], normalize_embeddings=True)
            raw_sem = np.dot(self.semantic_embeddings, q_emb[0])
            semantic_scores = np.clip(raw_sem, 0.0, 1.0)

        # Step 4: Score and rank valid candidates
        scored_results = []
        q_set = set(query_tokens)

        for idx in valid_indices:
            item = self.items[idx]
            item_id = item["id"]
            t_score = float(tfidf_scores[idx])
            s_score = float(semantic_scores[idx])

            # Weighted Zone Score
            w_score = 0.0
            if q_set:
                for zone, weight in ZONE_WEIGHTS.items():
                    z_tokens = self.zone_tokens.get(item_id, {}).get(zone, set())
                    if z_tokens:
                        overlap = len(q_set.intersection(z_tokens)) / len(q_set)
                        w_score += weight * overlap

            # Keyword Score
            k_score = 0.0
            if q_set and item_id in inverted_match_ids:
                all_item_tokens = set().union(*self.zone_tokens.get(item_id, {}).values())
                k_score = len(q_set.intersection(all_item_tokens)) / len(q_set)

            # Select final score based on mode
            if mode == "keyword":
                final_score = k_score
                if final_score <= 0:
                    continue
            elif mode == "tfidf":
                final_score = t_score
                if final_score <= 0:
                    continue
            elif mode == "weighted":
                final_score = w_score
                if final_score <= 0:
                    continue
            else:  # hybrid (default)
                if self.semantic_available:
                    final_score = 0.6 * t_score + 0.4 * s_score
                    # Exclude unrelated records
                    if t_score <= 0 and s_score < SEMANTIC_THRESHOLD:
                        continue
                else:
                    # Fallback to TF-IDF if AI model failed to load
                    final_score = t_score
                    if final_score <= 0:
                        continue

            matched_kw, highlighted_attrs = self._get_matched_attributes(item, query_tokens)
            scored_results.append({
                "item": item,
                "scores": {
                    "final_score": round(final_score, 4),
                    "tfidf_score": round(t_score, 4),
                    "semantic_score": round(s_score, 4),
                    "weighted_score": round(w_score, 4),
                    "keyword_score": round(k_score, 4),
                },
                "matched_keywords": matched_kw,
                "highlighted_attributes": highlighted_attrs,
            })

        scored_results.sort(key=lambda x: x["scores"]["final_score"], reverse=True)
        elapsed_ms = round((time.perf_counter() - start_time) * 1000, 2)

        return {
            "query": query,
            "preprocessed_tokens": query_tokens,
            "mode": mode,
            "semantic_available": self.semantic_available,
            "semantic_error": self.semantic_error,
            "inverted_index_matches": len(inverted_match_ids),
            "candidate_count": len(valid_indices),
            "total_results": len(scored_results),
            "execution_time_ms": elapsed_ms,
            "results": scored_results,
        }
