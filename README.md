# Delivery Management & Driver Assignment System

A Salesforce DX project built on the Transportation / Logistics domain.

## Overview
This application manages delivery requests, automatically assigns drivers,
tracks delivery status, and handles delivery issues — all within Salesforce.

## Screenshots

### Logistics Performance Dashboard
![Dashboard](screenshots/dash1.png)

### Delivery Requests
![Delivery Requests](screenshots/delv1.png)

### Drivers
![Drivers](screenshots/driv1.png)

## Data Model

| Object | Description |
|---|---|
| `Delivery_Request__c` | Tracks customer delivery requests |
| `Driver__c` | Manages driver profiles and availability |
| `Delivery_Issue__c` | Logs and tracks delivery issues |

## Features

- Auto driver assignment via Apex (`DriverAssignmentService`)
- Driver release automation when delivery is complete (`DriverReleaseService`)
- Record-triggered Flows for end-to-end automation
- Approval Process for High priority delivery requests
- Email notifications via Flow `emailSimple` action
- Lightning App with custom tabs, reports, and dashboard
- 100% Apex test coverage

## Tech Stack

- Salesforce DX (SFDX)
- Apex Classes & Test Classes
- Record-Triggered Flows
- Approval Process
- Lightning App Builder
- Custom Objects & Fields
- Reports & Dashboards

## Project Structure
```
force-app/main/default/
├── objects/
│   ├── Delivery_Request__c/
│   ├── Driver__c/
│   └── Delivery_Issue__c/
├── classes/
│   ├── DriverAssignmentService.cls
│   ├── DriverReleaseService.cls
│   └── DriverAssignmentServiceTest.cls
├── flows/
│   ├── Assign_Driver_On_Request_Created.flow-meta.xml
│   └── Release_Driver_On_Delivery.flow-meta.xml
├── applications/
│   └── Logistics_Management.app-meta.xml
└── tabs/
```

## Deployment
```bash
# Authenticate org
sf org login web --set-default-dev-hub --alias MyDevHub

# Deploy all metadata
sf project deploy start --source-dir force-app

# Run tests
sf apex run test --class-names DriverAssignmentServiceTest --result-format human --synchronous
```

## Author
Built with Salesforce DX — Logistics Domain Portfolio Project