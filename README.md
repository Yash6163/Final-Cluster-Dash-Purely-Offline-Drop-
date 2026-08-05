# 🚀 ClusterDash — Offline Distributed Cluster Monitoring Dashboard

> **An enterprise-grade, distributed infrastructure monitoring platform built completely offline using FastAPI, Next.js, PostgreSQL, Redis, and Python.**
> 
> Designed specifically for secure, air-gapped local networks, private clusters, and lab environments.

---

## 📸 Dashboard Overview

Below are screenshots of the ClusterDash prototype running in a local Swarm network:

### 📊 Central Swarm Dashboard
![Central Swarm Dashboard](images/dashboard.jpg)

### 🗺️ Swarm Network Topology Map
![Swarm Network Topology Map](images/topology.jpg)

### ⚙️ Node System Information
![Node System Specs](images/system_info.jpg)

### 💽 Disk Partitions & Network Interfaces
![Disk and Network details](images/disk_network.jpg)

### 📈 Thread & Process Monitor
![Thread and Process monitor](images/processes.jpg)

---

## ✨ Core Features

* 🚀 **Sub-Second Real-Time Telemetry**: Uses persistent WebSockets to push CPU, RAM, Disk, and Network bandwidth metrics to the dashboard.
* 🖥️ **Distributed Topology Visualization**: Automatically maps physical or virtual servers into the node architecture diagram.
* 🔒 **Secure Worker Onboarding**: Safe authentication flow where workers register using a shared secret and receive a secure, long-lived JWT token for subsequent metric pushes.
* 🔌 **Self-Healing Node Status**: Heartbeat sweep automatically flags offline/timed-out servers within 15 seconds.
* 📦 **100% Air-Gapped and Offline**: No internet access is required. Dependencies can be pre-downloaded as wheels, and frontend static assets are bundled to run locally.
* 🔔 **Instant Alerts**: Custom alerts broadcast dynamically when nodes cross utilization thresholds (CPU > 85%, RAM > 90%, Disk > 90%) or when heartbeats are lost.
* 🧩 **Zero-Configuration Fallbacks**:
  * **Database**: SQLite database file (`sqlite:///./clusterdash.db`) automatically initializes if PostgreSQL is not active.
  * **Cache & Rate-Limiter**: In-memory caching runs automatically if Redis is unreachable.
  * **Container Daemon**: Gracefully handles systems where the Docker socket is not available.

---

## 🏗️ System Architecture

```mermaid
graph LR
    subgraph Worker Nodes [📡 Distributed Nodes to Monitor]
        Node1[🖥️ Physical/VM Node 1]
        Node2[🖥️ Physical/VM Node 2]
        Node3[🖥️ Physical/VM Node N]
    end

    subgraph Manager [👑 Central Manager Hub]
        Backend[⚡ FastAPI Backend]
        Frontend[🎨 Next.js Dashboard]
        Redis[(🧠 Redis Cache)]
        Postgres[(📁 PostgreSQL History)]
    end

    Node1 -->|REST / WebSocket| Backend
    Node2 -->|REST / WebSocket| Backend
    Node3 -->|REST / WebSocket| Backend
    Backend <--> Redis
    Backend <--> Postgres
    Frontend <--> Backend
```

---

## 🔄 Sequence Workflow

```mermaid
sequenceDiagram
    participant Worker Node
    participant Manager Backend
    participant Cache/DB
    participant Dashboard Client

    Worker Node->>Manager Backend: 1. Register with Shared Secret Token
    Manager Backend->>Cache/DB: 2. Record Node Registration
    Manager Backend-->>Worker Node: 3. Issue Unique JWT Token
    
    Note over Worker Node, Manager Backend: Metric Loop (Runs Every 5 Seconds)
    
    loop Every 5 Seconds
        Worker Node->>Manager Backend: 4. POST Node/Container Telemetry (with JWT Header)
        Manager Backend->>Cache/DB: 5. Cache Live Metrics & Store in History
        Manager Backend->>Dashboard Client: 6. Broadcast Real-Time Metrics (WebSockets)
        Worker Node->>Manager Backend: 7. POST Heartbeat (with JWT Header)
        Manager Backend->>Dashboard Client: 8. Update Live Node Online/Offline Status
    end
```

---

## 🛠️ Installation & Setup (Offline / Air-Gapped Guide)

This guide walks you through setting up the central **Manager Hub** and linking individual **Worker Nodes** to it.

---

### 📦 Phase 1: Package Dependencies (On an Internet-Connected Machine)

Before transferring files to your offline network, run the packager script on an internet-enabled PC.

1. **Clone the Repository:**
   ```bash
   git clone https://github.com/Yash6163/Final-Cluster-Dash-Purely-Offline-Drop-.git
   cd Final-Cluster-Dash-Purely-Offline-Drop-
   ```

2. **Run the Packager Script:**
   ```bash
   chmod +x package-offline.sh
   ./package-offline.sh
   ```
   * **What this does:**
     * Compiles and exports the Next.js static build into HTML/JS files under `frontend/out`.
     * Downloads offline Python wheels (`.whl`) matching Linux `x86_64` (Python 3.9/Rocky Linux 9.6) to `offline-assets/wheels`.

3. **Transfer the Assets:**
   Compress and copy the entire workspace folder (containing `offline-assets`, `backend`, `frontend`, and `worker`) to a USB drive and move it to your offline servers.

---

### 👑 Phase 2: Set Up the Central Manager (The Monitoring Hub)

The Manager machine hosts the central database, caches telemetry, receives worker metrics, and serves the dashboard UI to browser clients.

#### 1. Launch the Manager
Transfer the workspace folder to the Manager machine and start the launcher script:
```bash
chmod +x start-offline-manager.sh
./start-offline-manager.sh
```

* **What happens behind the scenes:**
  * It sets up a Python virtual environment under `backend/venv`.
  * It installs backend dependencies offline from the local `offline-assets/wheels`.
  * It automatically detects the Manager's local network IP address (e.g., `192.168.1.100`).
  * It boots the FastAPI server (Uvicorn) on port **8000** which serves **both** the Next.js dashboard UI at `/` and backend endpoints at `/api/v1`.

#### 2. Access the Manager Dashboard
Once started, open a browser on any device in the same network and navigate to:
* **Frontend Web Dashboard**: `http://<MANAGER_IP>:8000`
* **Swagger API Documentation**: `http://<MANAGER_IP>:8000/docs`

#### 3. Database & Caching Overrides (Optional)
By default, the Manager runs with an automatic SQLite database and in-memory caching fallback. If you prefer to connect to actual PostgreSQL and Redis services, configure them in `backend/.env`:
```ini
# PostgreSQL Config
POSTGRES_SERVER=localhost
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres
POSTGRES_DB=clusterdash
POSTGRES_PORT=5432

# Redis Config
REDIS_HOST=localhost
REDIS_PORT=6379
```

---

### 📡 Phase 3: Set Up and Connect Worker Nodes (The Servers to Monitor)

Perform this setup on **every physical machine, virtual machine, or Rocky Linux node** that you want to register and monitor in your cluster.

#### 1. Transfer Worker Files
On each node, copy only the following items from the project folder:
* The `worker` directory.
* The `offline-assets` directory (contains the cached dependency wheels).

#### 2. Start the Setup Daemon

##### On Linux or macOS Nodes:
```bash
cd worker
chmod +x run-worker.sh
./run-worker.sh
```

##### On Windows Nodes (PowerShell / Command Prompt):
```cmd
cd worker
run-worker.bat
```

#### 3. Respond to Connection Prompts
When you execute the worker script, it will interactively prompt you for settings:
1. **Enter Manager IP Address**: Enter the local IP address of your Manager server (e.g., `192.168.1.100` printed in Phase 2). Press Enter to default to `localhost`.
2. **Enter Node Role**: Enter the role you want this machine to display on the topology map (`worker` or `manager`). Press Enter to default to `worker`.

#### 4. Verification
The script will perform the following actions:
* Sets up a virtual environment at `worker/venv`.
* Installs dependencies offline using local wheel files.
* Registers itself at `http://<MANAGER_IP>:8000/api/v1/register` using the secret key `clusterdash-worker-secret-token`.
* Saves its registration credentials to `worker/.worker_config.json` so it can automatically resume on restarts.
* Streams live CPU, memory, storage, interface throughput, and container stats to the Manager every 5 seconds.

---

## 🔒 Security & Node Handshake Flow

```text
                  Worker Daemon Boot
                           │
                           ▼
            Does worker/.worker_config.json exist?
             ├── YES ──► Load JWT and resume streaming telemetry
             └── NO  ──► Initiate node registration handshake
                           │
                           ▼
          POST /api/v1/register (Shared Secret Token)
                           │
                           ▼
        Backend creates record & issues unique JWT Token
                           │
                           ▼
        Save Token & Node ID to worker/.worker_config.json
                           │
                           ▼
           Authenticated Metrics & Heartbeat Uploads
```

---

## 📂 Project Structure

```text
ClusterDash/
├── backend/                  # Central FastAPI Backend Engine
│   ├── app/
│   │   ├── api/              # REST Endpoints and WebSockets
│   │   ├── adapters/         # Docker client and physical storage adapters
│   │   ├── core/             # Settings, DB config, and Redis hooks
│   │   ├── domain/           # System core model declarations
│   │   └── services/         # Node service, alerts, and registration
│   ├── main.py               # Application entry point
│   └── requirements.txt      # Python dependencies for backend server
│
├── frontend/                 # Next.js React Dashboard Interface
│   ├── src/                  # React views, charts, and topologies
│   ├── next.config.js        # Output format is configured as 'export'
│   └── package.json          # Node dependencies
│
├── worker/                   # Distributed Node Daemon
│   ├── daemon.py             # Active telemetry scraper & heartbeat client
│   ├── requirements.txt      # Daemon libraries (psutil, requests)
│   ├── run-worker.sh         # Interactive setup utility for Linux/macOS
│   └── run-worker.bat        # Interactive setup utility for Windows
│
├── offline-assets/           # Pre-downloaded Wheels & offline packages
├── start-offline-manager.sh  # Manager launch script
├── package-offline.sh        # Dependency grabber and build script
└── README.md                 # Project handbook (this file)
```

---

## 📊 Collected Telemetry Metrics

| Telemetry Group | Metrics Tracked |
| :--- | :--- |
| **Node host metrics** | CPU Usage (%), Memory Usage (%), Storage space, Network throughput (MB/s up/down), CPU load average, Host Uptime |
| **Container metrics** | List of containers, container state (running/exited/paused), memory allocation (%), CPU execution (%), restarts |
| **Alert telemetry** | Trigger alarms for Resource Spikes, Dead Heartbeats, or crash reports on target applications |

---

## 👨‍💻 Author & Support

Developed with ❤️ by **Yash Kumar**  
Jaypee Institute of Information Technology  
*B.Tech in Computer Science Engineering*  

If you find ClusterDash helpful for your local network, feel free to give the repository a ⭐ on [GitHub](https://github.com/Yash6163/Final-Cluster-Dash-Purely-Offline-Drop-).
