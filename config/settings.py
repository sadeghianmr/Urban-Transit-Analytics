import os
from dotenv import load_dotenv
from pathlib import Path

# --- Load Environment Variables ---
# This line finds the .env file in your project root and loads its variables.
load_dotenv()

# --- Project Root Path ---
# This gives us a reliable, absolute path to the project's root folder.
# Path(__file__) is this file. .parent is 'config/'. .parent again is the project root.
PROJECT_ROOT = Path(__file__).parent.parent

# --- Database Configuration ---
# Read all the secret database credentials from the .env file.
DB_USER = os.getenv("DB_USER")
DB_PASSWORD = os.getenv("DB_PASSWORD")
DB_HOST = os.getenv("DB_HOST")
DB_PORT = os.getenv("DB_PORT")
DB_NAME = os.getenv("DB_NAME")

# Create the (secret) database URL.
# This is the only place we build this URL.
DATABASE_URL = f"postgresql://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}"

# --- API Configuration ---
# Read the secret API key from the .env file.
TRANSLINK_API_KEY = os.getenv("TRANSLINK_API_KEY")

# --- Static Data URLs (Non-Secret) ---
# This is the public URL for the TransLink static data.
# If it ever changes, we only need to update it here.
GTFS_STATIC_URL = "https://transitfeeds.com/p/translink-vancouver/29/latest/download"

# --- Local File Paths ---
# Create reliable paths to our data folders
DATA_DIR = PROJECT_ROOT / "data"
RAW_DATA_DIR = DATA_DIR / "raw"
PROCESSED_DATA_DIR = DATA_DIR / "processed"