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
    * 2.2.6 [Patterns](#226-patterns)
    * 2.2.7 [Interface](#227-interface)
    * 2.2.8 [Structure](#228-structure)
    * 2.2.9 [Interaction](#229-interaction)
    * 2.2.10 [State dynamics](#2210-state-dynamics)
    * 2.2.11 [Algorithm](#2211-algorithm)
    * 2.2.12 [Resources](#2212-resources)
    * 2.2.13 [Physical](#2213-physical)
    * 2.2.14 [Deployment](#2214-deployment)
    * 2.2.15 [Concurrency](#2215-concurrency)
    * 2.2.16 [Behavioral](#2216-behavioral)
  * 2.3 [Design Views](#23-design-views)
* 3 [Appendixes](#3-appendixes)

## Revision History
| Name | Date    | Reason For Changes  | Version   |
| ---- | ------- | ------------------- | --------- |
| Lynn | 3.13.26 | Combining prev work into new document |  |
|      |         |                     |           |
|      |         |                     |           |

## 1. Introduction

### 1.1 Document Purpose
This Software Design Description (SDD) describes the architecture and design decisions for the Address Verification System, developed as a team project for CPSC 5200 Software Architecture and Design (26WQ) at Seattle University. It is intended for the development team, course instructors, and anyone who needs to understand, evaluate, or maintain the system.

**Team Members:** Sritha Krishna, Yashashree Bedmutha, Lynn Trickey, Anurag Jindal

### 1.2 Subject Scope
Handling postal addresses is a pervasive challenge in enterprise software: nearly every country structures its postal addresses in a unique and often incompatible way. This system addresses that problem by delivering a web-based Address Verification System with the following capabilities:

- **Dynamic Address Forms** — A web UI that renders country-specific address forms, adjusting fields, labels, validation rules, and constrained input controls (dropdowns, selects) based on the selected country.
- **Address Validation** — Client-side format validation followed by server-side verification that the address exists in the database.
- **Address Search** — The ability to search for an address within a specific country, or to search across all supported countries, by full or partial name or address.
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
Section 2 contains the body of the design. It identifies stakeholder concerns (2.1), describes the selected architectural viewpoints including composition, patterns, and interface (2.2), and provides the concrete design views — diagrams, data model, API documentation, and UI wireframes (2.3). Section 3 contains appendices.

### 1.6 Requirements Clarifications
The following clarifications were provided by the course instructor in response to team questions during the project. These directly shaped design decisions documented in this SDD.

#### UI Structure — Three Distinct Features
The system implements three separate UI elements, each with distinct behavior:

1. **Address Entry Form** — A country-specific form where it is not possible to enter an incorrect address. All fields must be chosen from valid lists or immediately validated against valid choices. The user may not submit free-form invalid data. Validated on entry; the form does not wait until all fields are filled to report errors.
2. **Single-Country Search** — A search form that accepts full or partial name or address within a specified country. Incorrect or partial input is allowed; the system returns matching results or an empty result set.
3. **Multi-Country Search** — A search form that accepts full or partial name or address across a user-specified list of countries (not necessarily all countries). Incorrect or partial input is allowed; the system must gracefully handle zero results, a small result set, or a very large result set.

#### Address Validation — Existence, Not Just Format
Validating an address means verifying it **exists** in the database, which also implies valid format. For the address entry form, the UI must prevent a user from entering anything invalid — all choices come from constrained lists or are immediately validated on entry. Address Line 2 (apartment, suite, unit) is **not** required to be validated against existence.

#### Performance Requirements
- All UI interactions where the user is waiting must complete in **≤ 400ms**.
- The 75ms target applies to cases where no network round-trip is required (e.g., client-side validation against already-loaded config). If a network round-trip is required, exceeding 75ms is acceptable, but latency should be minimized.
- A design goal is to **minimize the number of network round-trips** while still meeting functional requirements.

#### Dynamic Form Behavior
"Dynamically adjust" means form fields and labels change based on the selected country (e.g., "State" for US vs. "Province/Territory" for Canada vs. "State" for India). Selecting a country early in the flow is a natural way to drive subsequent valid choices for state/province, city, and postal code.

**Cascading dropdown resets:** When a user changes a field, all downstream fields are cleared and their option lists are reset. The form returns to the restricted state appropriate for that level — e.g., changing City clears street name, street number, and postal code, and hides those form sections until new selections are made.

**Postal code auto-population:** Once a street number is selected, the frontend calls `GET /v1/address/verify` without a postal code. If the response resolves to a single unique postal code (either because exactly one record matches, or because all matching records share the same postal code), the postal code field is automatically filled in. If multiple distinct postal codes exist for that address, the field remains empty for the user to enter manually.

#### Data Storage — Names Required
The database must store both **name** and **address** data, since search must support full or partial name alongside full or partial address.

#### Database Seeding
The requirement to seed data on a per-capita basis was relaxed. The team must seed enough data to demonstrate all validation and multi-country search scenarios. The team may seed via the API or directly to the database. The number of addresses is at the team's discretion — sufficient to demonstrate a working system.

#### External APIs
External APIs (e.g., geocoding services) may be used as a **source of seed data**, but all runtime validation of user entries must be performed against data in the team's own database.

---

## 2. Design
> This section is the body of the SDD and should detail the nature and approach of the design.

### 2.1 Stakeholder Concerns
> Identify the different type of stakeholders to whom the SDD will be of interest and their concerns on the design subject. For example, on a prescriptive design, software developers are one of the main stakeholders and their concerns could be functionality and software interoperability, whereas operators may be more concerned with configurability and deployment options.

> Usual design stakeholders include users, developers, operators, software designers, system integrators, maintainers, acquirers, and project managers. Design concerns are usually aligned with functional or non-functional properties like functionality, reliability, performance, or maintainability. Concerns can also be more specific or abstract like the feasibility of constructing and deploying the system, or e potential risks and impacts of the system to its stakeholders throughout its life cycle.

> The specific stakeholders entries should:
* Be identifiable.
* State their design concerns.
* Reference the design views that address such concerns.

### 2.2 Selected Viewpoints
> Identify and describe the viewpoints that were selected in order to address the stakeholders' concern identified in section 2.1. A viewpoint defines the perspective from which a design view is taken. Each selected viewpoint should state what concerns it addresses and identify the visualization language(s) it uses to do so.

> For example in order to address interoperability concerns an SDD author may choose to utilize an Interface viewpoint. The author must then also choose which visualization languages are appropriate for that viewpoint and the design subject, some options may be UML Component diagrams, Interface Definition Language (IDL), or OpenAPI specification.

> See IEEE 1016-1998

#### 2.2.1 Context
Helps describe the design subject as a black box. It can depict the subject in terms of offered services, actors, system boundaries, and design subject's scope. Example visualization languages include UML use case diagram.

![][context_diagram]

#### 2.2.2 Composition
Describes the way the design subject is (recursively) structured into constituent subsystems and (pluggable) components, buy vs. build, reuse of components. Can be broken down into Logical and Physical composition viewpoints. Example visualization languages include UML package diagram, UML component diagram, UML deployment diagram.

##### Architecture Style

For the general architectural style of our system, we have chosen to implement the **Client-Server Architecture**. This architectural style can be defined by a two-level topology in which the client applications send requests and the server, centralizing all operations, performs the requested actions.

We have chosen this architectural style because it clearly defines a division of labor between our React Dynamic Frontend, which is solely responsible for providing an extremely adaptive user interface, and our backend API server, which is solely responsible for all complex business logic, format validation, and data retrieval. This division of labor is precisely what we need to perfectly meet our requirement of providing a RESTful API. Moreover, by centralizing all our data management and validation rules on the server, we have made system maintenance and security extremely easy, and it is also very easy for us to support multiple different clients at the same time (such as web browsers or external corporate consumers paying for API access).

#### 2.2.3 Logical
Describes static structure such as classes, interfaces, and their relationships. Example visualization languages include UML class diagram, and UML object diagram.

#### 2.2.4 Dependency
Interconnection, sharing, and parameterization

#### 2.2.5 Information
<!-- TODO -->

#### 2.2.6 Patterns

##### Strategy Pattern

The **Strategy Design Pattern** defines a set of algorithms, puts each one in its own object and allows them to be used interchangeably, which allows the algorithm to change independently from the object(s) that use it.

We decided to implement this pattern because our system requires enforcement of business rules that validate the storage of only valid, country-specific addresses. Given the tremendous number of unique address formats and validation rules (i.e., a 5-digit ZIP Code in the United States vs. a 6-digit PIN in India), keeping track of all of these rules in a single validation method would be unmanageable. The Validation Component uses the Strategy Design Pattern to simply read the incoming country code and dynamically delegate the validation process to the appropriate strategy class (e.g., `USValidationStrategy` or `IndiaValidationStrategy`). Using this pattern makes the system very modular and flexible and allows for new countries to be supported in the future without modification of any of the existing validation logic.

##### Factory Method Pattern

The **Factory Method Pattern** provides an interface for creating objects but gives the subclasses the choice of how to build them. The Factory Method pattern is used to develop a web app that automatically adjusts to different country-specific requirements.

The React application uses the backend service as a source of address format rules in a JSON format. When the Configuration API component on our Backend API Server receives a `GET /config/{countryName}` request from the client, it is expected to respond with the specific JSON object that contains the required fields and validation rules for that country. The Factory Method will exist entirely within the Configuration API component, and it will instantiate and return the appropriate configuration object based on the incoming country code. This allows the creation logic to be decoupled from the primary routing controllers, while still creating a cleanly formatted JSON structure for the front end to create the dynamic render of the appropriate form fields.

##### Template Method Pattern

The **Template Method Pattern** defines the skeleton of an algorithm as a series of steps (the overall "algorithmic flow") without changing either the structure or the individual steps of the algorithm.

The main reason for using the Template Method is that the user stories for the system specify a specific way to verify an address: First, the system will verify that the user has entered a valid address format according to the country-specific rules, and then verify that the address actually exists in the database. The Template Method will allow us to build the high-level structure of the Address Validation Algorithm (e.g., Step 1: fetch rules, Step 2: compare format, Step 3: query DB, Step 4: return status) and then let the country-specific subclasses define the details of how to implement those steps, providing a standard way of validating addresses in all countries while still supporting the differences between how countries handle this with their own rules.

##### Facade Pattern

The **Facade Pattern** offers a single, high-level interface to multiple interfaces in a subsystem, thus making the subsystem simpler to use by introducing a high-level abstraction.

We used the Facade design pattern because our system's component design has the Backend API Server depending on three separate controllers: the Configuration API, the Search API, and the Validation Component. In order for the system to successfully handle these requests (e.g., searching over multiple countries or checking if a particular address exists), it must interact extensively with the underlying Relational Database. Rather than having each separate API controller handle complex subsystem operations such as raw SQL query generation, connection pooling, and data parsing, we chose to implement a **Data Access Layer** as a structural Facade. When an API component wants to retrieve or validate data, it simply calls a high-level method on this Data Access Layer. This Facade then handles all the complex database interactions in the background, ensuring that our main API controllers are straightforward and loosely coupled from the complexities of the data storage layer.

##### Decorator Pattern

The **Decorator Pattern** enables the dynamic attachment of new functionality to an object, offering a flexible solution to subclassing for adding functionality.

We chose to implement this design pattern based on our system requirements: the Search Service must provide users with the ability to search through highly variable combinations of inputs, namely supporting searches through full or partial name, full or partial address. Constructing static database queries to handle every possible combination of these search parameters would yield complex and convoluted code. The Decorator Pattern at runtime is going to be used to dynamically create and modify search queries. The base object will be the search query for the address requested via the `GET /address` request. The system will use the user's input, determine which of the input parameters correspond to filters (name, street, country), and generate a new search query by appending Decorators corresponding to the filters associated with their request. As a result, the Decorators will ensure that the correct search query is efficiently created in order to facilitate fast and accurate retrieval of data from multiple countries.

##### Pagination Strategy

Offset/limit pagination was chosen over cursor-based (keyset) pagination for the `GET /v1/address` search endpoint.

**Offset/limit** works by accepting two integer parameters — `limit` (how many results to return) and `offset` (how many results to skip) — and translating them directly to a SQL `LIMIT`/`OFFSET` clause. The response includes `total` (total matching rows), `data` (the current page), `limit`, and `offset`, giving clients everything needed to calculate page count and navigate forward or backward.

**Cursor-based pagination** was considered but rejected. It uses an opaque token encoding the last seen row's ID, translating to `WHERE id > :last_id LIMIT n`. While it performs better at scale and avoids result-shifting when data changes, it does not support random page access and is meaningfully more complex to implement.

**Why offset/limit is the right fit here:**
- Address data is relatively static (infrequent writes), which eliminates the primary weakness of offset pagination — results shifting between pages mid-session.
- The system requires the UI to display page numbers and support jumping to arbitrary pages, which cursor-based pagination cannot support.
- The implementation complexity of cursor-based pagination is not justified given the data characteristics.

**Caching at the DAL:** Because address data changes infrequently, the Data Access Layer (DAL) is the appropriate place to cache paginated results. The full set of filter parameters plus `limit` and `offset` forms the cache key. The `total` count (which requires a separate `COUNT(*)` query) is especially valuable to cache since it almost never changes. The API layer does not cache — it passes `limit` and `offset` directly to the DAL without transformation.

##### Rejected Design Patterns

The **State Pattern** was also considered for handling the form progress of the user, but it was rejected because our REST API is stateless, and the statefulness that would be introduced by storing server-side session state would undermine our capacity to efficiently handle the necessary 1,000 concurrent requests.

The **Observer Pattern** was also considered for handling the notification of the frontend about changes in metadata, but it was abandoned because our system is based solely on synchronous, client-initiated HTTP requests. A publish-subscribe system would unnecessarily complicate the backend without offering any benefit to our address validation and search functionality.

#### 2.2.7 Interface
<!-- TODO -->

#### 2.2.8 Structure
<!-- TODO -->

#### 2.2.9 Interaction
<!-- TODO -->

#### 2.2.10 State dynamics
<!-- TODO -->

#### 2.2.11 Algorithm
<!-- TODO -->

#### 2.2.12 Resources
<!-- TODO -->

#### 2.2.13 Physical
<!-- TODO -->

#### 2.2.14 Deployment
<!-- TODO -->

#### 2.2.15 Concurrency
<!-- TODO -->

#### 2.2.16 Behavioral
<!-- TODO -->

### 2.3 Design Views
> This sub-section, depending on the nature of the design activity, should contain enough information to implement the product (prescriptive architecture) or enough information for others to understand how to maintain or adapt the existing product (descriptive architecture).

> The specific views should:
* Be uniquely identifiable
* Identify the viewpoint of which it is an instance
* Provide the view representation according to the viewpoint languages
* Record the relevant design decisions made as they relate to the presented view's elements, see IEEE 42010:2011 5.8.2

---


#### Level 1 DFD Diagram

![][dfd_diagram]

---

#### Sequence Diagrams

##### Search Across Countries

![][seq_search]

##### Render Form and Verify Country Specific Address

![][seq_form]

---

#### C4 Diagrams

![][c4_1]

![][c4_2]

![][c4_3]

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
GET /config/{countryName}
```

**Description:** Returns the address format configuration for a specific country. This enables the UI to dynamically render the correct address form.

**Example Request:**

```
GET /api/v1/config/USA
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
| 400 | Invalid country name |

---

##### 2. Search Addresses

```
GET /address
```

**Description:** Searches addresses using flexible query parameters. Supports country-specific and cross-country lookup.

###### Example Requests

**Search by country:**
```
GET /api/v1/address?country=USA
```

**Search by name + country:**
```
GET /api/v1/address?country=USA&name=John
```

**Cross-country search:**
```
GET /api/v1/address?postalCode=98101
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

##### 3. Verify Address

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

[context_diagram]: context_diagram.png
[dfd_diagram]: dfd_diagram.png
[seq_search]: MultiCountryCrossSearch.png
[seq_form]: AddressFormInteractions.png
[c4_1]: c4_1.png
[c4_2]: c4_2.png
[c4_3]: c4_3.png
[wireframe_1]: wireframe_1.png
[wireframe_2]: wireframe_2.png
[wireframe_3]: wireframe_3.png
[wireframe_4]: wireframe_4.png
[wireframe_5]: wireframe_5.png
[wireframe_6]: wireframe_6.png
[wireframe_7]: wireframe_7.png
[wireframe_8]: wireframe_8.png
[wireframe_9]: wireframe_9.png
[wireframe_10]: wireframe_10.png
[wireframe_11]: wireframe_11.png
[wireframe_12]: wireframe_12.png
[wireframe_13]: wireframe_13.png
[wireframe_14]: wireframe_14.png
[wireframe_15]: wireframe_15.png
[wireframe_16]: wireframe_16.png
[wireframe_17]: wireframe_17.png
[wireframe_18]: wireframe_18.png
[wireframe_19]: wireframe_19.png
[wireframe_20]: wireframe_20.png
[wireframe_21]: wireframe_21.png
[wireframe_22]: wireframe_22.png
[wireframe_23]: wireframe_23.png
[wireframe_24]: wireframe_24.png
