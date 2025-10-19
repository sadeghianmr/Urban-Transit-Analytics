from sqlalchemy import create_engine, Engine

# Import our settings directly from the config file
from config.settings import DATABASE_URL, DB_NAME, DB_USER

def get_db_engine() -> Engine:
    """
    Creates and returns a SQLAlchemy engine configured from config/settings.py.
    
    Returns:
        sqlalchemy.engine.Engine: The database connection engine.
    """
    
    # Check if the URL was loaded
    if not DATABASE_URL or not DB_NAME or not DB_USER:
         raise ValueError("Database settings are not configured. Check your .env and config/settings.py files.")

    engine = create_engine(DATABASE_URL)
    
    # Test the connection
    try:
        with engine.connect() as connection:
            print(f"Successfully connected to database '{DB_NAME}' as user '{DB_USER}'!")
    except Exception as e:
        print(f"Error: Could not connect to the database. \nDetails: {e}")
        raise

    return engine

if __name__ == "__main__":
    # This test will now work by reading from the centralized settings file
    get_db_engine()