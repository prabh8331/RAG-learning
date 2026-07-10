import os
from dotenv import load_dotenv
from chromadb import PersistentClient
from pathlib import Path
import cohere

load_dotenv(override=True)

DB_NAME = str(Path(__file__).parent / "preprocessed_db")
collection_name = "docs"

print(f"Connecting to DB at: {DB_NAME}")
chroma = PersistentClient(path=DB_NAME)
collection = chroma.get_or_create_collection(collection_name)

count = collection.count()
print(f"Collection count: {count}")

if count > 0:
    print("Sample document:")
    print(collection.peek(1))

# Test Cohere
print("\nTesting Cohere connection...")
cohere_client = cohere.ClientV2()
try:
    resp = cohere_client.embed(
        texts=["test"],
        model="embed-english-v3.0",
        input_type="search_query",
        embedding_types=["float"],
    )
    print("Cohere Embed: Success")
except Exception as e:
    print(f"Cohere Embed failed: {e}")
