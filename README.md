# 🚀 ClusterDash — Offline Distributed Cluster Monitoring Dashboard

> **An enterprise-grade distributed infrastructure monitoring platform built completely offline using Docker, FastAPI, PostgreSQL, Redis and Next.js.**

ClusterDash is a real-time monitoring dashboard designed for multi-node environments. It continuously collects host and container telemetry from multiple machines, processes it through a centralized backend, stores historical metrics, and streams live updates to an interactive web dashboard.

Unlike traditional monitoring tools that rely on cloud services, ClusterDash is designed to work **entirely on a local network**, making it suitable for secure environments, research labs, private clusters and educational deployments.

---

# 📸 Dashboard

> *(Add screenshots here)*

```
images/
├── dashboard.png
├── topology.png
├── alerts.png
├── nodes.png
└── metrics.png
```

---

# ✨ Features

- ✅ Real-time distributed node monitoring
- ✅ Docker Swarm topology visualization
- ✅ Live CPU, RAM, Disk and Network statistics
- ✅ Container monitoring
- ✅ PostgreSQL historical metric storage
- ✅ Redis caching
- ✅ JWT secured worker authentication
- ✅ Automatic node registration
- ✅ Heartbeat monitoring
- ✅ Alert generation
- ✅ WebSocket powered live dashboard
- ✅ Fully Offline Architecture
- ✅ Clean Architecture (Repository + Adapter Pattern)

---

# 🏗 System Architecture

```mermaid
graph LR

subgraph Worker Nodes

Node1[Worker Node 1]
Node2[Worker Node 2]
Node3[Worker Node N]

end

subgraph Manager

Backend[FastAPI Backend]

Redis[(Redis)]

Postgres[(PostgreSQL)]

Frontend[Next.js Dashboard]

end

Node1 --> Backend
Node2 --> Backend
Node3 --> Backend

Backend --> Redis
Backend --> Postgres
Backend --> Frontend
```

---

# 🔄 Monitoring Workflow

```mermaid
sequenceDiagram

participant Worker
participant Backend
participant PostgreSQL
participant Redis
participant Dashboard

Worker->>Backend: Register Node

Backend->>PostgreSQL: Create Node

Backend-->>Worker: JWT Token

loop Every 5 Seconds

Worker->>Backend: Metrics

Backend->>Redis: Cache

Backend->>PostgreSQL: Store History

Backend->>Dashboard: WebSocket Broadcast

Worker->>Backend: Heartbeat

Backend->>Dashboard: Update Status

end
```

---

# 🛠 Tech Stack

## Backend

- FastAPI
- SQLAlchemy
- PostgreSQL
- Redis
- JWT Authentication
- WebSockets
- Pydantic
- psutil
- Docker SDK

---

## Frontend

- Next.js
- React
- TypeScript
- TailwindCSS
- Recharts

---

## Infrastructure

- Docker
- Docker Compose
- Docker Swarm
- Linux
- Nginx Ready
- Local Network Deployment

---

# 📂 Project Structure

```text
ClusterDash/

├── backend/
│   ├── app/
│   │   ├── api/
│   │   ├── adapters/
│   │   ├── core/
│   │   ├── database/
│   │   ├── domain/
│   │   ├── models/
│   │   ├── schemas/
│   │   ├── services/
│   │   └── websocket/
│   ├── main.py
│   └── Dockerfile
│
├── frontend/
│   ├── src/
│   ├── public/
│   └── Dockerfile
│
├── worker/
│   ├── daemon.py
│   └── Dockerfile
│
├── docker-compose.yml
├── docker-compose.swarm.yml
└── README.md
```

---

# 🔐 Authentication Flow

```text
Worker Starts
      │
      ▼
Registers with Backend
      │
      ▼
Receives JWT Token
      │
      ▼
Authenticated Metrics Upload
      │
      ▼
Heartbeat Every 5 Seconds
      │
      ▼
Dashboard Updates Live
```

---

# ⚡ Live Data Pipeline

```text
Docker Engine
       │
       ▼
Worker Daemon
       │
       ▼
REST API
       │
       ▼
Redis Cache
       │
       ▼
PostgreSQL
       │
       ▼
WebSocket
       │
       ▼
Next.js Dashboard
```

---

# 🚀 Running Locally

## Clone Repository

```bash
git clone https://github.com/Yash6163/Final-Cluster-Dash-Purely-Offline-Drop-.git

cd Final-Cluster-Dash-Purely-Offline-Drop-
```

---

## Start Everything

```bash
docker compose up --build
```

---

## Access Services

| Service | URL |
|----------|-----|
| Dashboard | http://localhost:3000 |
| Backend API | http://localhost:8000 |
| Swagger Docs | http://localhost:8000/docs |

---

# 🌐 Distributed Deployment

Initialize Docker Swarm

```bash
docker swarm init
```

Join Worker

```bash
docker swarm join --token <TOKEN> <MANAGER_IP>:2377
```

Deploy Stack

```bash
docker stack deploy -c docker-compose.swarm.yml clusterdash
```

Run Worker Daemon

```bash
python daemon.py
```

Workers automatically

- Register themselves
- Authenticate
- Collect telemetry
- Send heartbeats
- Stream metrics

---

# 📊 Metrics Collected

## Node Metrics

- CPU Usage
- Memory Usage
- Disk Usage
- Network Throughput
- Uptime
- Load Average

---

## Container Metrics

- Running Containers
- Container Status
- CPU %
- Memory %
- Restart Count
- Image
- Health Status

---

# 🚨 Alert Engine

ClusterDash continuously checks incoming telemetry against configurable thresholds.

Supported alerts include

- High CPU Usage
- High RAM Usage
- High Disk Usage
- Offline Nodes
- Container Failures
- Missing Heartbeats

Alerts are immediately broadcast to every connected dashboard using WebSockets.

---

# 🧠 Software Architecture

The project follows **Clean Architecture** principles.

```
Presentation Layer

↓

API Layer

↓

Service Layer

↓

Repository Layer

↓

Database
```

Benefits:

- Loose coupling
- Easy testing
- Easy adapter replacement
- Scalable architecture
- Industry-standard design

---

# 🎯 Future Improvements

- Prometheus Integration
- Grafana Support
- Kubernetes Monitoring
- Node Exporter
- Role Based Access Control
- Email Alerts
- Slack Integration
- Mobile Dashboard
- Historical Analytics
- Predictive Failure Detection using ML

---

# 👨‍💻 Author

**Yash Kumar**

B.Tech Computer Science Engineering

Jaypee Institute of Information Technology

---

# ⭐ Support

If you found this project useful, consider giving it a ⭐ on GitHub.

It helps the project reach more developers and motivates future improvements.
