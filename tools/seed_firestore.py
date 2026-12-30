import json
import os
from pathlib import Path

import firebase_admin
from firebase_admin import credentials, firestore

ROOT = Path(__file__).resolve().parents[1]

CATALOG_PATH = ROOT / "assets" / "data" / "sign_catalog.json"

CREDENTIAL_PATH = os.environ.get(
    "GOOGLE_APPLICATION_CREDENTIALS"
)

if not CREDENTIAL_PATH:
    raise SystemExit(
        "GOOGLE_APPLICATION_CREDENTIALS belum diatur."
    )

catalog = json.loads(
    CATALOG_PATH.read_text(encoding="utf-8")
)

# Periksa seluruh gambar sebelum mengunggah data.
missing_images = []

for sign in catalog:
    class_id = int(sign["classId"])

    image_asset = (
        f"assets/signs/class_{class_id:02d}.png"
    )

    if not (ROOT / image_asset).is_file():
        missing_images.append(image_asset)

if missing_images:
    print("Gambar berikut belum tersedia:")

    for path in missing_images:
        print("-", path)

    raise SystemExit(
        "Lengkapi gambar terlebih dahulu."
    )

cred = credentials.Certificate(CREDENTIAL_PATH)

if not firebase_admin._apps:
    firebase_admin.initialize_app(cred)

db = firestore.client()

for sign in catalog:
    class_id = int(sign["classId"])

    image_asset = (
        f"assets/signs/class_{class_id:02d}.png"
    )

    sign_document = {
        **sign,
        "imageAsset": image_asset,
    }

    db.collection("sign_catalog") \
        .document(str(class_id)) \
        .set(sign_document)

    question_document = {
        "prompt": sign["quizPrompt"],
        "answerClassId": class_id,
        "explanation": sign["meaning"],
        "imageAsset": image_asset,
    }

    db.collection("quiz_questions") \
        .document(str(class_id)) \
        .set(question_document)

print(
    f"Berhasil mengunggah {len(catalog)} katalog "
    "dan soal beserta referensi gambarnya."
)