-- Vehicle Dimension Table
CREATE TABLE Vehicles (
    vehicle_id VARCHAR(50) PRIMARY KEY,
    vin VARCHAR(17) UNIQUE NOT NULL,
    model_name VARCHAR(50) NOT NULL,
    model_year INT NOT NULL,
    manufacturing_date DATE NOT NULL,
    battery_capacity_kwh DECIMAL(5,2) NOT NULL,
    software_version VARCHAR(20)
);

-- Service Records Fact Table
CREATE TABLE Service_Records (
    service_id SERIAL PRIMARY KEY,
    vehicle_id VARCHAR(50) REFERENCES Vehicles(vehicle_id),
    service_date DATE NOT NULL,
    service_type VARCHAR(50) NOT NULL, -- e.g., 'Routine Maintenance', 'Battery Replacement', 'Cooling System Repair'
    description TEXT,
    cost DECIMAL(10,2),
    technician_notes TEXT
);

-- Telematics Logs Fact Table (Time-Series)
CREATE TABLE Telematics_Logs (
    log_id SERIAL PRIMARY KEY,
    vehicle_id VARCHAR(50) REFERENCES Vehicles(vehicle_id),
    timestamp TIMESTAMP NOT NULL,
    battery_soc_percent DECIMAL(5,2) NOT NULL, -- State of Charge
    battery_health_soh_percent DECIMAL(5,2) NOT NULL, -- State of Health
    battery_temperature_c DECIMAL(5,2) NOT NULL,
    ambient_temperature_c DECIMAL(5,2),
    charging_status VARCHAR(20), -- e.g., 'Not Charging', 'AC Charging', 'DC Fast Charging'
    mileage_km INT NOT NULL,
    energy_consumption_kwh_per_100km DECIMAL(5,2)
);

-- Indexes for performance
CREATE INDEX idx_telematics_vehicle_time ON Telematics_Logs(vehicle_id, timestamp);
CREATE INDEX idx_telematics_charging ON Telematics_Logs(charging_status);
CREATE INDEX idx_service_vehicle ON Service_Records(vehicle_id);
