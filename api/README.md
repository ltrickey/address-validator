# API Layer

## Setup Instructions

1. Create a virtual environment:
```bash
python3 -m venv .venv
source .venv/bin/activate  # On macOS/Linux
# On Windows: .venv\Scripts\activate
```

2. Install Requirements:
```bash
pip install -r requirements.txt
```

## Running Locally

The project has two FastAPI apps that run as separate services on different ports:

| App | File | Default Port |
|-----|------|-------------|
| Address API | `address.py` | 8000 |
| Config API | `config.py` | 8001 |

Run each in its own terminal tab with auto-reload enabled for development:

```bash
# Terminal 1 — Address API
fastapi dev address.py --port 8000

# Terminal 2 — Config API
fastapi dev config.py --port 8001
```

`fastapi dev` enables hot reload so the server restarts automatically when you save changes.

Interactive docs (Swagger UI) are available at:
- Address API: `http://localhost:8000/docs`
- Config API: `http://localhost:8001/docs`

## Deploying to Production

### Overview

In production, `fastapi dev` is replaced by a production-grade ASGI server — [Uvicorn](https://www.uvicorn.org/) is the standard choice and is already included with `fastapi[standard]`. Both apps run as separate processes, typically behind a reverse proxy like Nginx.

### Running with Uvicorn directly

```bash
# Address API
uvicorn address:app --host 0.0.0.0 --port 8000 --workers 4

# Config API
uvicorn config:app --host 0.0.0.0 --port 8001 --workers 4
```

- `address:app` refers to the `app` variable inside `address.py` (same pattern for `config:app`)
- `--host 0.0.0.0` makes the service reachable externally (not just localhost)
- `--workers 4` runs multiple processes to handle concurrent requests; a common starting point is `(2 × CPU cores) + 1`

### Process Management with systemd (Linux server)

To keep both services running after reboots or crashes, create a systemd unit file for each.

**`/etc/systemd/system/address-api.service`**
```ini
[Unit]
Description=Address API
After=network.target

[Service]
User=www-data
WorkingDirectory=/path/to/address_verification_repo/api
ExecStart=/path/to/address_verification_repo/api/.venv/bin/uvicorn address:app --host 0.0.0.0 --port 8000 --workers 4
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

**`/etc/systemd/system/config-api.service`**
```ini
[Unit]
Description=Config API
After=network.target

[Service]
User=www-data
WorkingDirectory=/path/to/address_verification_repo/api
ExecStart=/path/to/address_verification_repo/api/.venv/bin/uvicorn config:app --host 0.0.0.0 --port 8001 --workers 4
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

Enable and start both services:
```bash
sudo systemctl daemon-reload
sudo systemctl enable address-api config-api
sudo systemctl start address-api config-api
```

### Nginx Reverse Proxy (optional but recommended)

Running Nginx in front of both services lets you serve both under the same domain with clean URL paths, handle TLS/HTTPS, and add rate limiting.

```nginx
server {
    listen 80;
    server_name your-domain.com;

    location /api/address/ {
        proxy_pass http://127.0.0.1:8000/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    location /api/config/ {
        proxy_pass http://127.0.0.1:8001/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

### Docker (alternative to systemd)

If the team prefers containers, each app can be run as a Docker container.

**`Dockerfile`** (shared, pass the app file as a build arg or env var)
```dockerfile
FROM python:3.13-slim

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .

CMD ["uvicorn", "address:app", "--host", "0.0.0.0", "--port", "8000"]
```

Run both containers:
```bash
docker build -t address-api .
docker run -d -p 8000:8000 --name address-api address-api

# Override the CMD for the config app using the same image
docker run -d -p 8001:8001 --name config-api address-api \
  uvicorn config:app --host 0.0.0.0 --port 8001
```

## Testing

## API Design

These are the publicly available endpoints for the front end client.

---

### Configuration

#### 1. Health Check

`GET /` or `GET /health-check`

Returns the health status of the config API.

**Example Request**
```
GET /health-check
```

**Response — 200 OK**
```json
{
  "healthCheck": "OK"
}
```

---

#### 2. Get Country Configuration

`GET /v1/config/{countryCode}`

Returns the address format configuration for a specific country. This enables the UI to dynamically render the correct address form fields for that country.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `countryCode` | string | Yes | Two-letter country code (e.g. `US`) |

**Example Request**
```
GET /v1/config/US
```

**Response — 200 OK**
```json
{
  "country": "USA",
  "fields": [
    {
      "generic_field_name": "addressLine1",
      "display_label": "Street Address",
      "display_order": 1,
      "is_required": true,
      "input_type": "text",
      "placeholder": "123 Main St",
      "validation_pattern": null,
      "validation_message": null,
      "max_length": 255
    },
    {
      "generic_field_name": "addressLine2",
      "display_label": "Apt / Suite / Unit",
      "display_order": 2,
      "is_required": false,
      "input_type": "text",
      "placeholder": "Apt 4B",
      "validation_pattern": null,
      "validation_message": null,
      "max_length": 255
    },
    {
      "generic_field_name": "city",
      "display_label": "City",
      "display_order": 3,
      "is_required": true,
      "input_type": "text",
      "placeholder": "Seattle",
      "validation_pattern": null,
      "validation_message": null,
      "max_length": 100
    },
    {
      "generic_field_name": "administrative_area",
      "display_label": "State",
      "display_order": 4,
      "is_required": true,
      "input_type": "select",
      "placeholder": null,
      "validation_pattern": null,
      "validation_message": "Please select a state",
      "max_length": null
    },
    {
      "generic_field_name": "postal_code",
      "display_label": "Zip Code",
      "display_order": 5,
      "is_required": true,
      "input_type": "text",
      "placeholder": "98101",
      "validation_pattern": "^\\d{5}(-\\d{4})?$",
      "validation_message": "Enter a valid ZIP (e.g. 98101 or 98101-1234)",
      "max_length": 10
    }
  ]
}
```

| Status | Meaning |
|--------|---------|
| 404 | Country configuration not found |
| 400 | Invalid country code |

---

### Countries

#### 1. Get All Countries

`GET /v1/countries`

Returns a list of all countries.

**Example Request**
```
GET /v1/countries
```

**Note:** corresponds to Database Query: 
```sql
SELECT COUNTRIES
```


**Response — 200 OK**
```json
{
  "countries": ["US", "CA", "IN"]
}
```

---



| Status | Meaning |
|--------|---------|
| 404 | Country not found |

---

### Administrative Areas

#### 3. Get All Admin Areas for a Country

`GET /v1/countries/{country_id}/admin_areas`

Returns all administrative areas (states, provinces, etc.) for a given country.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `country_id` | string | Yes | Country identifier (e.g. `US`) |

**Example Request**
```
GET /v1/countries/US/admin_areas
```

**Note:** corresponds to Database Query: 
```sql
SELECT ADMIN_AREAS WHERE COUNTRY_ID = "US"
```

**Response — 200 OK**
```json
{
  "admin_areas": [
    "Alabama", 
    "Alaska", 
    "Arizona",
    ...]
}
```

---

### Cities

#### 5. Get All Cities for an Admin Area

`GET /v1/admin_areas/{admin_area_id}/cities`

Returns all cities within a given administrative area.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `admin_area_id` | string | Yes | Admin area identifier (e.g. `WA`) |

**Example Request**
```
GET /v1/admin_areas/WA/cities
```

**Note:** corresponds to Database Query: 
```sql
SELECT CITIES WHERE ADMIN_AREA = "WA"
```

**Response — 200 OK**
```json
{
  "cities": [
    "Seattle", 
    "Tacoma", 
    "Bellevue",
    ...]
}
```

### Streets

#### 7. Search Streets

`GET /v2/streets`

Returns streets filtered by any combination of query parameters. All parameters are optional but at least one should be provided.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `country_id` | string | No | Filter by country (e.g. `US`) |
| `admin_area_id` | string | No | Filter by administrative area (e.g. `WA`) |
| `city_id` | string | No | Filter by city (e.g. `seattle`) |
| `postal_code` | string | No | Filter by postal code (e.g. `98101`) |

**Example Requests**
```
GET /v2/streets?country_id=US&admin_area_id=WA&city_id=seattle
```
**Note:** corresponds to Database Query: 
```sql
#TODO: NOT SURE WHAT THE QUERY SHOULD BE.  MAYBE WE DO NEED DUPLICATED DATA IN CONFIG TABLE?
```

**Response — 200 OK**
```json
{
  "streets": "all"
}
```

| Status | Meaning |
|--------|---------|
| 400 | No search parameters provided |
| 404 | No matching streets found |

---

### Addresses

#### 8. Search Addresses

`GET /v1/address`

Searches addresses using flexible query parameters. Supports country-specific and cross-country lookup. All parameters are optional but at least one should be provided.

Results are paginated. Use `limit` and `offset` to page through large result sets.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `name` | string | No | Name associated with the address |
| `address_line1` | string | No | Primary street address |
| `address_line2` | string | No | Secondary address info (apt, suite, etc.) |
| `city_id` | string | No | City identifier |
| `admin_area_id` | string | No | Administrative area identifier |
| `country_id` | string | No | Country identifier |
| `postal_code` | string | No | Postal / ZIP code |
| `limit` | integer | No | Number of results to return. Default: `25`. Max: `100`. |
| `offset` | integer | No | Number of results to skip. Default: `0`. |

**Example Requests**
```
GET /v1/address?country_id=US
GET /v1/address?country_id=US&admin_area_id=WA&city_id=seattle
GET /v1/address?postal_code=98101
GET /v1/address?name=John%20Doe&country_id=US
```

**Example Requests with Pagination**
```
# First page (results 1–25)
GET /v1/address?country_id=US&admin_area_id=WA&limit=25&offset=0

# Second page (results 26–50)
GET /v1/address?country_id=US&admin_area_id=WA&limit=25&offset=25

# Smaller page size
GET /v1/address?city_id=seattle&limit=10&offset=0
```

**Response — 200 OK**
```json
{
  "data": [
    {
      "name": "John Doe",
      "address_line1": "123 Main St",
      "address_line2": null,
      "city_id": "seattle",
      "admin_area_id": "WA",
      "country_id": "US",
      "postal_code": "98101"
    }
  ],
  "total": 142,
  "limit": 25,
  "offset": 0
}
```

The `total` field is the count of all matching rows regardless of pagination. Clients can use `total`, `limit`, and `offset` to calculate page count and determine whether more results exist:

```
total_pages = ceil(total / limit)
has_next    = offset + limit < total
next_offset = offset + limit
```

#### Pagination Strategy

Address data is relatively static (infrequent writes), so results are safe to cache at the DAL layer using the full query + pagination params as the cache key (not implemented but could be in future). 
The API layer does not cache — it passes `limit` and `offset` directly to the DAL.

**DAL contract:** the DAL `search` method must accept `limit: int` and `offset: int` alongside the filter parameters, and return:
```json
{
  "data": [ ...list of address objects... ],
  "total": <total matching row count>
}
```

| Status | Meaning |
|--------|---------|
| 400 | No search parameters provided |
| 404 | No matching addresses found |
| 422 | Invalid pagination parameters (e.g. limit > 100) |
| 500 | Internal server error |
