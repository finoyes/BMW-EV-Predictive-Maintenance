import pandas as pd
import numpy as np
from faker import Faker
import datetime
import random

fake = Faker()
Faker.seed(42)
np.random.seed(42)
random.seed(42)

NUM_VEHICLES = 100
NUM_TELEMATICS = 5000
MODELS = ['BMW i4', 'BMW iX', 'BMW i7', 'BMW iX3']

def generate_vehicles(n):
    vehicles = []
    for _ in range(n):
        model = random.choice(MODELS)
        capacity = 80.0 if model in ['BMW i4', 'BMW iX3'] else 105.0
        vehicles.append({
            'vehicle_id': fake.uuid4(),
            'vin': fake.vin(),
            'model_name': model,
            'model_year': random.choice([2022, 2023, 2024]),
            'manufacturing_date': fake.date_between(start_date='-3y', end_date='-1y'),
            'battery_capacity_kwh': capacity,
            'software_version': f"v{random.randint(1,4)}.{random.randint(0,9)}"
        })
    return pd.DataFrame(vehicles)

def generate_telematics(vehicles_df, n):
    logs = []
    vehicle_ids = vehicles_df['vehicle_id'].tolist()
    
    # Select 10% of vehicles to be "anomalous" (frequent DC charging + temp spikes)
    anomalous_vehicles = set(random.sample(vehicle_ids, int(NUM_VEHICLES * 0.1)))
    
    start_time = datetime.datetime.now() - datetime.timedelta(days=180)
    
    for _ in range(n):
        vid = random.choice(vehicle_ids)
        is_anomalous = vid in anomalous_vehicles
        
        timestamp = start_time + datetime.timedelta(minutes=random.randint(1, 180 * 24 * 60))
        
        # Charging status logic
        if is_anomalous:
            charging_status = random.choices(['Not Charging', 'AC Charging', 'DC Fast Charging'], weights=[40, 10, 50])[0]
        else:
            charging_status = random.choices(['Not Charging', 'AC Charging', 'DC Fast Charging'], weights=[70, 25, 5])[0]
            
        # Temperature logic
        base_temp = random.uniform(20.0, 30.0)
        if charging_status == 'DC Fast Charging':
            if is_anomalous:
                temp = base_temp + random.uniform(15.0, 30.0) # Spike!
            else:
                temp = base_temp + random.uniform(5.0, 15.0)
        else:
            temp = base_temp + random.uniform(-2.0, 5.0)
            
        # Degradation logic (SOH)
        base_soh = random.uniform(90.0, 100.0)
        if is_anomalous:
            base_soh -= random.uniform(5.0, 12.0) # More degraded
            
        logs.append({
            'log_id': fake.uuid4(),
            'vehicle_id': vid,
            'timestamp': timestamp,
            'battery_soc_percent': random.uniform(10.0, 100.0),
            'battery_health_soh_percent': round(base_soh, 2),
            'battery_temperature_c': round(temp, 2),
            'ambient_temperature_c': round(random.uniform(10.0, 35.0), 2),
            'charging_status': charging_status,
            'mileage_km': random.randint(1000, 50000),
            'energy_consumption_kwh_per_100km': round(random.uniform(15.0, 25.0), 2)
        })
        
    df = pd.DataFrame(logs).sort_values(by=['vehicle_id', 'timestamp'])
    return df

def generate_service_records(vehicles_df):
    records = []
    for _, row in vehicles_df.iterrows():
        if random.random() > 0.5: # 50% chance of having a service record
            records.append({
                'service_id': fake.uuid4(),
                'vehicle_id': row['vehicle_id'],
                'service_date': fake.date_between(start_date=row['manufacturing_date'], end_date='today'),
                'service_type': random.choice(['Routine Maintenance', 'Cooling System Repair', 'Software Update']),
                'description': fake.sentence(),
                'cost': round(random.uniform(100.0, 1500.0), 2),
                'technician_notes': fake.sentence()
            })
    return pd.DataFrame(records)

if __name__ == "__main__":
    print("Generating Vehicles...")
    df_vehicles = generate_vehicles(NUM_VEHICLES)
    
    print("Generating Telematics Logs...")
    df_telematics = generate_telematics(df_vehicles, NUM_TELEMATICS)
    
    print("Generating Service Records...")
    df_service = generate_service_records(df_vehicles)
    
    # Save to CSV
    df_vehicles.to_csv('vehicles.csv', index=False)
    df_telematics.to_csv('telematics_logs.csv', index=False)
    df_service.to_csv('service_records.csv', index=False)
    
    print("Data generation complete. Saved to CSV files.")