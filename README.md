# 🌿 Carbon Intelligence Platform

<div align="center">

![Carbon Intelligence Platform](https://img.shields.io/badge/Carbon%20Intelligence-Platform-2ea44f?style=for-the-badge&logo=leaf&logoColor=white)
![Status](https://img.shields.io/badge/Status-Active%20Development-orange?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)

**A comprehensive, AI-driven platform for tracking, analyzing, and reducing carbon footprints across individuals, enterprises, and software infrastructure.**

[🌍 Overview](#overview) • [✨ Features](#features) • [🏗️ Architecture](#architecture) • [🚀 Getting Started](#getting-started) • [📖 Documentation](#documentation) • [🤝 Contributing](#contributing)

</div>

---

## 🌍 Overview

The **Carbon Intelligence Platform** is a next-generation environmental monitoring and intelligence system designed to operate across three distinct scales:

| Scale | Target Users | Primary Focus |
|-------|-------------|---------------|
| 🧑 **Individual** | Everyday users | Daily habit tracking, personal carbon scores |
| 🏢 **Enterprise** | Corporate administrators & IT teams | Multi-location monitoring, compliance reporting |
| 💻 **Software Infrastructure** | DevOps & Lab operators | Operational carbon footprint of software projects |

> *"Transforming raw emissions data into actionable intelligence — empowering every stakeholder to measure, understand, and reduce their carbon impact through AI-driven insights and real-time analytics."*

---

## ✨ Features

### 🔬 Carbon Scope Classification Engine
- **Scope 1** — Direct emissions from owned/controlled sources
- **Scope 2** — Indirect emissions from purchased electricity
- **Scope 3** — All other indirect value-chain emissions
- Automated scope tagging with confidence scoring

### 🔥 Hotspot Detection & Analysis
- AI-powered identification of highest-emission activities
- Real-time anomaly detection and alerting
- Trend-based predictive hotspot forecasting

### 💰 Financial Cost Correlation
- Carbon-to-currency conversion using live carbon credit pricing
- Cost attribution per department, location, or activity
- ROI analysis for reduction initiatives

### 🤖 AI-Driven Recommendations Engine
- Personalized reduction roadmaps for individuals
- Enterprise-level optimization strategies
- ML-based forecasting for future emission trends

### 🔮 What-If Scenario Simulator
- Interactive scenario modeling for policy evaluation
- "Green switch" simulations (e.g., EV adoption, renewable energy)
- Impact quantification before implementation

### 🖥️ Software Infrastructure Carbon Tracking
- Real-time server resource monitoring
- Per-project carbon attribution for software workloads
- Lab environment carbon footprint dashboard

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────┐
│                   CLIENT LAYER                          │
│  ┌─────────────────┐    ┌──────────────────────────┐   │
│  │  Mobile App     │    │  Enterprise Web Portal   │   │
│  │  (iOS/Android)  │    │  (Dashboard & Analytics) │   │
│  └────────┬────────┘    └────────────┬─────────────┘   │
└───────────┼─────────────────────────┼──────────────────┘
            │                         │
            ▼                         ▼
┌─────────────────────────────────────────────────────────┐
│              API GATEWAY LAYER                          │
│  REST APIs + GraphQL + WebSocket (Real-time)            │
└──────────────────────────┬──────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────┐
│                CORE ENGINE LAYER                        │
│  ┌──────────────┐ ┌─────────────┐ ┌──────────────────┐ │
│  │ Carbon Scope │ │  Hotspot    │ │  Financial Cost  │ │
│  │ Classifier   │ │  Detector   │ │  Correlator      │ │
│  └──────────────┘ └─────────────┘ └──────────────────┘ │
│  ┌──────────────┐ ┌─────────────┐ ┌──────────────────┐ │
│  │ AI/ML Engine │ │  What-If    │ │  Alert System    │ │
│  │ (Forecasting)│ │  Simulator  │ │  (Real-time)     │ │
│  └──────────────┘ └─────────────┘ └──────────────────┘ │
└──────────────────────────┬──────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────┐
│                   DATA LAYER                            │
│  ┌──────────────────┐    ┌──────────────────────────┐  │
│  │ PostgreSQL       │    │  MongoDB / Time-series   │  │
│  │ (Relational)     │    │  (Non-Relational)        │  │
│  └──────────────────┘    └──────────────────────────┘  │
└─────────────────────────────────────────────────────────┘
```

---

## 📁 Project Structure

```
carbon-intelligence-platform/
│
├── 📋 docs/                   # Documentation
├── 📱 mobile/                 # Mobile Application (iOS & Android)
├── 🌐 web/                    # Enterprise Web Dashboard
├── ⚙️  backend/                # Backend APIs & Core Engines
├── 🤖 ai-engine/              # ML Models & AI Recommendation Engine
├── 🧪 tests/                  # Test Suites
└── 🐳 infrastructure/         # Docker, CI/CD, Cloud Configs
```

---

## 🚀 Getting Started

### Prerequisites

- Node.js ≥ 18.x
- Python ≥ 3.10
- PostgreSQL ≥ 15
- Docker & Docker Compose

### 🚀 Quick Start (Running US-01 & US-02)

#### 1. Clone this branch
```bash
git clone -b us01-us02-carbon-financials https://github.com/Professsor69/carbon-intelligence-platform.git
cd carbon-intelligence-platform
```

#### 2. Start the Backend API (FastAPI)
```bash
cd backend
pip install -r requirements.txt
python -m uvicorn main:app --host 0.0.0.0 --port 8000
```
> Database tables and regional carbon benchmarks initialize automatically on first startup.  
> Interactive API Docs: `http://localhost:8000/api/v1/docs`

#### 3. Start the Web Dashboard
**Option A: Instant Launch (No Flutter installation required):**
```bash
cd frontend
python -m http.server 3000 --directory build/web
```

**Option B: Run from Flutter Source (if Flutter SDK is installed):**
```bash
cd frontend
flutter pub get
flutter run -d chrome --web-port 3000
```

#### 4. Access the Live Platform
- **US-01 (Personal Carbon Tracking)**: `http://localhost:3000/#/personal/dashboard`
- **US-02 (Enterprise Financial Correlation)**: `http://localhost:3000/#/enterprise/dashboard`

---

## 📖 Documentation

Full project documentation is available in the [`docs/`](./docs/) directory.

---

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/your-feature-name`)
3. Commit your changes (`git commit -m 'feat: add some feature'`)
4. Push to the branch (`git push origin feature/your-feature-name`)
5. Open a Pull Request

---

## 👥 Team

| Role | Responsibility |
|------|---------------|
| Project Lead | Overall system vision & stakeholder management |
| Backend Engineer | Core engines, APIs, database design |
| Frontend Engineer | Web dashboard & mobile application |
| AI/ML Engineer | Forecasting models & recommendation engine |
| DevOps Engineer | Infrastructure, CI/CD, cloud deployment |

---

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](./LICENSE) file for details.

---

<div align="center">

**🌱 Building a greener future, one data point at a time.**

</div>
