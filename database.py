"""
database.py - Data Storage Layer for FindSIT
Handles SQLite database initialization, parameterized queries,
item & claim CRUD operations, and SHA-256 hashing for private access codes.
"""

import hashlib
import os
import secrets
import sqlite3
import string

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DEFAULT_DB_PATH = os.path.join(BASE_DIR, "findsit.db")
SETUP_SQL_PATH = os.path.join(BASE_DIR, "setup.sql")


def get_db_path():
    """Return the configured SQLite database path."""
    return os.environ.get("DB_PATH", DEFAULT_DB_PATH)


def get_connection():
    """Create and return a SQLite connection with Row factory enabled."""
    conn = sqlite3.connect(get_db_path())
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON;")
    return conn


def hash_code(plain_code: str) -> str:
    """Return SHA-256 hex digest of a private management or claim code."""
    return hashlib.sha256(plain_code.strip().encode("utf-8")).hexdigest()


def generate_code(length: int = 8) -> str:
    """Generate a random uppercase alphanumeric access code."""
    alphabet = string.ascii_uppercase + string.digits
    return "".join(secrets.choice(alphabet) for _ in range(length))


def init_db():
    """Initialize the database from setup.sql if the items table does not exist."""
    conn = get_connection()
    try:
        cursor = conn.cursor()
        cursor.execute(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='items';"
        )
        if cursor.fetchone() is None:
            with open(SETUP_SQL_PATH, "r", encoding="utf-8") as f:
                sql_script = f.read()
            conn.executescript(sql_script)
            conn.commit()
    finally:
        conn.close()


def sanitize_public_item(row) -> dict:
    """
    Convert an item DB row to a public dictionary.
    Excludes private contact info (mobile_number, email_address) and management_code_hash.
    """
    return {
        "id": row["id"],
        "item_name": row["item_name"],
        "category": row["category"],
        "colour": row["colour"] or "",
        "shape": row["shape"] or "",
        "brand": row["brand"] or "",
        "description": row["description"],
        "location": row["location"],
        "event_date": row["event_date"],
        "report_type": row["report_type"],
        "reporter_name": row["reporter_name"],
        "collection_point": row["collection_point"] or "",
        "return_instructions": row["return_instructions"] or "",
        "status": row["status"],
        "created_at": row["created_at"],
    }


def get_all_open_items(report_type: str = None, category: str = None) -> list:
    """Fetch all Open items, optionally filtered by report_type and category."""
    conn = get_connection()
    try:
        query = "SELECT * FROM items WHERE status = 'Open'"
        params = []
        if report_type in ("Lost", "Found"):
            query += " AND report_type = ?"
            params.append(report_type)
        if category and category.lower() != "all":
            query += " AND LOWER(category) = LOWER(?)"
            params.append(category.strip())
        query += " ORDER BY id DESC"
        rows = conn.execute(query, params).fetchall()
        return [dict(r) for r in rows]
    finally:
        conn.close()


def get_public_item_by_id(item_id: int) -> dict | None:
    """Fetch a single item's public fields by ID."""
    conn = get_connection()
    try:
        row = conn.execute("SELECT * FROM items WHERE id = ?", (item_id,)).fetchone()
        return sanitize_public_item(row) if row else None
    finally:
        conn.close()


def create_item(data: dict) -> tuple[int, str]:
    """
    Insert a new lost/found item report.
    Returns (item_id, plain_management_code).
    """
    plain_code = generate_code(8)
    code_hash = hash_code(plain_code)

    conn = get_connection()
    try:
        cursor = conn.cursor()
        cursor.execute(
            """
            INSERT INTO items (
                item_name, category, colour, shape, brand, description, location,
                event_date, report_type, reporter_name, mobile_number, email_address,
                collection_point, return_instructions, status, management_code_hash
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'Open', ?)
            """,
            (
                data["item_name"].strip(),
                data["category"].strip(),
                data.get("colour", "").strip(),
                data.get("shape", "").strip(),
                data.get("brand", "").strip(),
                data["description"].strip(),
                data["location"].strip(),
                data["event_date"].strip(),
                data["report_type"].strip(),
                data["reporter_name"].strip(),
                data.get("mobile_number", "").strip(),
                data.get("email_address", "").strip(),
                data.get("collection_point", "").strip(),
                data.get("return_instructions", "").strip(),
                code_hash,
            ),
        )
        conn.commit()
        return cursor.lastrowid, plain_code
    finally:
        conn.close()


def verify_item_management(item_id: int, management_code: str) -> dict | None:
    """Verify item_id + management_code. Returns full item dict if valid, else None."""
    conn = get_connection()
    try:
        row = conn.execute("SELECT * FROM items WHERE id = ?", (item_id,)).fetchone()
        if not row:
            return None
        if row["management_code_hash"] != hash_code(management_code):
            return None
        return dict(row)
    finally:
        conn.close()


def update_item_management(
    item_id: int,
    management_code: str,
    collection_point: str = None,
    return_instructions: str = None,
    status: str = None,
) -> bool:
    """Update collection instructions or mark item as Returned after verifying code."""
    item = verify_item_management(item_id, management_code)
    if not item:
        return False

    new_cp = collection_point.strip() if collection_point is not None else item["collection_point"]
    new_ri = return_instructions.strip() if return_instructions is not None else item["return_instructions"]
    new_status = status if status in ("Open", "Returned") else item["status"]

    conn = get_connection()
    try:
        conn.execute(
            """
            UPDATE items
            SET collection_point = ?, return_instructions = ?, status = ?
            WHERE id = ?
            """,
            (new_cp, new_ri, new_status, item_id),
        )
        conn.commit()
        return True
    finally:
        conn.close()


def create_claim(
    item_id: int,
    claimant_name: str,
    mobile_number: str,
    email_address: str,
    proof_details: str,
) -> tuple[int, str]:
    """
    Submit an ownership claim for an item.
    Returns (claim_id, plain_claim_ref).
    """
    plain_ref = generate_code(8)
    ref_hash = hash_code(plain_ref)

    conn = get_connection()
    try:
        cursor = conn.cursor()
        cursor.execute(
            """
            INSERT INTO claims (
                item_id, claimant_name, mobile_number, email_address,
                proof_details, status, claim_ref_hash
            ) VALUES (?, ?, ?, ?, ?, 'Pending', ?)
            """,
            (
                item_id,
                claimant_name.strip(),
                mobile_number.strip(),
                email_address.strip(),
                proof_details.strip(),
                ref_hash,
            ),
        )
        conn.commit()
        return cursor.lastrowid, plain_ref
    finally:
        conn.close()


def get_claims_for_item(item_id: int, management_code: str) -> list | None:
    """Return all claims for an item if management_code is valid, else None."""
    if not verify_item_management(item_id, management_code):
        return None
    conn = get_connection()
    try:
        rows = conn.execute(
            """
            SELECT id, item_id, claimant_name, mobile_number, email_address,
                   proof_details, status, created_at
            FROM claims
            WHERE item_id = ?
            ORDER BY id DESC
            """,
            (item_id,),
        ).fetchall()
        return [dict(r) for r in rows]
    finally:
        conn.close()


def update_claim_status(
    item_id: int, claim_id: int, management_code: str, new_status: str
) -> bool:
    """Accept or Reject a claim after verifying the item's management code."""
    if new_status not in ("Accepted", "Rejected"):
        return False
    if not verify_item_management(item_id, management_code):
        return False
    conn = get_connection()
    try:
        cursor = conn.execute(
            "UPDATE claims SET status = ? WHERE id = ? AND item_id = ?",
            (new_status, claim_id, item_id),
        )
        conn.commit()
        return cursor.rowcount > 0
    finally:
        conn.close()


def get_claim_status(claim_id: int, claim_ref: str) -> dict | None:
    """
    Check claim status using claim_id + private claim_ref.
    If Accepted, also return finder's contact details and collection instructions.
    """
    conn = get_connection()
    try:
        claim = conn.execute(
            "SELECT * FROM claims WHERE id = ?", (claim_id,)
        ).fetchone()
        if not claim or claim["claim_ref_hash"] != hash_code(claim_ref):
            return None

        result = {
            "claim_id": claim["id"],
            "item_id": claim["item_id"],
            "claimant_name": claim["claimant_name"],
            "status": claim["status"],
            "created_at": claim["created_at"],
        }

        if claim["status"] == "Accepted":
            item = conn.execute(
                """
                SELECT item_name, reporter_name, mobile_number, email_address,
                       collection_point, return_instructions
                FROM items WHERE id = ?
                """,
                (claim["item_id"],),
            ).fetchone()
            if item:
                result["contact_details"] = {
                    "item_name": item["item_name"],
                    "reporter_name": item["reporter_name"],
                    "mobile_number": item["mobile_number"] or "",
                    "email_address": item["email_address"] or "",
                    "collection_point": item["collection_point"] or "",
                    "return_instructions": item["return_instructions"] or "",
                }
        return result
    finally:
        conn.close()
