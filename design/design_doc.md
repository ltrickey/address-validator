Team 4: Sritha Krishna, Yashashree Bedmutha, Lynn Trickey, Anurag Jindal   
TP3 - Team Project  
Date - 3/15/2026    
CPSC 5200-02 26WQ   

# Software Design Description
## For Address Verification System

Table of Contents
=================
* [Revision History](#revision-history)
* 1 [Introduction](#1-introduction)
  * 1.1 [Document Purpose](#11-document-purpose)
  * 1.2 [Subject Scope](#12-subject-scope)
  * 1.3 [Definitions, Acronyms and Abbreviations](#13-definitions-acronyms-and-abbreviations)
  * 1.4 [References](#14-references)
  * 1.5 [Document Overview](#15-document-overview)
* 2 [Design](#2-design)
  * 2.1 [Stakeholder Concerns](#21-stakeholder-concerns)
  * 2.2 [Selected Viewpoints](#22-selected-viewpoints)
    * 2.2.1 [Context](#221-context)
    * 2.2.2 [Composition](#222-composition)
    * 2.2.3 [Logical](#223-logical)
    * 2.2.4 [Dependency](#224-dependency)
    * 2.2.5 [Information](#225-information)
    * 2.2.6 [Interface](#226-interface)
    * 2.2.7 [Structure](#227-structure)
    * 2.2.8 [Interaction](#228-interaction)
    * 2.2.9 [State dynamics](#229-state-dynamics)
    * 2.2.10 [Algorithm](#2210-algorithm)
    * 2.2.11 [Resources](#2211-resources)
    * 2.2.12 [Deployment](#2212-deployment)
    * 2.2.13 [Concurrency](#2213-concurrency)
    * 2.2.14 [Behavioral](#2214-behavioral)
  * 2.3 [Design Views](#23-design-views)
* 3 [Appendixes](#3-appendixes)

## Revision History
| Name | Date    | Reason For Changes  | Version   |
| ---- | ------- | ------------------- | --------- |
| Lynn | 3.13.26 | Combining prev work into new document |  |
|  All | 3.15.26 | Updating for final submit |       1    |
|      |         |                     |           |

## 1. Introduction

### 1.1 Document Purpose
This Software Design Description (SDD) describes the architecture and design decisions for the Address Verification System, developed as a team project for CPSC 5200 Software Architecture and Design (26WQ) at Seattle University. 
It is intended for the development team, course instructors, and anyone who needs to understand, evaluate, or maintain the system.

**Team Members:** Sritha Krishna, Yashashree Bedmutha, Lynn Trickey, Anurag Jindal

### 1.2 Subject Scope
Handling postal addresses is a pervasive challenge in enterprise software: nearly every country structures its postal addresses in a unique and often incompatible way. 
This system addresses that problem by delivering a web-based Address Verification System with the following capabilities:

- **Dynamic Address Forms** — A web UI that renders country-specific address forms, adjusting fields, labels, validation rules, and constrained input controls (dropdowns, selects) based on the selected country.
- **Address Validation** — Client-side format validation followed by server-side verification that the address exists in the database.
- **Address Search** — The ability to search for an address within a specific country, or to search across multiple selected countries, by full or partial name or address.
- **HTTP API** — A RESTful API (callable via curl or Postman) that exposes all functionality for programmatic or third-party access, with documentation available alongside the API.
- **Performance** — Address searches must return results in under 75ms and the system must support at least 1,000 concurrent requests. The database is seeded with a large number of addresses distributed across supported countries proportionally by population.

The initial supported countries are the United States, Canada, and India, with the architecture designed to allow new countries to be added without modifying existing validation logic.

### 1.3 Definitions, Acronyms and Abbreviations

| Term | Definition |
|------|-----------|
| SDD | Software Design Description |
| API | Application Programming Interface |
| REST | Representational State Transfer |
| DFD | Data Flow Diagram |
| UI | User Interface |
| PIN | Postal Index Number (India's postal code format) |
| ISO 3166-1 | International standard for country codes (e.g., US, CA, IN) |
| NF | Non-Functional (requirement) |

### 1.4 References

| Reference | Description |
|-----------|-------------|
| **GitHub Repo:** [https://github.com/AJ199/CPSC-5200-02-Team4](https://github.com/AJ199/CPSC-5200-02-Team4) | Team source code repository |
| [Postal address formats by country](https://en.wikipedia.org/wiki/Address#Mailing_address_format_by_country) | Overview of country-specific address formats |
| IEEE 1016-2009 | Standard for Software Design Descriptions |

### 1.5 Document Overview
Section 2 contains the body of the design. It identifies stakeholder concerns (2.1), describes the selected architectural viewpoints — each with its supporting diagrams embedded inline (2.2), and provides reference material including the data model, API documentation, and UI wireframes (2.3). Section 3 contains appendices.

### 1.6 Requirements Clarifications
The following clarifications were provided by the course instructor in response to team questions during the project. These directly shaped design decisions documented in this SDD.

#### UI Structure — Three Features

1. **Address Entry Form** — A country-specific form where it is not possible to enter an incorrect address. All fields must be chosen from valid lists or immediately validated against valid choices. The user may not submit free-form invalid data. Validated on entry; the form does not wait until all fields are filled to report errors.
2. **Single-Country Search** — A search form that accepts full or partial name or address within a specified country. Incorrect or partial input is allowed; the system returns matching results or an empty result set.
3. **Multi-Country Search (note: same ui element as above with more than one country selected)** — A search form that accepts full or partial name or address across a user-specified list of countries (not necessarily all countries). Incorrect or partial input is allowed; the system must gracefully handle zero results, a small result set, or a very large result set.

#### Address Validation — Existence, Not Just Format
Validating an address means verifying it **exists** in the database, which also implies valid format. For the address entry form, the UI must prevent a user from entering anything invalid — all choices come from constrained lists or are immediately validated on entry. Address Line 2 (apartment, suite, unit) is **not** required to be validated against existence.

#### Performance Requirements
- All UI interactions where the user is waiting must complete in **≤ 400ms**.
- The 75ms target applies to cases where no network round-trip is required (e.g., client-side validation against already-loaded config). If a network round-trip is required, exceeding 75ms is acceptable, but latency should be minimized.
- A design goal is to **minimize the number of network round-trips** while still meeting functional requirements.

#### Dynamic Form Behavior
"Dynamically adjust" means form fields and labels change based on the selected country (e.g., "State" for US vs. "Province/Territory" for Canada vs. "State" for India). Selecting a country early in the flow is a natural way to drive subsequent valid choices for state/province, city, and postal code.

#### Data Storage — Names Required
The database must store both **name** and **address** data, since search must support full or partial name alongside full or partial address.

#### Database Seeding
The requirement to seed data on a per-capita basis was relaxed. The team must seed enough data to demonstrate all validation and multi-country search scenarios. The team may seed via the API or directly to the database. The number of addresses is at the team's discretion — sufficient to demonstrate a working system.

#### External APIs
External APIs (e.g., geocoding services) may be used as a **source of seed data**, but all runtime validation of user entries must be performed against data in the team's own database.

---

## 2. Design

### 2.1 Stakeholder Concerns

| Stakeholder | Design Concerns | Design Views That Address Them |
|-------------|----------------|-------------------------------|
| **End Users** | Can they enter a valid address without errors? Will the form guide them to valid choices? Will results come back quickly? | State dynamics (2.2.9), Algorithm (2.2.10), Wireframes (2.3), Performance requirements (1.6) |
| **Classmates / Peer Reviewers** | How do the layers interact? Where does validation live? How do you add a new country? Is the codebase maintainable? | Logical / class diagram (2.2.3), Composition (2.2.2), Dependency (2.2.4), Data model (2.3) |
| **Course Instructors** | Does the architecture satisfy the stated requirements? Are appropriate patterns applied and justified? Are design decisions documented with rationale? | All sections, especially Composition (2.2.2), Information (2.2.5), and Requirements Clarifications (1.6) |

### 2.2 Selected Viewpoints

The following viewpoints were selected to address the concerns identified in section 2.1. Each is described below and supported by concrete views in section 2.3.

#### 2.2.1 Context

The context diagram shows the system as a black box, identifying the external actors (end user, API consumer) and the services the system provides.

![][context_diagram]

#### 2.2.2 Composition

The system is composed of a React frontend, two FastAPI backend services, and a MySQL database. The following subsections describe the structure of the backend services and the architectural patterns that guided their design.

##### Two-Service Backend
The backend is split into two independent FastAPI applications: an **Address API** (`address.py`, port 8000) that handles address search, verification, and dropdown population, and a **Config API** (`config.py`, port 8001) that serves country-specific form configuration. They share the same MySQL database but run as separate processes (and in production, separate containers). This separation reflects their different call patterns: the Address API is called repeatedly as the user fills the form, while the Config API is called once per country selection. Each carries its own copy of the DAL code it needs.

##### Architecture Style and Patterns
- The **Client-Server Architecture** was used because our system has an inherent need to have a division of labor between the UI and data processing. The React Dynamic Frontend must run within a web browser to provide a highly adaptive user interface, while the centralized backend API server requires direct database access to handle heavy search queries and address lookup and formatting rules. This strict separation ensures the frontend remains lightweight, centralizes our data management for simplified security, and allows the server to efficiently support multiple different clients simultaneously.

- The **Layered Architecture** was used to ensure that responsibilities are cleanly separated between the UI, API routing controllers, Data Access Layer, and database. This is achieved by ensuring that only a specific layer talks to its next neighbors, e.g., UI should not directly write to the database but should interact with the API. This has ensured a very high level of modularity and separation of concerns.This has made our system much easier to maintain and test because we can modify any layer without breaking the functionality of others.

-  A **RESTful / Resource-Oriented API** was created to immediately address the project’s need to expose an interface that is accessible via traditional HTTP tools like curl or Postman. By providing access to our backend resources via traditional HTTP requests with predictable JSON responses, we ensure that the frontend UI, as well as any potential corporate consumers of our system, may interact with our system without becoming tightly coupled to it. Furthermore, since the REST architecture is naturally stateless, we are able to address the non-functional requirement of efficiently servicing up to 1,000 concurrent requests without the memory penalty of server-side session state.

- The **Facade Pattern** was implemented via our Data Access Layer (DAL) to simplify and centralize all complex database interactions. Rather than forcing each individual API controller to duplicate raw SQL queries, manage DB connections and query execution, and parse data, the DAL provides a single, high-level abstraction for the subsystem. This ensures that the main API controllers remain clean, straightforward, and loosely coupled from the intricacies of the storage layer, which drastically reduces code duplication and errors while making it easy to update database queries in a single place.

##### C4 Diagrams

![][c4_1]

![][c4_2]

![][c4_3]

#### 2.2.3 Logical
Describes static structure such as classes, interfaces, and their relationships. The class diagram below shows the two FastAPI applications, the Data Access Layer classes they depend on, and the database tables those classes query.

![][class_diagram]

**Key relationships:**
- `AddressAPI` depends on both `AddressDAL` (for all address queries) and `ConfigDAL` (to fetch country config when formatting a verified address).
- `ConfigAPI` depends solely on `ConfigDAL`.
- Both DAL classes delegate all database connectivity to the shared `get_connection()` factory in `db.py`.
- `ConfigDAL` queries only `address_field_config`; `AddressDAL` queries only `international_addresses`.

#### 2.2.4 Dependency
The system has a strict dependency boundary between frontend and backend: they share no code and communicate exclusively via HTTP/JSON.

**Backend dependencies** (`api/requirements.txt`):
| Package | Role |
|---------|------|
| `fastapi[standard]` | Web framework + Uvicorn ASGI server |
| `mysql-connector-python` | MySQL database driver |
| `python-dotenv` | Load environment variables from `.env` |

**Frontend dependencies** (`frontend/package.json`):
| Package | Role |
|---------|------|
| `react` / `react-dom` | UI rendering (v18) |
| `react-router-dom` | Client-side routing (v6) |
| `vite` | Dev server and production bundler |

**Runtime dependencies:**
- Two FastAPI processes (ports 8000 and 8001)
- MySQL server with the `address_verification` database
- A web browser (the only supported client)

#### 2.2.5 Information

This section documents key data design decisions: the street schema split, pagination strategy, and design patterns considered and rejected.

##### Level 1 Data Flow Diagram

![][dfd_diagram]

##### Street Number / Street Name Split

A key design decision was to store street number and street name as separate columns (`street_number` and `street_name`) rather than a single combined `address_line_1` field.

The original schema stored the full street address in one field (e.g., `"350 Queen St W"`). This created an unsolvable problem for the constrained-input form requirement: to populate a dropdown while the user is typing, the API would need to query partial matches against a combined field — but partial matching on `"350 Queen St W"` could match on the number, the name, or both, returning an unmanageably large and ambiguous result set. More critically, there is no clean way to enumerate all valid street addresses from a combined column as a finite dropdown list, which means the user could potentially type a value that looks plausible but doesn't exist — violating the core requirement that the form must prevent incorrect input entirely.

Splitting the field into two separate columns solves this directly:
- `GET /v1/streets` queries `SELECT DISTINCT street_name` for a given country, admin area, and city — a bounded, enumerable list that populates a dropdown cleanly.
- `GET /v1/streets/numbers` queries `SELECT DISTINCT street_number` for a given street — a small list (typically dozens of house numbers for one street) that populates a second dropdown.

Each selection is constrained to values that exist in the database, making it structurally impossible for the user to compose an address that doesn't exist. This is what satisfies the requirement that the address entry form prevents invalid input — not just format validation, but existence validation through constrained choices at every step.

##### Pagination Strategy

Offset/limit pagination was chosen over cursor-based (keyset) pagination for the `GET /v1/address` search endpoint.

**Offset/limit** works by accepting two integer parameters — `limit` (how many results to return) and `offset` (how many results to skip) — and translating them directly to a SQL `LIMIT`/`OFFSET` clause. The response includes `total` (total matching rows), `data` (the current page), `limit`, and `offset`, giving clients everything needed to calculate page count and navigate forward or backward.

**Cursor-based pagination** was considered but rejected. It uses an opaque token encoding the last seen row's ID, translating to `WHERE id > :last_id LIMIT n`. While it performs better at scale and avoids result-shifting when data changes, it does not support random page access and is meaningfully more complex to implement.

**Why offset/limit is the right fit here:**
- Address data is relatively static (infrequent writes), which eliminates the primary weakness of offset pagination — results shifting between pages mid-session.
- The system requires the UI to display page numbers and support jumping to arbitrary pages, which cursor-based pagination cannot support.
- The implementation complexity of cursor-based pagination is not justified given the data characteristics.

**Caching at the DAL (not implemented, but for future):** Because address data changes infrequently, the Data Access Layer (DAL) is the appropriate place to cache paginated results. The full set of filter parameters plus `limit` and `offset` could form the cache key. The `total` count (which requires a separate `COUNT(*)` query) is especially valuable to cache since it almost never changes. The API layer does not cache — it passes `limit` and `offset` directly to the DAL without transformation.

##### Rejected Design Patterns

The **State Pattern** was also considered for handling the form progress of the user, but it was rejected because our REST API is stateless, and the statefulness that would be introduced by storing server-side session state would undermine our capacity to efficiently handle the necessary 1,000 concurrent requests.

The **Observer Pattern** was also considered for handling the notification of the frontend about changes in metadata, but it was abandoned because our system is based solely on synchronous, client-initiated HTTP requests. A publish-subscribe system would unnecessarily complicate the backend without offering any benefit to our address validation and search functionality.

#### 2.2.6 Interface
The system exposes two RESTful HTTP interfaces, one per FastAPI service. All endpoints use GET with JSON responses. There are no POST, PUT, or DELETE operations — the database is read-only at runtime.

**Design decisions:**
- **GET-only:** All operations are safe and idempotent. Address data and configuration are never mutated through the API.
- **Two base URLs:** The Config API (port 8001) and Address API (port 8000) are deployed as separate processes. The frontend `api.js` module is configured with both base URLs and routes requests to the appropriate service.
- **CORS:** Each service is configured to accept browser requests only from the frontend's origin (default: `http://localhost:5173`). This is set via the `ALLOWED_ORIGIN` environment variable.

Full endpoint specifications are in the API Documentation section of 2.3.

#### 2.2.7 Structure
The system is structured as four layers with strict downward dependencies: the React frontend calls the two FastAPI services, which delegate all database access to the DAL, which issues SQL against MySQL. No layer skips a level. The C4 diagrams in section 2.2.2 visualize this at the system, container, and component levels.

#### 2.2.8 Interaction
All user interactions follow a synchronous request/response pattern: the user acts, the frontend makes one or more HTTP calls, the API queries the database, and the result is rendered. There are two primary interaction flows, each documented as a sequence diagram in section 2.3:

1. **Address Entry Form** — The user selects a country, which triggers a config fetch and cascading dropdown population (admin area → city → street → street number → postal code auto-resolution). Each step makes one API call; no step proceeds until the previous resolves.
2. **Multi-Country Search** — The user types a name or address query. The frontend waits 300ms after the user stops typing before issuing a search, to avoid sending a separate request for every keystroke. Results are paginated; selecting a result calls the verify endpoint to retrieve the formatted address.

##### Render Form — Part 1: Form Population

![][seq_form_population]

##### Render Form — Part 2: Validation and Submission

![][seq_form_submission]

##### Search Across Countries

![][seq_search]

#### 2.2.9 State dynamics

**Cascading dropdown resets:** When a user changes a field, all downstream fields are cleared and their option lists are reset. The form returns to the restricted state appropriate for that level — e.g., changing City clears street name, street number, and postal code, and hides those form sections until new selections are made.

#### 2.2.10 Algorithm

**Postal code auto-population:** Once a street number is selected, the frontend calls `GET /v1/address/verify` without a postal code. If the response resolves to a single unique postal code (either because exactly one record matches, or because all matching records share the same postal code), the postal code field is automatically filled in. If multiple distinct postal codes exist for that address, the field remains empty for the user to enter manually.

#### 2.2.11 Resources
No unusual resource constraints were identified. Address and configuration data are read-only at runtime, so the database requires no write capacity beyond the initial seed. Memory and CPU requirements are standard for a lightweight REST API serving read-only queries.

#### 2.2.12 Deployment
The two API services are deployed as separate Docker containers. This reflects their different call patterns: the Config API is called once per country selection and its data changes rarely, making it a candidate for aggressive caching and independent scaling; the Address API is called repeatedly as the user fills the form and on every search query. Separating them allows each to be scaled independently based on observed load.

Each container carries its own copy of the DAL code and connects directly to the shared MySQL database. `AddressAPI` uses both `AddressDAL` and `ConfigDAL` (the latter to format verified addresses); `ConfigAPI` uses only `ConfigDAL`. Duplicating `ConfigDAL` across containers is intentional — it avoids inter-service HTTP calls and keeps each container self-contained.

```
┌─────────────────────────────────────────────────┐
│  Browser (React frontend)                        │
│  Calls :8000 for address ops                     │
│  Calls :8001 for config/form rendering           │
└───────────────┬─────────────────┬───────────────┘
                │                 │
     ┌──────────▼──────┐ ┌────────▼──────────┐
     │  Address API    │ │   Config API      │
     │  Container      │ │   Container       │
     │  :8000          │ │   :8001           │
     │  AddressDAL     │ │   ConfigDAL       │
     │  ConfigDAL      │ │                   │
     └──────────┬──────┘ └────────┬──────────┘
                │                 │
                └────────┬────────┘
                         │
               ┌─────────▼─────────┐
               │  MySQL            │
               │  address_         │
               │  verification DB  │
               └───────────────────┘
```

**Environment configuration** (set per container via `.env` or container environment variables):

| Variable | Description | Default |
|----------|-------------|---------|
| `DB_HOST` | MySQL hostname | `localhost` |
| `DB_USER` | MySQL username | `user` |
| `DB_PASSWORD` | MySQL password | _(empty)_ |
| `DB_NAME` | Database name | `address_verification` |
| `ALLOWED_ORIGIN` | Browser origin allowed by CORS | `http://localhost:5173` |

**Development startup** (without containers):
1. Start MySQL and seed the database (`international_addresses.sql`, `address_format_config.sql`).
2. `fastapi dev address.py --port 8000`
3. `fastapi dev config.py --port 8001`
4. `npm run dev` from `frontend/`

#### 2.2.13 Concurrency
FastAPI runs on Uvicorn, an async ASGI server. Each service can be started with multiple worker processes (`--workers N`) to utilize multiple CPU cores, and each worker handles concurrent requests via async I/O.

The stateless REST design is the key enabler here: no session state is stored on the server, so any worker can handle any request without coordination. Scaling to 1,000 concurrent requests is achieved by adding workers or container replicas without any application-level changes.

The one concurrency consideration in the current code is that each DAL method opens and closes its own database connection per call (no connection pooling). Under very high load this could become a bottleneck at the MySQL connection limit. For this project's scale it is acceptable; a production deployment would add a connection pool (e.g., via `mysql-connector-python`'s pooling support or a proxy like ProxySQL).

#### 2.2.14 Behavioral
All system behavior is user-initiated. There are no background processes, scheduled jobs, push notifications, or server-sent events. Every interaction follows a synchronous request/response cycle: the user acts, the frontend issues an HTTP request, the API responds, and the UI updates.

### 2.3 Design Views

This section contains reference material: the data model, API documentation, and UI wireframes.

---

#### Data Model

##### international_addresses

```sql
CREATE TABLE international_addresses (
    address_id          INT          AUTO_INCREMENT PRIMARY KEY,

    -- Person's name linked to this address (letters, spaces, hyphens, apostrophes, commas, periods)
    name                VARCHAR(100) NOT NULL,
    CONSTRAINT chk_name_alpha CHECK (name REGEXP '^[A-Za-z ,.''-]+$'),

    -- Street-level fields split for dropdown UX support
    street_number       VARCHAR(20),           -- house/building number e.g. "1100", "44"
    street_name         VARCHAR(255) NOT NULL, -- street line e.g. "12th Ave", "Marine Drive"

    -- Unit / Locality
    -- US/CA: apt, suite, unit, floor  |  IN: locality, area, landmark
    address_line2       VARCHAR(255),

    -- Colony / District / Extra overflow
    -- US/CA: rare overflow line       |  IN: colony or district
    address_line3       VARCHAR(255),

    city                VARCHAR(100) NOT NULL,
    administrative_area VARCHAR(100),
    postal_code         VARCHAR(20),
    country_code        CHAR(2)      NOT NULL,

    created_at          TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for <75 ms search performance
CREATE INDEX idx_country     ON international_addresses (country_code);
CREATE INDEX idx_city        ON international_addresses (city);
CREATE INDEX idx_postal      ON international_addresses (postal_code);
CREATE INDEX idx_admin       ON international_addresses (administrative_area);
CREATE INDEX idx_name        ON international_addresses (name);
CREATE INDEX idx_street_name ON international_addresses (street_name);

-- Full-text index for partial name / address search
CREATE FULLTEXT INDEX idx_ft
    ON international_addresses (name, street_number, street_name, address_line2, address_line3, city, administrative_area);
```

##### address_config

The `address_config` schema maps generic fields in `international_addresses` to country-specific form rendering: labels, ordering, input types, validation, and dropdown options.

**Client workflow:**
1. User selects a country from our supported countries to render a form
2. SQL query: `SELECT * FROM address_field_config WHERE country_code = ? ORDER BY display_order`
3. For fields with `input_type = 'select'`: `SELECT * FROM valid_administrative_areas WHERE country_code = ? AND generic_field_name = ? ORDER BY display_order`
4. Client-side: Render form, applying `validation_pattern` as a regex on the client

###### Table: address_field_config

One row per generic field per country. Drives form rendering and validation.

```sql
CREATE TABLE address_field_config (
    config_id           INT AUTO_INCREMENT PRIMARY KEY,
    country_code        CHAR(2) NOT NULL,
    generic_field_name  VARCHAR(50) NOT NULL,   -- column name in international_addresses
    display_label       VARCHAR(100) NOT NULL,  -- user-facing label, e.g. "ZIP Code"
    display_order       INT NOT NULL,           -- render order on the form
    is_required         BOOLEAN NOT NULL DEFAULT FALSE,
    input_type          VARCHAR(20) NOT NULL DEFAULT 'text', -- text | select | textarea
    placeholder         VARCHAR(255),
    validation_pattern  VARCHAR(500),           -- regex for client-side validation
    validation_message  VARCHAR(255),           -- error shown when pattern fails
    max_length          INT,

    UNIQUE KEY uq_country_field (country_code, generic_field_name)
);
```


###### Seed Data: United States (US)

```sql
INSERT INTO address_field_config
    (country_code, generic_field_name, display_label, display_order, is_required, input_type, placeholder, validation_pattern, validation_message, max_length)
VALUES
    ('US', 'street_number',      'Street Number',     1, FALSE, 'text',   '123',         NULL,                 NULL,                                          20),
    ('US', 'street_name',        'Street Name',       2, TRUE,  'text',   'Main St',     NULL,                 NULL,                                          255),
    ('US', 'address_line2',      'Apt / Suite / Unit',3, FALSE, 'text',   'Apt 4B',      NULL,                 NULL,                                          255),
    ('US', 'city',               'City',              3, TRUE,  'text',   'Seattle',     NULL,                 NULL,                                          100),
    ('US', 'administrative_area','State',             4, TRUE,  'select', NULL,          NULL,                 'Please select a state',                       NULL),
    ('US', 'postal_code',        'ZIP Code',          5, TRUE,  'text',   '98101',       '^\\d{5}(-\\d{4})?$','Enter a valid ZIP (e.g. 98101 or 98101-1234)', 10);



###### Seed Data: Canada (CA)

```sql
INSERT INTO address_field_config
    (country_code, generic_field_name, display_label, display_order, is_required, input_type, placeholder, validation_pattern, validation_message, max_length)
VALUES
    ('CA', 'street_number',      'Street Number',        1, FALSE, 'text',   '123',           NULL,                                       NULL,                                             20),
    ('CA', 'street_name',        'Street Name',          2, TRUE,  'text',   'Maple Ave',     NULL,                                       NULL,                                             255),
    ('CA', 'address_line2',      'Apt / Suite / Unit',   3, FALSE, 'text',   'Unit 5',        NULL,                                       NULL,                                             255),
    ('CA', 'city',               'City',                 3, TRUE,  'text',   'Toronto',       NULL,                                       NULL,                                             100),
    ('CA', 'administrative_area','Province / Territory', 4, TRUE,  'select', NULL,            NULL,                                       'Please select a province or territory',          NULL),
    ('CA', 'postal_code',        'Postal Code',          5, TRUE,  'text',   'K1A 0B1',       '^[A-Za-z]\\d[A-Za-z]\\s?\\d[A-Za-z]\\d$','Enter a valid postal code (e.g. K1A 0B1)',       7);




###### Seed Data: India (IN)

```sql
INSERT INTO address_field_config
    (country_code, generic_field_name, display_label, display_order, is_required, input_type, placeholder, validation_pattern, validation_message, max_length)
VALUES
    ('IN', 'street_number',      'House / Bldg No', 1, FALSE, 'text',   '44',                          NULL,        NULL,                                              20),
    ('IN', 'street_name',        'Street Name',     2, TRUE,  'text',   'Marine Drive',                NULL,        NULL,                                              255),
    ('IN', 'address_line2',      'Locality / Area', 3, FALSE, 'text',   'Near City Mall, Sector 5',    NULL,        NULL,                                              255),
    ('IN', 'address_line3',      'Colony / District',4,FALSE, 'text',   'MIDC Colony',                 NULL,        NULL,                                              255),
    ('IN', 'city',               'City / Town',     3, TRUE,  'text',   'Mumbai',                      NULL,        NULL,                                              100),
    ('IN', 'administrative_area','State',           4, TRUE,  'select', NULL,                          NULL,        'Please select a state or union territory',        NULL),
    ('IN', 'postal_code',        'PIN Code',        5, TRUE,  'text',   '400001',                      '^\\d{6}$',  'Enter a valid 6-digit PIN code',                  6);


```

---

#### API Documentation

##### 1. Get Country Configuration

```
GET /v1/config/{countryCode}
```

**Description:** Returns the address format configuration for a specific country. This enables the UI to dynamically render the correct address form. Served by the Config API on port 8001.

**Example Request:**

```
GET /v1/config/US
```

**Response — 200 OK:**

```json
{
  "country": "USA",
  "fields": [
    {
      "generic_field_name": "street_number",
      "display_label": "Street Number",
      "display_order": 1,
      "is_required": false,
      "input_type": "text",
      "placeholder": "123",
      "validation_pattern": null,
      "validation_message": null,
      "max_length": 20
    },
    {
      "generic_field_name": "street_name",
      "display_label": "Street Name",
      "display_order": 2,
      "is_required": true,
      "input_type": "text",
      "placeholder": "Main St",
      "validation_pattern": null,
      "validation_message": null,
      "max_length": 255
    },
    {
      "generic_field_name": "address_line2",
      "display_label": "Apt / Suite / Unit",
      "display_order": 3,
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
      "display_label": "ZIP Code",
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

**Error Responses:**

| Status | Meaning |
|--------|---------|
| 404 | Country configuration not found |
| 400 | Invalid country code |

---

##### 2. List Countries

```
GET /v1/countries
```

**Description:** Returns all country codes present in the database. Used by the UI to populate the country selector. Served by the Address API on port 8000.

**Example Request:**

```
GET /v1/countries
```

**Response — 200 OK:**

```json
{
  "countries": ["CA", "IN", "US"]
}
```

---

##### 3. List Administrative Areas

```
GET /v1/countries/{country}/admin_areas
```

**Description:** Returns all distinct administrative areas (states, provinces, territories) for the given country code.

**Example Request:**

```
GET /v1/countries/US/admin_areas
```

**Response — 200 OK:**

```json
{
  "admin_areas": ["CA", "WA"]
}
```

---

##### 4. List Cities

```
GET /v1/admin_areas/{admin_area}/cities
```

**Description:** Returns all distinct cities for the given administrative area.

**Example Request:**

```
GET /v1/admin_areas/WA/cities
```

**Response — 200 OK:**

```json
{
  "cities": ["Bellevue", "Seattle", "Tacoma"]
}
```

---

##### 5. List Street Names

```
GET /v1/streets?country={country}&admin_area={admin_area}&city={city}
```

**Description:** Returns all distinct street names for the given country, administrative area, and city. Used to populate the street name dropdown after a city is selected.

**Query Parameters:**

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `country` | string | Yes | ISO 3166-1 alpha-2 country code |
| `admin_area` | string | Yes | Administrative area name |
| `city` | string | Yes | City name |

**Example Request:**

```
GET /v1/streets?country=US&admin_area=WA&city=Seattle
```

**Response — 200 OK:**

```json
{
  "streets": ["12th Ave", "Boren Ave N", "Pike St"]
}
```

---

##### 6. List Street Numbers

```
GET /v1/streets/numbers?country={country}&admin_area={admin_area}&city={city}&street_name={street_name}
```

**Description:** Returns all distinct street numbers (house/building numbers) for the given street. Used to populate the street number dropdown after a street name is selected.

**Query Parameters:**

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `country` | string | Yes | ISO 3166-1 alpha-2 country code |
| `admin_area` | string | Yes | Administrative area name |
| `city` | string | Yes | City name |
| `street_name` | string | Yes | Street name |

**Example Request:**

```
GET /v1/streets/numbers?country=US&admin_area=WA&city=Seattle&street_name=12th+Ave
```

**Response — 200 OK:**

```json
{
  "street_numbers": ["1100", "1200", "901"]
}
```

---

##### 8. Search Addresses

```
GET /v1/address
```

**Description:** Searches addresses using flexible query parameters. Supports country-specific and cross-country lookup.

###### Example Requests

**Search by country:**
```
GET /v1/address?country=US
```

**Search by name + country:**
```
GET /v1/address?country=US&name=John
```

**Cross-country search:**
```
GET /v1/address?postal_code=98101
```

**Query Parameters:**

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `name` | string | No | Prefix match against the `name` column only (e.g. `Ja` matches "James", "Jane") |
| `address` | string | No | Partial address text — FULLTEXT matched across street, city, and administrative area |
| `countries` | string | No | Comma-separated ISO country codes to restrict results (e.g. `US,CA,IN`) |
| `country` | string | No | Exact ISO country code filter |
| `admin_area` | string | No | Exact administrative area name filter |
| `city` | string | No | Exact city name filter |
| `postal_code` | string | No | Exact postal / ZIP / PIN code filter |
| `limit` | integer | No | Results per page. Default: `25`. Max: `100`. |
| `offset` | integer | No | Results to skip for pagination. Default: `0`. |

**Response — 200 OK:**

```json
{
  "data": [
    {
      "address_id": 1,
      "name": "John Doe",
      "street_number": "123",
      "street_name": "Main St",
      "address_line2": null,
      "address_line3": null,
      "city": "Seattle",
      "administrative_area": "WA",
      "postal_code": "98101",
      "country_code": "US"
    }
  ],
  "total": 142,
  "limit": 25,
  "offset": 0
}
```

The `total` field is the count of all matching rows regardless of pagination. Clients can use `total`, `limit`, and `offset` to calculate navigation:

```
total_pages = ceil(total / limit)
has_next    = offset + limit < total
next_offset = offset + limit
```

**Error Responses:**

| Status | Meaning |
|--------|---------|
| 400 | No search parameters provided |
| 404 | No matching addresses |
| 422 | Invalid pagination parameters (e.g. limit > 100) |
| 500 | Internal server error |

---

##### 9. Verify Address

```
GET /v1/address/verify
```

**Description:** Verifies that a complete address exists exactly once in the database, and returns it formatted according to the country's postal conventions. Intended for programmatic verification and third-party API consumers. `postal_code` is optional — omitting it enables the frontend to auto-resolve the postal code once a street number is selected.

**Query Parameters:**

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `country` | string | Yes | ISO 3166-1 alpha-2 country code (e.g. `US`) |
| `admin_area` | string | Yes | State, province, or territory name |
| `city` | string | Yes | City name |
| `street_number` | string | Yes | House / building number |
| `street_name` | string | Yes | Street name |
| `postal_code` | string | No | Postal / ZIP / PIN code — omit to auto-resolve |

**Response — 200 OK (verified):**

```json
{
  "status": "verified",
  "address": {
    "address_id": 42,
    "name": "Jane Smith",
    "street_number": "350",
    "street_name": "Queen St W",
    "address_line2": null,
    "address_line3": null,
    "city": "Toronto",
    "administrative_area": "ON",
    "postal_code": "M5V 3A4",
    "country_code": "CA"
  },
  "formatted_address": "350 Queen St W\nToronto ON  M5V 3A4\nCanada"
}
```

**Response — 200 OK (unverified, no match):**

```json
{
  "status": "unverified",
  "count": 0
}
```

**Response — 200 OK (unverified, multiple matches sharing one postal code):**

```json
{
  "status": "unverified",
  "count": 3,
  "postal_code": "98101"
}
```

When all matching records share the same postal code, it is included so the frontend can auto-populate the field without requiring the user to know it.

**Error Responses:**

| Status | Meaning |
|--------|---------|
| 400 | Missing required parameters |
| 500 | Internal server error |

---

#### UI Wireframes

##### Feature: Verify Address Entered is Valid for a Specific Country

**User Stories:**
- "As a user, I want to select a country from the drop down list and see a country-specific form rendered with the appropriate address fields."
- "As a user, if I enter an address incorrectly in the address validation form, I want to know why it is incorrect and how to fix it."

**Requirements:**
- UI validates form fields of country-specific form based on country-specific validations
- If the entry passes all UI form validations, the API validates that the address actually exists in our database
- The goal is that the user can't enter an incorrect address for the validation form
- UI alerts that the user has entered the address correctly and why

![][wireframe_1]
![][wireframe_2]
![][wireframe_3]
![][wireframe_4]
![][wireframe_5]
![][wireframe_6]
![][wireframe_7]
![][wireframe_8]

---

##### Feature: Search for an Address Across All Supported Countries

**User Story:**
- "As a user, I want to be able to search for a given address across different countries by entering a partial name or address."

**Requirements:**
- UI allows user to enter text in an open field without selecting a specific country
- API returns closest related addresses based on a search across all supported countries
- Results within 75 ms *(non-functional requirement)*

**Privacy Note — Name Display in Search Results:**
When searching by address (partial street, city, etc.), names associated with matching records are **not displayed** in the result list. Names are only shown when the user explicitly searches by name. This is a deliberate privacy measure: surfacing personal names in response to a location-based query could expose resident identity information to users who did not specifically seek it.

![][wireframe_9]

![][wireframe_10]

![][wireframe_11]

![][wireframe_12]

![][wireframe_13]

![][wireframe_14]

![][wireframe_15]

![][wireframe_16]

---

##### Feature: Search for an Address Across Specific Countries

**User Story:**
- "As a user, I want to be able to search for a given address in a specific country by entering a partial name or address."

**Requirements:**
- UI allows user to enter text in an open field and select one or more specific countries
- API returns closest related addresses based on a search across selected countries
- Results within 75 ms *(non-functional requirement)*

![][wireframe_17]

![][wireframe_18]

![][wireframe_19]

![][wireframe_20]

![][wireframe_21]

![][wireframe_22]

![][wireframe_23]

![][wireframe_24]

---

## 3. Appendixes

[class_diagram]: png/class_diagram.png
[context_diagram]: png/context_diagram.png
[dfd_diagram]: png/dfd_diagram.png
[seq_search]: png/MultiCountryCrossSearch.png
[seq_form_population]: png/AddressFormPopulation.png
[seq_form_submission]: png/AddressFormSubmission.png
[c4_1]: png/c4_1.png
[c4_2]: png/c4_2.png
[c4_3]: png/c4_3.png
[wireframe_1]: png/wireframe_1.png
[wireframe_2]: png/wireframe_2.png
[wireframe_3]: png/wireframe_3.png
[wireframe_4]: png/wireframe_4.png
[wireframe_5]: png/wireframe_5.png
[wireframe_6]: png/wireframe_6.png
[wireframe_7]: png/wireframe_7.png
[wireframe_8]: png/wireframe_8.png
[wireframe_9]: png/wireframe_9.png
[wireframe_10]: png/wireframe_10.png
[wireframe_11]: png/wireframe_11.png
[wireframe_12]: png/wireframe_12.png
[wireframe_13]: png/wireframe_13.png
[wireframe_14]: png/wireframe_14.png
[wireframe_15]: png/wireframe_15.png
[wireframe_16]: png/wireframe_16.png
[wireframe_17]: png/wireframe_17.png
[wireframe_18]: png/wireframe_18.png
[wireframe_19]: png/wireframe_19.png
[wireframe_20]: png/wireframe_20.png
[wireframe_21]: png/wireframe_21.png
[wireframe_22]: png/wireframe_22.png
[wireframe_23]: png/wireframe_23.png
[wireframe_24]: png/wireframe_24.png
