# BMW EV Predictive Maintenance Dashboard Wireframe

## Global Elements (Present on all pages)
* **Header:** BMW Logo, Dashboard Title ("EV Fleet Predictive Maintenance"), Last Refreshed Date.
* **Global Slicers (Left Panel or Top Bar):** 
    * Vehicle Model (Dropdown: i4, iX, i7, iX3)
    * Manufacturing Year (Slider)
    * Date Range (Date Picker based on Telematics Logs)

---

## Page 1: Fleet Overview & Health Summary
**Goal:** Provide high-level KPIs on fleet status, overall battery health, and identify macro trends.

* **Top Row (KPI Cards):**
    1. Total Vehicles in Fleet
    2. Fleet Risk Score (DAX Measure)
    3. Average Battery SOH (State of Health)
    4. Total Service Costs (YTD)

* **Middle Row (Charts):**
    1. **Avg SOH by Vehicle Model (Bar Chart):**
        * X-Axis: Vehicle Model
        * Y-Axis: Avg Battery SOH (%)
    2. **Charging Status Distribution (Donut Chart):**
        * Legend: Not Charging, AC Charging, DC Fast Charging
        * Values: Count of Logs

* **Bottom Row (Trends):**
    1. **MoM SOH Degradation (Line Chart):**
        * X-Axis: Month
        * Y-Axis: MoM SOH Degradation (DAX Measure)
        * Legend: Vehicle Model

---

## Page 2: Predictive Maintenance & Vehicle Deep Dive
**Goal:** Isolate at-risk vehicles, analyze temperature anomalies, and drill down into specific vehicle performance.

* **Top Row (KPI Cards & Filters):**
    * **Vehicle ID Search/Slicer:** Searchable dropdown to isolate a single VIN.
    * Critical Temp Alerts (DAX Measure)
    * DC Fast Charging Ratio (DAX Measure)

* **Middle Row (Analytical Visuals):**
    1. **Risk Scatter Plot (Scatter Chart):**
        * X-Axis: DC Fast Charging Ratio (%)
        * Y-Axis: Total SOH Degradation (%)
        * Detail: VIN / Vehicle ID
        * *Insight: Visualizes the correlation between fast charging and battery degradation.*
    2. **Temperature Anomaly Timeline (Area/Line Chart):**
        * X-Axis: Timestamp
        * Y-Axis: Battery Temperature (°C)
        * Conditional Formatting: Highlight areas > 45°C in Red.

* **Bottom Row (Actionable Lists):**
    1. **Vehicles Requiring Immediate Attention (Table Visual):**
        * Columns: VIN, Model, Avg SOH, Critical Temp Alerts, Fleet Risk Score.
        * Sorting: By Critical Temp Alerts (Descending).
    2. **Service History (Table Visual):**
        * Columns: Service Date, Service Type, Cost, Technician Notes.
        * *Context: Filters automatically when a specific vehicle is selected in the Scatter Plot or Table above.*