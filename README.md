# Team Project CPSC-5200-02-Team4 - Address Book

## Overview

The Address Verification and Standardization System is a web based application that validates formats and manages address data using an API driven architecture. Users can submit address information which is processed by backend services built with FastAPI and stored in a MySQL database. The system ensures addresses follow consistent formatting rules and provides a frontend interface for submitting addresses and managing configuration settings.

---

## Contents

- [Design](#design)
- [Database Setup](#database-setup)
- [Running the API](#running-the-api)
- [Running the Frontend](#running-the-frontend)

---

## Design

Folder holding design documents including the Software Design Description and PlantUML sequence diagrams.

- [Software Design Description](design/design_doc.md)

---

## Database Setup

### Prerequisites

MySQL 8+ must be installed and running on your machine.

<details>
<summary><strong>macOS (Homebrew)</strong></summary>

```bash
brew install mysql
brew services start mysql
```

</details>

<details>
<summary><strong>Windows</strong></summary>

Download and run the [MySQL Installer for Windows](https://dev.mysql.com/downloads/installer/).

During setup, choose **MySQL Server** and note the root password you set. MySQL will be available as a Windows service and should start automatically.

Alternatively, if you have [Chocolatey](https://chocolatey.org/) installed:

```powershell
choco install mysql
```

To start the service manually:

```powershell
net start MySQL80
```

</details>

<details>
<summary><strong>Linux (Ubuntu / Debian)</strong></summary>

```bash
sudo apt update
sudo apt install mysql-server
sudo systemctl start mysql
sudo systemctl enable mysql
```

</details>

---

### 1. Create the database and (optionally) a dedicated user

Connect as root and run:

```sql
CREATE DATABASE IF NOT EXISTS address_verification;
```

if you want to create a dedicated user for this table/application

```sql
CREATE USER 'address_user'@'localhost' IDENTIFIED BY 'your_password_here';
GRANT ALL PRIVILEGES ON address_verification.* TO 'address_user'@'localhost';
FLUSH PRIVILEGES;
EXIT;
```

> **Simpler alternative:** If you'd rather skip creating a dedicated user, you can use root for everything. 
Skip the `CREATE USER` and `GRANT` steps, then set `DB_USER=root` (and your root password) in `api/.env`.

---

### 2. Load the schema and seed data

Run from the repo root:

**macOS / Linux:**

```bash
mysql -u address_user -p address_verification < international_addresses.sql
mysql -u address_user -p address_verification < address_format_config.sql
```

**Windows (Command Prompt):**

```cmd
mysql -u address_user -p address_verification < international_addresses.sql
mysql -u address_user -p address_verification < address_format_config.sql
```

**Windows (PowerShell)** — PowerShell does not support `<` redirection for `mysql`:

```powershell
Get-Content international_addresses.sql | mysql -u address_user -p address_verification
Get-Content address_format_config.sql | mysql -u address_user -p address_verification
```

---

### 3. Verify the load

```bash
mysql -u address_user -p address_verification
```

Then inside the MySQL shell:

```sql
SELECT COUNT(*) FROM international_addresses;
-- expect ~1500

SELECT COUNT(*) FROM address_field_config;
-- expect rows for US, CA, IN
```

---

### Resetting the database

Both SQL files start with `DROP TABLE IF EXISTS`, so re-running them wipes and reloads cleanly:

```bash
mysql -u address_user -p address_verification < international_addresses.sql
mysql -u address_user -p address_verification < address_format_config.sql
```

---

## Running the API

The system has two FastAPI services that must both be running:

| Service | Port | File | Swagger UI |
|---|---|---|---|
| Address API | 8000 | `address.py` | http://localhost:8000/docs |
| Config API | 8001 | `config.py` | http://localhost:8001/docs |

### 1. Configure environment

Copy the example `.env` and fill in your values:

**macOS / Linux:**
```bash
cp api/.env.example api/.env
```

**Windows:**
```cmd
copy api\.env.example api\.env
```

Edit `api/.env`:

```
DB_HOST=localhost
DB_USER=address_user
DB_PASSWORD=your_password_here
DB_NAME=address_verification
ALLOWED_ORIGIN=http://localhost:5173
```

> The `.env` file is gitignored — never commit it. Each teammate maintains their own copy.

### 2. Install dependencies (first time only)

```bash
cd api
python -m venv venv
```

**macOS / Linux:**
```bash
source venv/bin/activate
pip install -r requirements.txt
```

**Windows:**
```cmd
venv\Scripts\activate
pip install -r requirements.txt
```

### 3. Run both API servers

You need two terminal windows, both inside `api/` with the venv activated.

**Terminal 1 — Address API:**
```bash
uvicorn address:app --reload --port 8000
```

**Terminal 2 — Config API:**
```bash
uvicorn config:app --reload --port 8001
```

---

## Running the Frontend

The React UI lives in `frontend/`. You need a third terminal for this.

```bash
cd frontend
npm install       # first time only
npm run dev
```

Then open [http://localhost:5173](http://localhost:5173).

> `npm install` creates thousands of files in `node_modules/` — do not commit them. They are already gitignored.

### Environment overrides (optional)

If your APIs run on different ports or hosts, create `frontend/.env` with:

```
VITE_ADDRESS_BASE_URL=http://localhost:8000
VITE_CONFIG_BASE_URL=http://localhost:8001
```

---

## Enhancement Opportunities

The current system has several areas where improvements can be made:

1. **Data Expansion**: While the current dataset contains approximately 1,200 records, the database and indexing structure support significant scaling.

2. **Authentication System**: Implementing a more robust user authentication and authorization system.
