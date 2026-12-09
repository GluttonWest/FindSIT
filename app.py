"""
app.py - Application Layer for FindSIT
Flask routes, REST APIs, input validation, and integration
between the Database Layer and Information Retrieval Layer.
"""

import os
from dotenv import load_dotenv
from flask import Flask, jsonify, render_template, request

import database
from ir_engine import IREngine

load_dotenv()

app = Flask(__name__)
app.config["SECRET_KEY"] = os.environ.get("SECRET_KEY", "findsit-dev-key")

# Initialize database and IR engine once at startup
database.init_db()
ir_engine = IREngine(model_name="all-MiniLM-L6-v2")


def refresh_ir_index():
    """Reload all Open items from the database and rebuild IR indexes/embeddings."""
    open_items = database.get_all_open_items()
    ir_engine.build_index(open_items)


refresh_ir_index()


@app.route("/")
def index():
    """Serve the main single-page frontend."""
    return render_template("index.html")


@app.route("/api/health", methods=["GET"])
def health():
    """Return system health, AI model status, and indexed item count."""
    return jsonify({
        "status": "ok",
        "semantic_available": ir_engine.semantic_available,
        "semantic_error": ir_engine.semantic_error,
        "indexed_items": len(ir_engine.items),
    })


@app.route("/api/search", methods=["GET"])
def search():
    """Search open items using the selected IR mode and filters."""
    query = request.args.get("q", "").strip()
    mode = request.args.get("mode", "hybrid").strip().lower()
    if mode not in ("keyword", "tfidf", "weighted", "hybrid"):
        mode = "hybrid"

    report_type = request.args.get("report_type", "").strip()
    if report_type not in ("Lost", "Found"):
        report_type = None

    category = request.args.get("category", "All").strip()

    search_output = ir_engine.search(
        query=query,
        mode=mode,
        report_type=report_type,
        category=category,
    )

    # Sanitize items so private contact details and hashes are never exposed
    sanitized_results = []
    for entry in search_output["results"]:
        sanitized_results.append({
            "item": database.sanitize_public_item(entry["item"]),
            "scores": entry["scores"],
            "matched_keywords": entry["matched_keywords"],
            "highlighted_attributes": entry["highlighted_attributes"],
        })

    search_output["results"] = sanitized_results
    return jsonify(search_output)


@app.route("/api/items", methods=["GET"])
def list_items():
    """List open items (used for browsing without a search query)."""
    report_type = request.args.get("report_type", "").strip()
    if report_type not in ("Lost", "Found"):
        report_type = None
    category = request.args.get("category", "All").strip()

    items = database.get_all_open_items(report_type=report_type, category=category)
    return jsonify({
        "total": len(items),
        "items": [database.sanitize_public_item(item) for item in items],
    })


@app.route("/api/items", methods=["POST"])
def create_item():
    """Register a new Lost or Found item report."""
    data = request.get_json(silent=True) or {}

    required = [
        "item_name", "category", "description",
        "location", "event_date", "report_type", "reporter_name",
    ]
    missing = [field for field in required if not str(data.get(field, "")).strip()]
    if missing:
        return jsonify({"error": f"Missing required fields: {', '.join(missing)}"}), 400

    if data["report_type"] not in ("Lost", "Found"):
        return jsonify({"error": "report_type must be 'Lost' or 'Found'"}), 400

    mobile = str(data.get("mobile_number", "")).strip()
    email = str(data.get("email_address", "")).strip()
    if not mobile and not email:
        return jsonify({"error": "Please provide at least a mobile number or email address."}), 400

    item_id, management_code = database.create_item(data)
    refresh_ir_index()

    return jsonify({
        "message": "Report submitted successfully.",
        "item_id": item_id,
        "management_code": management_code,
    }), 201


@app.route("/api/claims", methods=["POST"])
def submit_claim():
    """Submit an ownership claim for a found/lost item."""
    data = request.get_json(silent=True) or {}
    item_id = data.get("item_id")
    claimant_name = str(data.get("claimant_name", "")).strip()
    mobile = str(data.get("mobile_number", "")).strip()
    email = str(data.get("email_address", "")).strip()
    proof = str(data.get("proof_details", "")).strip()

    if not item_id or not claimant_name or not proof:
        return jsonify({"error": "Item ID, claimant name, and proof details are required."}), 400

    if not mobile and not email:
        return jsonify({"error": "Please provide at least a mobile number or email address."}), 400

    item = database.get_public_item_by_id(int(item_id))
    if not item:
        return jsonify({"error": "Item not found."}), 404
    if item["status"] != "Open":
        return jsonify({"error": "This item has already been marked as Returned."}), 400

    claim_id, claim_ref = database.create_claim(
        int(item_id), claimant_name, mobile, email, proof
    )
    return jsonify({
        "message": "Ownership claim submitted successfully.",
        "claim_id": claim_id,
        "claim_ref": claim_ref,
    }), 201


@app.route("/api/manage/item", methods=["POST"])
def manage_item():
    """Authenticate with item_id + management_code to view item and its claims."""
    data = request.get_json(silent=True) or {}
    try:
        item_id = int(data.get("item_id", 0))
    except (TypeError, ValueError):
        return jsonify({"error": "Invalid item ID."}), 400

    code = str(data.get("management_code", "")).strip()
    if not item_id or not code:
        return jsonify({"error": "Item ID and management code are required."}), 400

    item = database.verify_item_management(item_id, code)
    if not item:
        return jsonify({"error": "Invalid Item ID or Management Code."}), 403

    claims = database.get_claims_for_item(item_id, code)
    return jsonify({
        "item": database.sanitize_public_item(item),
        "claims": claims,
    })


@app.route("/api/manage/item/update", methods=["POST"])
def update_managed_item():
    """Update collection instructions or mark an item as Returned."""
    data = request.get_json(silent=True) or {}
    try:
        item_id = int(data.get("item_id", 0))
    except (TypeError, ValueError):
        return jsonify({"error": "Invalid item ID."}), 400

    code = str(data.get("management_code", "")).strip()
    collection_point = data.get("collection_point")
    return_instructions = data.get("return_instructions")
    status = data.get("status")

    ok = database.update_item_management(
        item_id, code, collection_point, return_instructions, status
    )
    if not ok:
        return jsonify({"error": "Unauthorized or invalid item ID."}), 403

    refresh_ir_index()
    return jsonify({"message": "Item updated successfully."})


@app.route("/api/manage/claim", methods=["POST"])
def decide_claim():
    """Accept or Reject an ownership claim."""
    data = request.get_json(silent=True) or {}
    try:
        item_id = int(data.get("item_id", 0))
        claim_id = int(data.get("claim_id", 0))
    except (TypeError, ValueError):
        return jsonify({"error": "Invalid IDs."}), 400

    code = str(data.get("management_code", "")).strip()
    new_status = str(data.get("status", "")).strip()

    if new_status not in ("Accepted", "Rejected"):
        return jsonify({"error": "Status must be 'Accepted' or 'Rejected'."}), 400

    ok = database.update_claim_status(item_id, claim_id, code, new_status)
    if not ok:
        return jsonify({"error": "Unauthorized or claim not found."}), 403

    return jsonify({"message": f"Claim #{claim_id} marked as {new_status}."})


@app.route("/api/claims/status", methods=["POST"])
def check_claim_status():
    """Check claim status using claim_id + private claim_ref."""
    data = request.get_json(silent=True) or {}
    try:
        claim_id = int(data.get("claim_id", 0))
    except (TypeError, ValueError):
        return jsonify({"error": "Invalid claim ID."}), 400

    claim_ref = str(data.get("claim_ref", "")).strip()
    if not claim_id or not claim_ref:
        return jsonify({"error": "Claim ID and Claim Reference are required."}), 400

    result = database.get_claim_status(claim_id, claim_ref)
    if not result:
        return jsonify({"error": "Invalid Claim ID or Claim Reference."}), 403

    return jsonify(result)


if __name__ == "__main__":
    port = int(os.environ.get("PORT", 5000))
    app.run(host="0.0.0.0", port=port, debug=True)
