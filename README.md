<p align="center">
  <img src="mobile/assets/logos/logo_primary.png" alt="MotoTrack Logo" width="120"/>
</p>

<h1 align="center">MotoTrack</h1>

<p align="center">
  <strong>Motorcycle Service Management</strong>
  <br/>
  Your ride, our priority.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart"/>
  <img src="https://img.shields.io/badge/Node.js-339933?style=flat-square&logo=node.js&logoColor=white" alt="Node.js"/>
  <img src="https://img.shields.io/badge/TypeScript-3178C6?style=flat-square&logo=typescript&logoColor=white" alt="TypeScript"/>
  <img src="https://img.shields.io/badge/PostgreSQL-4169E1?style=flat-square&logo=postgresql&logoColor=white" alt="PostgreSQL"/>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Black_Box_Testing-148%2F148_Passed-2EA44F?style=flat-square" alt="Testing"/>
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?style=flat-square&logo=android&logoColor=white" alt="Android"/>
  <img src="https://img.shields.io/badge/Academic_Project-2026%2F2027-F56413?style=flat-square" alt="Academic Project"/>
</p>

<p align="center">
  <a href="https://mototrack-api.vercel.app">Backend API</a>
  ·
  <a href="https://mototrack-api.vercel.app/api-docs">API Documentation</a>
</p>

---

## Overview

MotoTrack is a mobile application designed to help motorcycle repair shops manage service requests and track vehicle maintenance progress.

The application connects customers and workshop administrators through a centralized system, providing a more organized and transparent motorcycle servicing experience.

Customers can register their motorcycles, request services, review repair estimates, monitor service progress, complete payments, and access maintenance history and digital invoices.

Workshop administrators can manage service catalogs, record vehicle inspections, prepare repair estimates, update service progress, process payments, issue invoices, and record vehicle handovers.

## Features

### Customer

- User registration and authentication
- Motorcycle management
- Service requests
- Vehicle inspection information
- Service estimate approval and rejection
- Service progress tracking
- Maintenance history
- Cash and online payments
- Digital invoice preview and download
- Maintenance reminders
- Profile and password management

### Administrator

- Administrator dashboard
- Service catalog management
- Service request management
- Vehicle reception and inspection
- Service estimate management
- Service progress updates
- Service documentation photo uploads
- Final inspection and service completion
- Payment management
- Digital invoice issuance
- Vehicle handover and service cancellation
- Profile and password management

## Service Workflow

```mermaid
flowchart TD
    A[Service Request] --> B[Vehicle Reception]
    B --> C[Vehicle Inspection]
    C --> D[Service Estimate]
    D --> E{Customer Approval}
    E -->|Approved| F[Service in Progress]
    E -->|Rejected| G[Vehicle Return]
    G --> H[Service Cancelled]
    F --> I[Final Inspection]
    I --> J[Service Completed]
    J --> K[Payment]
    K --> L[Invoice Issuance]
    L --> M[Vehicle Handover]
    M --> N[Maintenance History]
```

## Tech Stack

| Category          | Technologies                    |
| ----------------- | ------------------------------- |
| Mobile            | Flutter, Dart                   |
| Backend           | Node.js, Express.js, TypeScript |
| Database          | PostgreSQL, Aiven               |
| ORM               | Drizzle ORM                     |
| Authentication    | JWT, bcrypt                     |
| Validation        | Zod                             |
| Image Storage     | Cloudinary                      |
| Payment Gateway   | Xendit Test Mode                |
| API Documentation | Swagger (OpenAPI)               |
| Deployment        | Vercel                          |
| Version Control   | Git, GitHub                     |

## Project Structure

```text
MotoTrack/
├── server/          # Backend REST API
├── mobile/          # Flutter mobile application
├── .gitignore
└── README.md
```

### Backend

The backend provides REST API endpoints for authentication, motorcycle management, service transactions, payments, invoices, and maintenance reminders.

### Mobile

The Flutter application provides separate interfaces for customers and workshop administrators based on their assigned roles.

## Getting Started

### Prerequisites

- Node.js and npm
- Flutter SDK
- Android SDK
- PostgreSQL database
- Required external service configurations

### Backend Setup

```bash
cd server
npm ci
```

Configure the required environment variables in a `.env` file before starting the backend.

```bash
npm run dev
```

A valid database connection and external service configurations are required to run the backend.

### Mobile Setup

```bash
cd mobile
flutter pub get
flutter run
```

The mobile application is configured to communicate with the deployed MotoTrack REST API.

## Deployment

| Service             | Platform         |
| ------------------- | ---------------- |
| Backend REST API    | Vercel           |
| PostgreSQL Database | Aiven            |
| Image Storage       | Cloudinary       |
| Online Payment      | Xendit Test Mode |

**Backend API:**  
https://mototrack-api.vercel.app

**API Documentation:**  
https://mototrack-api.vercel.app/api-docs

## Testing

MotoTrack has undergone functional testing using the Black Box Testing method.

| Testing Result   | Total |
| ---------------- | ----: |
| Total Test Cases |   148 |
| Passed           |   148 |
| Failed           |     0 |
| Blocked          |     0 |
| Success Rate     |  100% |

The testing process covers authentication, data management, service workflows, payment integration, invoice generation, access control, input validation, and Android compatibility.

The mobile application has also been verified using:

```bash
flutter analyze
flutter test
```

Both Flutter checks passed during the integration process.

The reported Black Box Testing results reflect the tested scenarios and do not guarantee the absence of all software defects.

## System Limitations

- Designed for a single motorcycle repair shop.
- Primarily developed for Android devices.
- Requires an internet connection to access application services.
- Online payments use Xendit Test Mode.
- Online payment checkout opens through an external browser.
- Maintenance reminders are displayed within the application without push notifications.

## Development Status

The main backend and mobile application features have been implemented, integrated, and functionally tested.

The project is currently in its finalization stage, including documentation and Android APK preparation.

## Developer

**Audrey Callysta Nevaely**

Software Engineering — SMK Taruna Bhakti

Academic Project — 2026/2027

---

<p align="center">
  <strong>MotoTrack</strong>
  <br/>
  Your ride, our priority.
</p>
