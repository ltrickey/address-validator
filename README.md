# Repo for Team Project CPSC-5200-02-Team4

## Contents

- [Design](#design)
- [Database Setup](#database-setup)
- [Running the API](#running-the-api)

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

### 1. Create the database

**macOS / Linux:**

```bash
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS address_verification;"
```

**Windows (from Command Prompt or PowerShell):**

```cmd
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS address_verification;"
```

If `mysql` is not on your PATH on Windows, run from the MySQL install directory (typically `C:\Program Files\MySQL\MySQL Server 8.0\bin`) or add it to your PATH.

---

### 2. Load the schema and seed data

There are two SQL files to load, in order. Run from the repo root:

**macOS / Linux:**

```bash
# 1. Main address table (schema + ~1500 seed rows)
mysql -u root -p address_verification < international_addresses.sql

# 2. Address field config table (form rendering rules per country)
mysql -u root -p address_verification < address_format_config.sql
```

**Windows (Command Prompt):**

```cmd
mysql -u root -p address_verification < international_addresses.sql
mysql -u root -p address_verification < address_format_config.sql
```

**Windows (PowerShell)** — PowerShell does not support `<` redirection for `mysql`, use `--execute` instead:

```powershell
Get-Content international_addresses.sql | mysql -u root -p address_verification
Get-Content address_format_config.sql | mysql -u root -p address_verification
```

---

### 3. Verify the load

Connect to the database:

```bash
mysql -u root -p address_verification
```

Then inside the MySQL shell:

```sql
SELECT COUNT(*) FROM international_addresses;
-- expect ~1500

SELECT COUNT(*) FROM address_field_config;
-- expect rows for US, CA, IN

SHOW INDEX FROM international_addresses;
-- confirm idx_street_lookup and idx_ft are present
```

---

### Resetting the database

The `international_addresses.sql` file starts with `DROP TABLE IF EXISTS`, so re-running it will wipe and reload that table cleanly:

```bash
mysql -u root -p address_verification < international_addresses.sql
mysql -u root -p address_verification < address_format_config.sql
```

---

## Running the API

See [api/README.md](api/README.md) for full instructions on setting up the Python virtual environment and running the FastAPI server locally.

### 1. Configure the database connection

The API reads its database credentials from a `.env` file. Copy the example and fill in your own values:

**macOS / Linux:**

```bash
cp api/.env.example api/.env
```

**Windows:**

```cmd
copy api\.env.example api\.env
```

Then open `api/.env` and set your credentials:

```
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=your_password_here
DB_NAME=address_verification
```

> The `.env` file is gitignored — never commit it. Each teammate maintains their own copy.

### 2. Install dependencies and run

**macOS / Linux:**

```bash
cd api
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
uvicorn address:app --reload --port 8000
```

**Windows:**

```cmd
cd api
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
uvicorn address:app --reload --port 8000
```

API docs available at [http://localhost:8000/docs](http://localhost:8000/docs) (Swagger UI).

---

## Running the Frontend

The React UI lives in `frontend/`.

```bash
cd frontend
npm install
npm run dev
```

Then open `http://localhost:5173`.

### Note about `npm install` and Git

Running `npm install` will create **2k+ files** in `frontend/node_modules/`.  
Ensure `.gitignore` includes:

```
node_modules/
frontend/node_modules/
frontend/dist/
frontend/.vite/
frontend/.env
```

If your source control shows thousands of changes after install, do **not** add them; just commit the frontend source files.

### Environment overrides (optional)

If your API runs on different ports/hosts, set:

```
VITE_ADDRESS_BASE_URL=http://localhost:8000
VITE_CONFIG_BASE_URL=http://localhost:8001
```
