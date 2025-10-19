-- --------------------------------------------------
-- 1. ENABLE EXTENSIONS
-- --------------------------------------------------
-- Enable PostGIS for geographic data types and functions
CREATE EXTENSION IF NOT EXISTS postgis;

-- --------------------------------------------------
-- 2. GTFS STATIC TABLES
-- --------------------------------------------------
-- These tables hold the scheduled, static data.

-- Drop tables in reverse order of dependency to avoid errors
DROP TABLE IF EXISTS stop_times;
DROP TABLE IF EXISTS trips;
DROP TABLE IF EXISTS stops;
DROP TABLE IF EXISTS routes;
DROP TABLE IF EXISTS agency;

-- Table: agency
-- (Stores who runs the service)
CREATE TABLE agency (
    agency_id TEXT PRIMARY KEY,
    agency_name TEXT NOT NULL,
    agency_url TEXT NOT NULL,
    agency_timezone TEXT NOT NULL,
    agency_lang TEXT,
    agency_phone TEXT
);
COMMENT ON TABLE agency IS 'Transit agency providing the data.';

-- Table: routes
-- (Stores all the individual routes, e.g., "99 B-Line")
CREATE TABLE routes (
    route_id TEXT PRIMARY KEY,
    agency_id TEXT REFERENCES agency(agency_id),
    route_short_name TEXT,
    route_long_name TEXT NOT NULL,
    route_desc TEXT,
    route_type INTEGER NOT NULL,
    route_url TEXT,
    route_color TEXT,
    route_text_color TEXT
);
COMMENT ON TABLE routes IS 'All transit routes, like a specific bus or train line.';

-- Table: stops
-- (Stores every single physical stop or station)
CREATE TABLE stops (
    stop_id TEXT PRIMARY KEY,
    stop_code TEXT,
    stop_name TEXT NOT NULL,
    stop_desc TEXT,
    stop_lat DOUBLE PRECISION NOT NULL,
    stop_lon DOUBLE PRECISION NOT NULL,
    zone_id TEXT,
    stop_url TEXT,
    location_type INTEGER,
    parent_station TEXT
);
COMMENT ON TABLE stops IS 'Individual locations (stops, stations) where vehicles service passengers.';

-- Add a PostGIS geometry column to the stops table for spatial queries
-- SRID 4326 is the standard for GPS (WGS 84)
SELECT AddGeometryColumn('stops', 'geom', 4326, 'POINT', 2);

-- Create a spatial index to make geographic queries (e.g., "find stops nearby") extremely fast
CREATE INDEX stops_geom_idx ON stops USING GIST (geom);


-- Table: trips
-- (A single journey on a route at a specific time)
CREATE TABLE trips (
    trip_id TEXT PRIMARY KEY,
    route_id TEXT NOT NULL REFERENCES routes(route_id),
    service_id TEXT NOT NULL,
    trip_headsign TEXT,
    direction_id INTEGER,
    block_id TEXT,
    shape_id TEXT
);
COMMENT ON TABLE trips IS 'A single journey along a route at a specific time.';

-- Table: stop_times
-- (The master schedule: what time each trip arrives at each stop)
CREATE TABLE stop_times (
    trip_id TEXT NOT NULL REFERENCES trips(trip_id),
    stop_id TEXT NOT NULL REFERENCES stops(stop_id),
    stop_sequence INTEGER NOT NULL,
    arrival_time TEXT, -- TEXT is used because times can be > 24:00:00
    departure_time TEXT, -- e.g., "25:10:00" for 1:10 AM
    stop_headsign TEXT,
    pickup_type INTEGER,
    drop_off_type INTEGER,
    CONSTRAINT stop_times_pkey PRIMARY KEY (trip_id, stop_sequence)
);
COMMENT ON TABLE stop_times IS 'The schedule of arrival/departure times for each stop on a trip.';


-- --------------------------------------------------
-- 3. GTFS REAL-TIME LOGGING TABLES
-- --------------------------------------------------
-- These tables are custom-built to log the live data we fetch.

DROP TABLE IF EXISTS trip_updates_log;
DROP TABLE IF EXISTS vehicle_positions_log;

-- Table: trip_updates_log
-- (Logs delays and schedule changes)
CREATE TABLE trip_updates_log (
    log_id SERIAL PRIMARY KEY,
    fetched_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    trip_id TEXT,
    route_id TEXT,
    stop_id TEXT,
    stop_sequence INTEGER,
    arrival_delay INTEGER,
    departure_delay INTEGER,
    vehicle_id TEXT,
    vehicle_label TEXT
);
COMMENT ON TABLE trip_updates_log IS 'Historical log of real-time trip updates (delays, cancellations).';

-- Table: vehicle_positions_log
-- (Logs the physical location of vehicles)
CREATE TABLE vehicle_positions_log (
    log_id SERIAL PRIMARY KEY,
    fetched_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    vehicle_id TEXT,
    trip_id TEXT,
    route_id TEXT,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    "timestamp" BIGINT -- The timestamp from the vehicle itself
);
COMMENT ON TABLE vehicle_positions_log IS 'Historical log of real-time vehicle geographic positions.';

-- Add a geometry column to the log for spatial analysis of vehicle positions
SELECT AddGeometryColumn('vehicle_positions_log', 'geom', 4326, 'POINT', 2);

-- Create a spatial index on the vehicle position log
CREATE INDEX vehicle_positions_log_geom_idx ON vehicle_positions_log USING GIST (geom);

-- Create an index on fetched_at for fast time-based queries
CREATE INDEX vehicle_positions_log_fetched_at_idx ON vehicle_positions_log (fetched_at);
CREATE INDEX trip_updates_log_fetched_at_idx ON trip_updates_log (fetched_at);