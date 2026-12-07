# MediLink – National Healthcare Management System

**Your Health, Our Priority**

MediLink is a mobile-based healthcare management application designed to connect patients, doctors, and hospitals through a centralized healthcare information system. It aims to improve access to medical information, simplify healthcare processes, and support better coordination between healthcare facilities across Pakistan.

## Project Overview

The system provides separate interfaces for patients and doctors. Patients can access their medical information and healthcare services, while doctors can manage appointments and access relevant patient information through an authorized system.

MediLink is developed as an academic project using Flutter, ASP.NET Core Web API, and Microsoft SQL Server.

## Key Features

### Patient Portal
- Patient login using OTP verification.
- Patient dashboard and profile management.
- View registered hospitals.
- Access medical records and encounter information.
- View diagnoses and prescriptions.
- Access laboratory test results.
- View and manage appointments.
- Access patient referral information.

### Doctor Portal
- Doctor login using staff identification and professional registration details.
- View appointments.
- Access relevant patient information.
- Support healthcare record management through the API.

### Healthcare Management
- Centralized healthcare database.
- Hospital and healthcare facility information.
- Patient and staff records.
- Appointment and encounter management.
- Prescription and medicine information.
- Laboratory orders and results.
- Patient referrals.
- Access authorization and record access logging.

## Technologies Used

| Component | Technology |
|---|---|
| Mobile Application | Flutter |
| Programming Language | Dart |
| Backend | ASP.NET Core Web API |
| Backend Language | C# |
| Database | Microsoft SQL Server |
| Database Management | SQL Server Management Studio (SSMS) |
| API Communication | REST API |
| Authentication | OTP Verification and JWT |

## Database Information

The project uses a SQL Server database named `NHCPK`.

The database contains 27 tables covering major healthcare operations, including:

- Regulatory authorities
- Hospitals and healthcare facilities
- Hospital credentials and accreditation
- Patients and patient identifiers
- Staff and hospital assignments
- Appointments and encounters
- Diagnoses and ICD-11 catalog
- Allergies
- Prescriptions and medicine catalog
- Laboratory tests, orders, and results
- Referrals
- Wards, beds, and admissions
- Access authorization and record access logs

The database is designed to organize healthcare information and support relationships between patients, doctors, and healthcare facilities.

## Project Structure

```text
MediLink/
│
├── healthcare_app/
│   ├── lib/
│   ├── assets/
│   ├── android/
│   ├── ios/
│   └── pubspec.yaml
│
├── NationalHealthcareAPI/
│   ├── Controllers/
│   ├── Models/
│   ├── Data/
│   ├── Properties/
│   └── Program.cs
│
├── NuGet.Config
├── .gitignore
└── README.md
```

## Setup Instructions

### 1. Requirements

Install the following software:

- Flutter SDK
- Dart SDK
- Visual Studio Code
- Android Studio and Android SDK
- .NET SDK 10.0
- Microsoft SQL Server
- SQL Server Management Studio (SSMS)

### 2. Clone the Repository

```bash
git clone https://github.com/Sarib14/MediLink.git
cd MediLink
```

### 3. Configure the Database

1. Open SQL Server Management Studio.
2. Create or restore the `NHCPK` database.
3. Execute the provided SQL table creation and data insertion scripts.
4. Configure the SQL Server connection string in the API's `appsettings.json` according to your local SQL Server instance.

### 4. Run the Backend API

Open a terminal:

```bash
cd NationalHealthcareAPI
dotnet restore
dotnet run
```

Make sure the API is connected to your SQL Server database.

### 5. Run the Flutter Application

Open another terminal:

```bash
cd healthcare_app
flutter pub get
flutter run
```

Make sure an Android emulator or physical Android device is connected.

**Note:** Configure the API base URL in the Flutter application to match the address accessible from your device. Do not use `localhost` as the API host when testing from a physical Android phone.

## Security and Privacy

- Authentication is implemented for application access.
- JWT is used for API authorization.
- Patient information should only be accessed by authorized users.
- Database credentials, signing keys, private configuration files, and real patient records must not be committed to the public repository.

## Project Team

| Member | Responsibility |
|---|---|
| Sarib Saad | Project development, mobile application, backend integration, and database implementation |
| Nalain Abbas | Database design, healthcare system analysis, documentation, and project development |

## Project Information

- **Project Name:** MediLink
- **Project Type:** Mobile Healthcare Management System
- **Database Name:** NHCPK
- **Platform:** Android
- **Development Approach:** Flutter + ASP.NET Core Web API + SQL Server

## Future Enhancements

- Online appointment booking improvements.
- Expanded doctor and hospital management.
- Additional healthcare reporting features.
- Improved notifications and patient communication.
- Further enhancements to healthcare data interoperability.

---

**MediLink – Your Health, Our Priority.**
