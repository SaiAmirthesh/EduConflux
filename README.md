<div align="center">

# EduConflux

### *Unify. Educate. Elevate.*

A next-generation, cloud-native educational management ecosystem that consolidates academic administration, virtual classrooms, real-time WebRTC video meetings, attendance tracking, and parent communication into a unified digital workspace.

[![Java 21](https://img.shields.io/badge/Java-21-orange.svg?style=flat-square&logo=openjdk)](https://openjdk.org/)
[![Spring Boot](https://img.shields.io/badge/Spring%20Boot-4.1-brightgreen.svg?style=flat-square&logo=springboot)](https://spring.io/projects/spring-boot)
[![React 19](https://img.shields.io/badge/React-19-blue.svg?style=flat-square&logo=react)](https://react.dev/)
[![TypeScript](https://img.shields.io/badge/TypeScript-6.0-blue.svg?style=flat-square&logo=typescript)](https://www.typescriptlang.org/)
[![Vite 8](https://img.shields.io/badge/Vite-8-purple.svg?style=flat-square&logo=vite)](https://vitejs.dev/)
[![Tailwind CSS v4](https://img.shields.io/badge/Tailwind%20CSS-v4-38B2AC.svg?style=flat-square&logo=tailwind-css)](https://tailwindcss.com/)
[![PostgreSQL Neon](https://img.shields.io/badge/PostgreSQL-Neon%20Serverless-4169E1.svg?style=flat-square&logo=postgresql)](https://neon.tech/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=flat-square)](LICENSE)

[**Frontend Live App**](https://edu-conflux.vercel.app/) | [**Backend Directory**](educonflux-backend) | [**Frontend Directory**](educonflux-client)

</div>

---

## Table of Contents

- [Overview & Vision](#overview--vision)
- [System Architecture](#system-architecture)
- [Platform Capabilities & Modules](#platform-capabilities--modules)
- [Role-Based Workflows](#role-based-workflows)
- [Monorepo Structure](#monorepo-structure)
- [Technology Stack](#technology-stack)
- [Local Development Setup](#local-development-setup)
  - [Prerequisites](#prerequisites)
  - [1. Clone the Monorepo](#1-clone-the-monorepo)
  - [2. Backend Setup (educonflux-backend)](#2-backend-setup-educonflux-backend)
  - [3. Frontend Setup (educonflux-client)](#3-frontend-setup-educonflux-client)
  - [4. Docker Setup (Optional)](#4-docker-setup-optional)
- [Production Cloud Deployment](#production-cloud-deployment)
  - [Backend Deployment (Render Docker)](#backend-deployment-render-docker)
  - [Frontend Deployment (Vercel)](#frontend-deployment-vercel)
- [Automated Testing & CI/CD](#automated-testing--cicd)
- [License](#license)

---

## Overview & Vision

Educational institutions routinely suffer from operational fragmentation — running disconnected software for student records, timetables, video conferences, assignments, daily attendance, and parent communication.

**EduConflux** resolves this friction by providing a cohesive, multi-tenant digital backbone for modern institutions:

- **Unified Operations**: Administrators configure institutional structure, academic programs, semester calendars, and course allocations from one console.
- **Interactive Learning**: Instructors host interactive classrooms with announcements, rich discussions, resource distribution, and real-time WebRTC video lectures with screen sharing.
- **Transparent Progress**: Students monitor academic timetables, course attendance percentages, and assignment deliverables.
- **Parent Engagement**: Dedicated parent portal empowering guardians to monitor linked wards, review attendance patterns, and access daily schedules.

---

## System Architecture

```text
                                  +---------------------------------------+
                                  |         CLIENTS & BROWSERS            |
                                  |    (Desktop, Tablet, Mobile Web)      |
                                  +---------------------------------------+
                                                      |
                                                      v
                                  +---------------------------------------+
                                  |     Vercel Edge CDN (Frontend)        |
                                  |       https://edu-conflux.vercel.app  |
                                  |    React 19 + Vite 8 + Tailwind v4    |
                                  +---------------------------------------+
                                          |                       |
                            HTTPS REST    |                       |  WSS STOMP
                            API Calls     |                       |  Signaling
                                          v                       v
                      +---------------------------------------------------------------+
                      |                    Render Web Service                         |
                      |              https://your-backend.onrender.com                |
                      |         Dockerized Eclipse Temurin JRE 21 Container           |
                      |---------------------------------------------------------------|
                      |       Spring Boot REST APIs & Security Gateway (JWT)          |
                      |       WebSocket STOMP Broker (/topic, /queue, /app)           |
                      |       WebRTC Peer Signaling Relay (/ws)                       |
                      +---------------------------------------------------------------+
                                      |                               |
                                      v                               v
                     +----------------------------------+   +--------------------+
                     |    Neon PostgreSQL (Database)    |   |    Supabase S3     |
                     |   Serverless Relational Engine   |   |   Object Storage   |
                     +----------------------------------+   +--------------------+
                                                                      |
                                                                      v
                                                            +--------------------+
                                                            |  Email Service     |
                                                            |  SMTP / Brevo API  |
                                                            +--------------------+
```

---

## Platform Capabilities & Modules

### 1. Identity & Access Management (RBAC)
- Multi-tenant data segregation by institution identifier.
- JWT-based authentication with expiration handling and automatic token renewal.
- Role-Based Access Control (`PLATFORM_ADMIN`, `INSTITUTION_ADMIN`, `TEACHER`, `STUDENT`, `PARENT`).
- Secure self-activation workflows with email invitation verification.

### 2. Academic Operations
- Multi-tier structure: Departments, Degree Programs, Academic Years, and Semesters.
- Course catalog management with credit weights and code identifiers.
- Class Section creation and student roster allocations.
- Course offerings and faculty-to-course scheduling assignments.

### 3. Real-Time WebRTC Classroom Video Meetings
- **One-Click Live Lectures**: Faculty can launch real-time video lectures directly inside any classroom.
- **WebRTC Mesh Architecture**: Peer-to-peer audio and video transmission with STOMP signaling broker.
- **In-Call Tools**: Screen sharing, microphone toggle, camera toggle, hand-raising indicator, and active speaker border highlights.
- **Classroom Chat & Roster**: Live in-call messaging drawer and participant list with Host controls (*End Meeting For All*).

### 4. Timetable & Scheduling
- Comprehensive weekly academic timetable generator.
- Collision avoidance for classrooms, faculty schedules, and student batches.
- Daily "Today's Schedule" quick glance for students and parents.

### 5. Attendance Management & Analytics
- Quick roster-based attendance register for faculty (`PRESENT`, `LATE`, `ABSENT`, `EXCUSED`).
- Automatic course-wise attendance percentage computations.
- Threshold alerts for low student attendance records.

### 6. Parent Portal & Ward Monitoring
- Multi-child switcher for parents with multiple enrolled siblings.
- Real-time access to child attendance summaries and percentage calculations.
- Live view of daily lecture timetables and assignment deadlines.

### 7. Cloud Storage & Notifications
- Supabase S3-compatible cloud bucket integration for course files, assignments, and submissions.
- Asynchronous email integration via SMTP (Gmail) and Brevo HTTP REST API for transactional notifications and account invitations.

---

## Role-Based Workflows

| Role | Key Capabilities |
| :--- | :--- |
| **Institution Admin** | Configure departments, academic years, semesters, courses, manage faculty/student directories, link parents to wards, assign roles. |
| **Faculty (Teacher)** | Manage virtual classrooms, launch live video lectures, take student attendance, post announcements, create assignments, grade submissions. |
| **Student** | Access enrolled classrooms, join live video lectures, view timetables, submit coursework, participate in class chats, monitor personal attendance. |
| **Parent (Guardian)** | Dedicated guardian portal to monitor linked children, view attendance analytics, access weekly schedules, track academic deliverables. |

---

## Monorepo Structure

```text
EduConflux/
├── educonflux-backend/       # Java 21 + Spring Boot REST API, WebSocket STOMP, WebRTC signaling
├── educonflux-client/        # React 19 + TypeScript + Vite 8 + Tailwind CSS v4 SPA
├── documentation/            # Project documentation assets
├── report_assets/            # Report diagrams and assets
├── scripts/                  # Utility scripts (e.g., keep-alive.js)
└── README.md
```

| Directory | Tech Stack | Description | Deployment Target |
| :--- | :--- | :--- | :--- |
| [educonflux-backend](educonflux-backend) | Java 21, Spring Boot, Hibernate, PostgreSQL, Docker | Central REST API service, WebSocket STOMP broker, and WebRTC signaling engine | [Render](https://render.com/) (Docker Web Service) |
| [educonflux-client](educonflux-client) | React 19, TypeScript, Vite 8, Tailwind v4, TanStack Query | Single-page web frontend with responsive dashboard and video lecture room | [Vercel](https://vercel.com/) (Edge CDN SPA) |

---

## Technology Stack

### Backend Architecture
- **Language**: Java 21 (LTS)
- **Framework**: Spring Boot 4.1, Spring Data JPA, Spring Security, Spring WebSocket
- **Build Tool**: Apache Maven 3.9+ (Maven Wrapper included)
- **Database**: PostgreSQL (Neon Serverless or local PostgreSQL)
- **Object Storage**: Supabase Storage (AWS S3 SDK)
- **Email**: Spring Mail (SMTP) and Brevo HTTP REST API
- **Realtime Protocols**: WebSocket + STOMP + WebRTC Peer-to-Peer
- **Containerization**: Docker (Eclipse Temurin JRE 21 Alpine)

### Frontend Architecture
- **Framework**: React 19 + TypeScript
- **Bundler & Tooling**: Vite 8
- **Styling**: Tailwind CSS v4, Lucide Icons, GSAP, Lenis
- **State & Server Cache**: TanStack React Query v5
- **Realtime Client**: `@stomp/stompjs`, `sockjs-client`
- **Testing**: Vitest, React Testing Library, jsdom

---

## Local Development Setup

### Prerequisites
- **Git**
- **JDK 21+** (`java -version`)
- **Maven 3.9+** (`mvn -version`) or use the included `./mvnw` / `mvnw.cmd` wrapper
- **PostgreSQL** (local instance or Neon Serverless PostgreSQL)
- **Node.js 20+** (`node -v`) and **npm 10+** (`npm -v`)

---

### 1. Clone the Monorepo

```bash
git clone https://github.com/SaiAmirthesh/EduConflux.git
cd EduConflux
```

---

### 2. Backend Setup (`educonflux-backend`)

#### Step 1: Create the PostgreSQL Database
Create a PostgreSQL database named `educonflux` (or use your Neon PostgreSQL connection string). Hibernate (`spring.jpa.hibernate.ddl-auto=update`) will automatically create and update the schema on startup.

#### Step 2: Configure Environment Variables
Navigate to the backend directory:
```bash
cd educonflux-backend
```

You can configure the backend either by creating `src/main/resources/application-local.properties` (gitignored) or by exporting environment variables:

```bash
# Required: Database
export DATABASE_URL="jdbc:postgresql://localhost:5432/educonflux"
export DATABASE_USERNAME="postgres"
export DATABASE_PASSWORD="your_password"

# Required in production (has a dev fallback in application.properties)
export JWT_SECRET="your_secure_random_base64_secret_key"

# Optional: Frontend CORS origin (defaults to http://localhost:5173)
export FRONTEND_URL="http://localhost:5173"

# Optional: Email (SMTP or Brevo HTTP API)
export MAIL_USERNAME="your_email@gmail.com"
export MAIL_PASSWORD="your_app_password"
export BREVO_API_KEY="your_brevo_api_key"
export BREVO_SENDER_EMAIL="your_verified_sender@example.com"
export BREVO_SENDER_NAME="EduConflux"

# Optional: Supabase S3 Object Storage (for file uploads)
export SUPABASE_URL="https://your-project.supabase.co"
export SUPABASE_ANON_KEY="your_anon_key"
export SUPABASE_S3_ENDPOINT="https://your-project.supabase.co/storage/v1/s3"
export SUPABASE_S3_ACCESS_KEY="your_s3_access_key"
export SUPABASE_S3_SECRET_KEY="your_s3_secret_key"
export SUPABASE_S3_REGION="ap-south-1"
export SUPABASE_S3_BUCKET_NAME="educonflux-bucket"
```

On Windows PowerShell, set environment variables with `$env:DATABASE_URL="..."` or place them in `educonflux-backend/src/main/resources/application-local.properties`:
```properties
spring.datasource.url=jdbc:postgresql://localhost:5432/educonflux
spring.datasource.username=postgres
spring.datasource.password=your_password
jwt.secret=your_secure_random_base64_secret_key
```

#### Step 3: Run Tests & Start the Server
On macOS/Linux:
```bash
./mvnw test
./mvnw spring-boot:run
```

On Windows (PowerShell/CMD):
```powershell
.\mvnw.cmd test
.\mvnw.cmd spring-boot:run
```

The backend server runs on `http://localhost:8080`.

---

### 3. Frontend Setup (`educonflux-client`)

Open a new terminal from the repository root:
```bash
cd educonflux-client
npm install
```

#### Environment Variables (Local vs Production)
- **Local Development**: No `.env` file is required. `vite.config.ts` automatically proxies `/api` and `/ws` requests to `http://127.0.0.1:8080`.
- **Custom Backend URL**: If your backend runs on a different host/port, copy `.env.example` to `.env` and update `VITE_API_BASE_URL` and `VITE_WS_BASE_URL`:
  ```bash
  cp .env.example .env
  ```

#### Run Tests, Lint, and Start Dev Server
```bash
# Run unit tests
npm test

# Run linter
npm run lint

# Start the development server
npm run dev
```

The frontend client runs on `http://localhost:5173`.

---

### 4. Docker Setup (Optional)

To build and run the backend container locally:
```bash
cd educonflux-backend
docker build -t educonflux-backend .
docker run -p 8080:8080 \
  -e SPRING_PROFILES_ACTIVE=prod \
  -e DATABASE_URL="jdbc:postgresql://host.docker.internal:5432/educonflux" \
  -e DATABASE_USERNAME="postgres" \
  -e DATABASE_PASSWORD="your_password" \
  -e JWT_SECRET="your_secure_secret" \
  educonflux-backend
```

---

## Production Cloud Deployment

### Backend Deployment (Render Docker)
1. Connect this GitHub repository to [Render](https://dashboard.render.com/) and create a **Web Service**.
2. Set **Root Directory** to `educonflux-backend`.
3. Set **Runtime** to `Docker` and **Dockerfile Path** to `./Dockerfile`.
4. Set **Health Check Path** to `/api/health`.
5. Configure the following **Environment Variables**:
   - `SPRING_PROFILES_ACTIVE`: `prod`
   - `DATABASE_URL`: Your production Neon PostgreSQL JDBC connection URL
   - `DATABASE_USERNAME` & `DATABASE_PASSWORD`: Database credentials
   - `JWT_SECRET`: Production JWT secret
   - `FRONTEND_URL`: `https://edu-conflux.vercel.app`
   - `MAIL_USERNAME` & `MAIL_PASSWORD`: SMTP credentials (if using SMTP)
   - `BREVO_API_KEY`, `BREVO_SENDER_EMAIL`, `BREVO_SENDER_NAME`: Brevo HTTP API credentials
   - `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_S3_ENDPOINT`, `SUPABASE_S3_ACCESS_KEY`, `SUPABASE_S3_SECRET_KEY`, `SUPABASE_S3_REGION`, `SUPABASE_S3_BUCKET_NAME`: Storage keys
6. Deploy.

*(Note: To prevent Render free-tier sleep, a keep-alive script is provided at `scripts/keep-alive.js` and can be scheduled via GitHub Actions).*

---

### Frontend Deployment (Vercel)
1. Connect this GitHub repository to [Vercel](https://vercel.com/) via **Add New > Project**.
2. Set **Root Directory** to `educonflux-client`.
3. In **Environment Variables**, add:
   - `VITE_API_BASE_URL`: `https://your-backend.onrender.com/api`
   - `VITE_WS_BASE_URL`: `https://your-backend.onrender.com/ws`
4. Deploy. Vercel handles SPA client-side routing via [vercel.json](educonflux-client/vercel.json).

---

## Automated Testing & CI/CD

Both applications include automated test suites and GitHub Actions CI workflows:

### Backend Testing Suite
- Unit tests with **JUnit 5** and **Mockito** covering `AuthService`, `AttendanceService`, `ParentService`, and `ClassroomMeetingService`.
- Context integration tests isolated using an in-memory **H2 database** in PostgreSQL compatibility mode.
- Configured in [educonflux-backend/.github/workflows/ci.yml](educonflux-backend/.github/workflows/ci.yml).

### Frontend Testing Suite
- Unit tests with **Vitest** and **React Testing Library** covering `LoginForm`, `RoleSelector`, `MeetingToolbar`, `VideoTile`, and `parentApi`.
- Strict TypeScript type-checking (`tsc -b`) and production bundle validation (`npm run build`).
- Configured in [educonflux-client/.github/workflows/ci.yml](educonflux-client/.github/workflows/ci.yml).

---

## License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

---

<div align="center">
  <b>EduConflux</b> — Unifying Education Through Technology.
</div>
