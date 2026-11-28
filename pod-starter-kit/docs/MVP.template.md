# <Project Name> — MVP Specification

> **Execution Mode:** Use `NirmanPod` (`pod-autopilot`) to build this MVP.

## 1. Product Overview
<!-- 2–3 sentences describing what the product does and who it is for. -->

## 2. Tech Stack
- **Backend:** <!-- e.g., Python FastAPI + SQLAlchemy + PostgreSQL -->
- **Frontend:** <!-- e.g., Next.js / React + Tailwind CSS (or Flutter) -->
- **Auth & RBAC:** <!-- e.g., JWT + Role-Based Access Control (admin, member) -->
- **Deployment Target:** <!-- e.g., Docker Compose locally, GCP Cloud Run / OCI ARM -->

## 3. User Roles
- **Admin:** <!-- permissions -->
- **User:** <!-- permissions -->

## 4. Core Features & User Stories
1. **Auth:** Users can sign up, log in, and fetch their profile.
2. **Core Resource:** <!-- CRUD / workflow stories -->
3. **Health & Readiness:** `/health` and `/ready` endpoints for container smoke tests.

## 5. Non-Functional Requirements
- Free-tier cloud limits (`min_instance_count = 0`, `max_instance_count = 2`).
- Automated unit/integration tests and lint checks required per issue.
