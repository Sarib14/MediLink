# National Healthcare System (NHCPK)

A mobile-based National Healthcare and Hospital Management System designed to connect patients, doctors, and registered healthcare facilities across Pakistan.

The project uses a Flutter mobile application, an ASP.NET Core Web API, and Microsoft SQL Server to manage healthcare information and provide access to patient-related services.

## Project Overview

The National Healthcare System aims to provide a centralized digital platform where patients can access their medical information and doctors can manage relevant healthcare activities.

The system is designed around registered hospitals, clinics, and healthcare facilities across Pakistan, supporting the concept of authorized access to patient records across different locations.

## Technologies Used

| Component | Technology |
|---|---|
| Mobile Application | Flutter |
| Programming Language | Dart |
| Backend | ASP.NET Core Web API |
| Backend Language | C# |
| Database | Microsoft SQL Server |
| ORM | Entity Framework Core |
| Authentication | JWT (JSON Web Tokens) |
| Secure Token Storage | Flutter Secure Storage |
| API Communication | HTTP / REST API |
| Development Environment | Visual Studio Code, Android Studio, SSMS |

## Project Structure

```text
NHCPK/
│
├── NationalHealthcareAPI/
│   ├── Controllers/
│   ├── Models/
│   ├── Data/
│   ├── Program.cs
│   └── appsettings.json
│
├── healthcare_app/
│   ├── lib/
│   │   ├── models/
│   │   ├── screens/
│   │   ├── services/
│   │   └── main.dart
│   ├── android/
│   ├── assets/
│   └── pubspec.yaml
│
└── .gitignore
```

## Main Modules

### 1. Patient Module

- Patient login using Medical Record Number (MRN) and registered contact number.
- OTP-based verification.
- Patient dashboard.
- View patient profile.
- View available hospitals.
- Access medical records.
- View prescriptions.
- View laboratory results.
- View appointments.

### 2. Doctor Module

- Doctor login using Staff ID and professional registration number.
- JWT-based authentication.
- Doctor dashboard.
- View assigned appointments.
- View appointment details, patient information, and hospital information.

### 3. Hospital Management

- Retrieve registered hospitals through the Web API.
- Display hospital information in the Flutter application.
- Support healthcare facility information across different regions.

### 4. Database Management

The project uses an existing SQL Server database named `NHCPK`.

The database includes tables for:

- Hospitals and regulatory authorities.
- Hospital credentials and accreditation records.
- Patients and patient identifiers.
- Staff and hospital assignments.
- Appointments and encounters.
- Diagnoses and ICD-11 catalog.
- Allergies.
- Prescriptions and prescription items.
- Laboratory tests, orders, and results.
- Referrals.
- Wards, beds, admissions, and bed assignments.
- Access authorizations and record access logs.
- Medicine catalog.

## Authentication

The system uses JWT authentication to protect authorized API endpoints.

**Patient authentication**
- Patient provides MRN and registered contact number.
- Backend verifies the patient's information.
- An OTP is generated for verification.
- A JWT access token is issued after successful verification.

**Doctor authentication**
- Doctor provides Staff ID and professional registration number.
- Backend verifies the doctor's staff record and hospital assignment.
- A JWT access token is issued after successful verification.

**Development note:** OTP is currently returned by the backend in Development mode for testing. SMS gateway integration is not yet implemented.

## Installation and Setup

### Prerequisites

Install the following tools:

- Flutter SDK
- Dart SDK
- .NET SDK 10
- Visual Studio Code
- Android Studio and Android SDK
- Microsoft SQL Server
- SQL Server Management Studio (SSMS)

### 1. Clone the Repository

```bash
git clone https://github.com/Sarib14/NationalHealthcareSystem.git
```

```bash
cd NationalHealthcareSystem
```

### 2. Configure the Database

1. Open SQL Server Management Studio.
2. Connect to your SQL Server instance.
3. Make sure the `NHCPK` database exists.
4. Configure the backend connection string in `appsettings.json`.

Example:

```json
{
  "ConnectionStrings": {
    "NHCPKConnection": "Server=YOUR-SERVER;Database=NHCPK;Trusted_Connection=True;Encrypt=True;TrustServerCertificate=True;"
  }
}
```

Replace `YOUR-SERVER` with your own SQL Server instance name.

### 3. Run the Backend API

Open a terminal inside the backend folder:

```bash
cd NationalHealthcareAPI
```

Set the development environment:

```powershell
$env:ASPNETCORE_ENVIRONMENT = "Development"
```

Run the API:

```bash
dotnet run --no-launch-profile --urls "http://0.0.0.0:5048"
```

The API will be available at:

```text
http://localhost:5048
```

### 4. Configure the Flutter Application

Open another terminal:

```bash
cd healthcare_app
```

Install dependencies:

```bash
flutter pub get
```

Update the API base URL in the Flutter service files to match your backend's accessible IP address and port.

Example:

```dart
static const String baseUrl = 'http://YOUR-IP-ADDRESS:5048';
```

For physical Android devices, the phone and computer must be connected to the same network.

### 5. Run the Mobile Application

Check connected devices:

```bash
flutter devices
```

Run the application:

```bash
flutter run
```

## API Endpoints

The following endpoints are implemented in the current development version.

| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/Hospitals` | Retrieve hospitals |
| POST | `/api/PatientAuth/request-otp` | Request patient OTP |
| POST | `/api/PatientAuth/verify-otp` | Verify patient OTP |
| GET | `/api/PatientProfile/me` | Retrieve patient profile |
| GET | `/api/PatientMedicalRecords/me` | Retrieve patient medical records |
| GET | `/api/PatientPrescriptions/me` | Retrieve patient prescriptions |
| GET | `/api/PatientLabResults/me` | Retrieve patient laboratory results |
| GET | `/api/PatientAppointments/me` | Retrieve patient appointments |
| POST | `/api/DoctorAuth/login` | Doctor login |
| GET | `/api/DoctorAppointments/my-appointments` | Retrieve doctor appointments |

Authenticated endpoints require a valid JWT access token.

## Current Development Status

**Implemented**
- SQL Server database and existing database schema.
- ASP.NET Core Web API configuration.
- Database connectivity.
- Patient OTP authentication.
- Doctor authentication.
- JWT token generation and secure Flutter token storage.
- Patient dashboard and related viewing screens.
- Hospital listing.
- Doctor dashboard.
- Doctor appointment viewing.

**Planned / In Progress**
- Doctor patient record management.
- Doctor appointment management.
- Prescription creation and management.
- Laboratory order management.
- Referral management.
- Patient appointment booking and cancellation.
- Administrative management features.
- Additional integration and testing.

## Security Notes

- JWT signing keys and other credentials must not be committed to GitHub.
- Development OTP responses are intended for testing only.
- Production authentication requires stronger verification and appropriate security controls.
- HTTPS and a secure SMS gateway should be configured before handling real patient information.
- Access to patient records must be restricted to authorized users.

## Project Purpose

This project is developed as an academic software development project to demonstrate the integration of database management, backend API development, authentication, and mobile application development in a healthcare management system.


This project is currently developed for educational purposes. 
