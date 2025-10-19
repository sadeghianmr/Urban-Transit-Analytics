# In main.py
import sys
from src.database import db_manager
from src.data_ingestion import gtfs_downloader

if __name__ == "__main__":
    if len(sys.argv) > 1:
        command = sys.argv[1]

        if command == "--test-db":
            print("Testing database connection...")
            db_manager.get_db_engine()
        
        elif command == "--import-static":
            print("Importing static GTFS data...")
            # We'll add this function next
            # gtfs_downloader.run_static_import() 
        
        else:
            print(f"Unknown command: {command}")
    else:
        print("Please provide a command.")