# Urban Mobility Analytics Platform

### A Scalable Data Pipeline and Analysis Framework for Public Transit Systems

![GitHub last commit](https://img.shields.io/github/last-commit/sadeghianmr/urban-mobility-platform)
![GitHub repo size](https://img.shields.io/github/repo-size/sadeghianmr/urban-mobility-platform)
![License](https://img.shields.io/badge/license-MIT-blue.svg)

This project is an end-to-end data platform designed to ingest, process, analyze, and visualize public transit data from multiple cities. The goal is to create a scalable framework for benchmarking urban mobility networks on key performance indicators (KPIs) like reliability, frequency, and service coverage.

The pipeline is built on a foundation of **Python**, **PostgreSQL**, and **PostGIS**, allowing for powerful spatio-temporal analysis of transit operations.

---

## 🛠️ Technology Stack

| Category | Technologies |
| :--- | :--- |
| **Data Engineering** | Python, Pandas, SQLAlchemy |
| **Database** | PostgreSQL, PostGIS |
| **Data Ingestion** | `requests`, `gtfs-realtime-bindings`, `cron` |
| **Environment** | `python-dotenv`, Virtual Environments |
| **Data Visualization** | Tableau (planned) |
| **Code Management** | Git, GitHub |

---

## 📂 Project Structure

This project uses a scalable, modular structure to separate concerns.

```

📁 urban\_mobility\_platform/
├── 📄 .gitignore              \# Specifies files for Git to ignore (e.g., .env)
├── 📄 .env.example            \# A template for required environment variables
├── 📄 README.md                \# This project documentation
├── 📄 requirements.txt         \# Project dependencies
├── 📄 main.py                 \# Main entry point to run the ETL pipeline
|
├── 📁 config/
│   └── 📄 settings.py         \# Central configuration for paths, API endpoints
|
├── 📁 data/                   \# (Not tracked by Git) For raw/processed data
|
├── 📁 notebooks/
│   └── 📄 01\_initial\_exploration.ipynb
|
├── 📁 sql/
│   └── 📄 create\_schema.sql   \# SQL script to initialize the database tables
|
├── 📁 src/
│   ├── 📁 data\_ingestion/     \# Modules for collecting data
│   │   ├── 📄 gtfs\_downloader.py
│   │   └── 📄 weather\_collector.py
│   │
│   ├── 📁 database/           \# Modules for database interaction
│   │   └── 📄 db\_manager.py     \# Handles DB connections and engine creation
│   │
│   └── 📁 analysis/           \# Modules for KPI calculation
│       └── 📄 kpi\_calculator.py
│
└── 📁 tests/                  \# Unit and integration tests

````

---

## 🚀 Getting Started

Follow these steps to set up the project locally.

### 1. Prerequisites

* Python 3.10+
* [Postgres.app](https://postgresapp.com/) (Recommended for macOS)
* A TransLink Open API Key (or API key for your target agency)

### 2. Initial Setup

1.  **Clone the repository:**
    ```bash
    git clone [https://github.com/your-username/urban-mobility-platform.git](https://github.com/your-username/urban-mobility-platform.git)
    cd urban-mobility-platform
    ```

2.  **Create and activate a virtual environment:**
    ```bash
    python -m venv venv
    source venv/bin/activate
    ```

3.  **Install dependencies:**
    ```bash
    pip install -r requirements.txt
    ```

4.  **Set up environment variables:**
    Copy the template and fill in your credentials.
    ```bash
    cp .env.example .env
    ```
    Now, edit the `.env` file with your details:
    ```env
    DB_USER="transit_admin"
    DB_PASSWORD="your_postgres_password"
    DB_HOST="localhost"
    DB_PORT="5432"
    DB_NAME="urban_mobility"
    TRANSLINK_API_KEY="your_api_key_here"
    ```

### 3. Database Setup

1.  **Start your Postgres server** (Launch Postgres.app).

2.  **Create the database and user:**
    Open your terminal and connect to the default `postgres` database:
    ```bash
    psql postgres
    ```
    Inside `psql`, run these commands:
    ```sql
    -- Create your user (role)
    CREATE USER transit_admin WITH PASSWORD 'your_postgres_password';
    
    -- Create the database and assign ownership
    CREATE DATABASE urban_mobility OWNER transit_admin;
    
    -- Connect to your new database
    \c urban_mobility
    
    -- ACTIVATE the PostGIS extension (CRITICAL)
    CREATE EXTENSION postgis;
    
    -- Quit psql
    \q
    ```

3.  **Build the database tables:**
    Run the schema script. This will build all the tables defined in `sql/create_schema.sql`.
    ```bash
    psql -U transit_admin -d urban_mobility -f sql/create_schema.sql
    ```

### 4. Test the Connection

Run the `db_manager.py` script to confirm your Python environment can connect to your new database.

```bash
python src/database/db_manager.py
````

You should see:
`Successfully connected to database 'urban_mobility' as user 'transit_admin'!`

-----

## 🏃‍♀️ How to Run the Pipeline

*(These are the next steps to be developed)*

1.  **Run the Static Data Importer:**
    This script will download the static GTFS `.zip` file, unzip it, and populate the `agency`, `routes`, `stops`, `trips`, and `stop_times` tables.

    ```bash
    python main.py --run-static-import
    ```

2.  **Run the Live Data Collector:**
    This script will run continuously to fetch live vehicle positions and trip delays, logging them to the `vehicle_positions_log` and `trip_updates_log` tables.

    ```bash
    python main.py --run-live-collector
    ```

-----

## 🔮 Future Work

This platform is a foundation. Future development will focus on:

  * **[ ] Predictive Modeling:** Build a machine learning model to predict transit delays.
  * **[ ] Advanced Analytics:** Analyze bus bunching, headway regularity, and route performance.
  * **[ ] Transit Equity Analysis:** Integrate census data to analyze service quality across different socioeconomic areas.
  * **[ ] Dashboard:** Connect Tableau to the database to create a public-facing analytics dashboard.

