# TP2 - Team Project Design Document

**Team 4:** Sritha Krishna, Yashashree Bedmutha, Lynn Trickey, Anurag Jindal
**Date:** 2/23/2026
**Course:** CPSC 5200-02 26WQ

**GitHub Repo:** [https://github.com/AJ199/CPSC-5200-02-Team4](https://github.com/AJ199/CPSC-5200-02-Team4)

---

## Table of Contents

- [High-Level Design](#high-level-design)
  - [Architecture Style](#architecture-style)
  - [Design Patterns](#design-patterns)
  - [Rejected Design Patterns](#rejected-design-patterns)
- [Level 1 DFD Diagram](#level-1-dfd-diagram)
- [Sequence Diagrams](#sequence-diagrams)
  - [Search Across Countries](#search-across-countries)
  - [Render Form and Verify Country Specific Address](#render-form-and-verify-country-specific-address)
- [C4 Diagrams](#c4-diagrams)
- [Data Model](#data-model)
  - [international\_addresses](#international_addresses)
  - [address\_config](#address_config)
- [API Documentation](#api-documentation)
  - [Example Requests](#example-requests)
- [UI Wireframes](#ui-wireframes)

---

## High-Level Design

### Architecture Style

For the general architectural style of our system, we have chosen to implement the **Client-Server Architecture**. This architectural style can be defined by a two-level topology in which the client applications send requests and the server, centralizing all operations, performs the requested actions.

We have chosen this architectural style because it clearly defines a division of labor between our React Dynamic Frontend, which is solely responsible for providing an extremely adaptive user interface, and our backend API server, which is solely responsible for all complex business logic, format validation, and data retrieval. This division of labor is precisely what we need to perfectly meet our requirement of providing a RESTful API. Moreover, by centralizing all our data management and validation rules on the server, we have made system maintenance and security extremely easy, and it is also very easy for us to support multiple different clients at the same time (such as web browsers or external corporate consumers paying for API access).

---

### Design Patterns

#### 1. Strategy Pattern

The **Strategy Design Pattern** defines a set of algorithms, puts each one in its own object and allows them to be used interchangeably, which allows the algorithm to change independently from the object(s) that use it.

We decided to implement this pattern because our system requires enforcement of business rules that validate the storage of only valid, country-specific addresses. Given the tremendous number of unique address formats and validation rules (i.e., a 5-digit ZIP Code in the United States vs. a 6-digit PIN in India), keeping track of all of these rules in a single validation method would be unmanageable. The Validation Component uses the Strategy Design Pattern to simply read the incoming country code and dynamically delegate the validation process to the appropriate strategy class (e.g., `USValidationStrategy` or `IndiaValidationStrategy`). Using this pattern makes the system very modular and flexible and allows for new countries to be supported in the future without modification of any of the existing validation logic.

#### 2. Factory Method Pattern

The **Factory Method Pattern** provides an interface for creating objects but gives the subclasses the choice of how to build them. The Factory Method pattern is used to develop a web app that automatically adjusts to different country-specific requirements.

The React application uses the backend service as a source of address format rules in a JSON format. When the Configuration API component on our Backend API Server receives a `GET /config/{countryName}` request from the client, it is expected to respond with the specific JSON object that contains the required fields and validation rules for that country. The Factory Method will exist entirely within the Configuration API component, and it will instantiate and return the appropriate configuration object based on the incoming country code. This allows the creation logic to be decoupled from the primary routing controllers, while still creating a cleanly formatted JSON structure for the front end to create the dynamic render of the appropriate form fields.

#### 3. Template Method Pattern

The **Template Method Pattern** defines the skeleton of an algorithm as a series of steps (the overall "algorithmic flow") without changing either the structure or the individual steps of the algorithm.

The main reason for using the Template Method is that the user stories for the system specify a specific way to verify an address: First, the system will verify that the user has entered a valid address format according to the country-specific rules, and then verify that the address actually exists in the database. The Template Method will allow us to build the high-level structure of the Address Validation Algorithm (e.g., Step 1: fetch rules, Step 2: compare format, Step 3: query DB, Step 4: return status) and then let the country-specific subclasses define the details of how to implement those steps, providing a standard way of validating addresses in all countries while still supporting the differences between how countries handle this with their own rules.

#### 4. Facade Pattern

The **Facade Pattern** offers a single, high-level interface to multiple interfaces in a subsystem, thus making the subsystem simpler to use by introducing a high-level abstraction.

We used the Facade design pattern because our system's component design has the Backend API Server depending on three separate controllers: the Configuration API, the Search API, and the Validation Component. In order for the system to successfully handle these requests (e.g., searching over multiple countries or checking if a particular address exists), it must interact extensively with the underlying Relational Database. Rather than having each separate API controller handle complex subsystem operations such as raw SQL query generation, connection pooling, and data parsing, we chose to implement a **Data Access Layer** as a structural Facade. When an API component wants to retrieve or validate data, it simply calls a high-level method on this Data Access Layer. This Facade then handles all the complex database interactions in the background, ensuring that our main API controllers are straightforward and loosely coupled from the complexities of the data storage layer.

#### 5. Decorator Pattern

The **Decorator Pattern** enables the dynamic attachment of new functionality to an object, offering a flexible solution to subclassing for adding functionality.

We chose to implement this design pattern based on our system requirements: the Search Service must provide users with the ability to search through highly variable combinations of inputs, namely supporting searches through full or partial name, full or partial address. Constructing static database queries to handle every possible combination of these search parameters would yield complex and convoluted code. The Decorator Pattern at runtime is going to be used to dynamically create and modify search queries. The base object will be the search query for the address requested via the `GET /address` request. The system will use the user's input, determine which of the input parameters correspond to filters (name, street, country), and generate a new search query by appending Decorators corresponding to the filters associated with their request. As a result, the Decorators will ensure that the correct search query is efficiently created in order to facilitate fast and accurate retrieval of data from multiple countries.

---

### Rejected Design Patterns

The **State Pattern** was also considered for handling the form progress of the user, but it was rejected because our REST API is stateless, and the statefulness that would be introduced by storing server-side session state would undermine our capacity to efficiently handle the necessary 1,000 concurrent requests.

The **Observer Pattern** was also considered for handling the notification of the frontend about changes in metadata, but it was abandoned because our system is based solely on synchronous, client-initiated HTTP requests. A publish-subscribe system would unnecessarily complicate the backend without offering any benefit to our address validation and search functionality.

---

## Level 1 DFD Diagram

*(Diagram to be inserted)*

---

## Sequence Diagrams

### Search Across Countries

*(Diagram to be inserted)*

### Render Form and Verify Country Specific Address

*(Diagram to be inserted)*

---

## C4 Diagrams

*(Diagrams to be inserted)*

---

## Data Model

### international_addresses

```sql
CREATE TABLE international_addresses (
    address_id INT AUTO_INCREMENT PRIMARY KEY,

    -- Street Level Data
    address_line1 VARCHAR(255) NOT NULL, -- House number, street name, P.O. box
    address_line2 VARCHAR(255),          -- Apartment, suite, unit, floor

    -- Locality Data
    city VARCHAR(100) NOT NULL,          -- City, town, or village

    -- Administrative Area (The "State" equivalent)
    -- Covers: US States, Canadian Provinces, UK Counties, Emirate, etc.
    administrative_area VARCHAR(100),

    -- Postal/Zip Code
    -- Length varies; 20 characters covers the longest global formats
    postal_code VARCHAR(20),

    -- Country Data
    -- Using ISO 3166-1 alpha-2 (2-letter) codes is the industry standard (e.g., 'US', 'FR')
    country_code CHAR(2) NOT NULL
);
```

### address_config

The `address_config` schema maps generic fields in `international_addresses` to country-specific form rendering: labels, ordering, input types, validation, and dropdown options.

**Client workflow:**
1. User selects a country from our supported countries to render a form
2. SQL query: `SELECT * FROM address_field_config WHERE country_code = ? ORDER BY display_order`
3. For fields with `input_type = 'select'`: `SELECT * FROM address_field_options WHERE country_code = ? AND generic_field_name = ? ORDER BY display_order`
4. Client-side: Render form, applying `validation_pattern` as a regex on the client

#### Table: address_field_config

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

#### Table: address_field_options

Dropdown values for fields with `input_type = 'select'`.

```sql
CREATE TABLE address_field_options (
    option_id           INT AUTO_INCREMENT PRIMARY KEY,
    country_code        CHAR(2) NOT NULL,
    generic_field_name  VARCHAR(50) NOT NULL,
    option_value        VARCHAR(100) NOT NULL,  -- stored value (e.g. "WA", "ON")
    option_label        VARCHAR(100) NOT NULL,  -- displayed text (e.g. "Washington", "Ontario")
    display_order       INT NOT NULL DEFAULT 0,

    UNIQUE KEY uq_country_field_value (country_code, generic_field_name, option_value)
);
```

#### Seed Data: United States (US)

```sql
INSERT INTO address_field_config
    (country_code, generic_field_name, display_label, display_order, is_required, input_type, placeholder, validation_pattern, validation_message, max_length)
VALUES
    ('US', 'address_line1',      'Street Address',    1, TRUE,  'text',   '123 Main St', NULL,                 NULL,                                          255),
    ('US', 'address_line2',      'Apt / Suite / Unit',2, FALSE, 'text',   'Apt 4B',      NULL,                 NULL,                                          255),
    ('US', 'city',               'City',              3, TRUE,  'text',   'Seattle',     NULL,                 NULL,                                          100),
    ('US', 'administrative_area','State',             4, TRUE,  'select', NULL,          NULL,                 'Please select a state',                       NULL),
    ('US', 'postal_code',        'ZIP Code',          5, TRUE,  'text',   '98101',       '^\\d{5}(-\\d{4})?$','Enter a valid ZIP (e.g. 98101 or 98101-1234)', 10);

-- US States + DC
INSERT INTO address_field_options (country_code, generic_field_name, option_value, option_label, display_order) VALUES
    ('US', 'administrative_area', 'AL', 'Alabama', 1),
    ('US', 'administrative_area', 'AK', 'Alaska', 2),
    ('US', 'administrative_area', 'AZ', 'Arizona', 3),
    ('US', 'administrative_area', 'AR', 'Arkansas', 4),
    ('US', 'administrative_area', 'CA', 'California', 5),
    ('US', 'administrative_area', 'CO', 'Colorado', 6),
    ('US', 'administrative_area', 'CT', 'Connecticut', 7),
    ('US', 'administrative_area', 'DE', 'Delaware', 8),
    ('US', 'administrative_area', 'DC', 'District of Columbia', 9),
    ('US', 'administrative_area', 'FL', 'Florida', 10),
    ('US', 'administrative_area', 'GA', 'Georgia', 11),
    ('US', 'administrative_area', 'HI', 'Hawaii', 12),
    ('US', 'administrative_area', 'ID', 'Idaho', 13),
    ('US', 'administrative_area', 'IL', 'Illinois', 14),
    ('US', 'administrative_area', 'IN', 'Indiana', 15),
    ('US', 'administrative_area', 'IA', 'Iowa', 16),
    ('US', 'administrative_area', 'KS', 'Kansas', 17),
    ('US', 'administrative_area', 'KY', 'Kentucky', 18),
    ('US', 'administrative_area', 'LA', 'Louisiana', 19),
    ('US', 'administrative_area', 'ME', 'Maine', 20),
    ('US', 'administrative_area', 'MD', 'Maryland', 21),
    ('US', 'administrative_area', 'MA', 'Massachusetts', 22),
    ('US', 'administrative_area', 'MI', 'Michigan', 23),
    ('US', 'administrative_area', 'MN', 'Minnesota', 24),
    ('US', 'administrative_area', 'MS', 'Mississippi', 25),
    ('US', 'administrative_area', 'MO', 'Missouri', 26),
    ('US', 'administrative_area', 'MT', 'Montana', 27),
    ('US', 'administrative_area', 'NE', 'Nebraska', 28),
    ('US', 'administrative_area', 'NV', 'Nevada', 29),
    ('US', 'administrative_area', 'NH', 'New Hampshire', 30),
    ('US', 'administrative_area', 'NJ', 'New Jersey', 31),
    ('US', 'administrative_area', 'NM', 'New Mexico', 32),
    ('US', 'administrative_area', 'NY', 'New York', 33),
    ('US', 'administrative_area', 'NC', 'North Carolina', 34),
    ('US', 'administrative_area', 'ND', 'North Dakota', 35),
    ('US', 'administrative_area', 'OH', 'Ohio', 36),
    ('US', 'administrative_area', 'OK', 'Oklahoma', 37),
    ('US', 'administrative_area', 'OR', 'Oregon', 38),
    ('US', 'administrative_area', 'PA', 'Pennsylvania', 39),
    ('US', 'administrative_area', 'RI', 'Rhode Island', 40),
    ('US', 'administrative_area', 'SC', 'South Carolina', 41),
    ('US', 'administrative_area', 'SD', 'South Dakota', 42),
    ('US', 'administrative_area', 'TN', 'Tennessee', 43),
    ('US', 'administrative_area', 'TX', 'Texas', 44),
    ('US', 'administrative_area', 'UT', 'Utah', 45),
    ('US', 'administrative_area', 'VT', 'Vermont', 46),
    ('US', 'administrative_area', 'VA', 'Virginia', 47),
    ('US', 'administrative_area', 'WA', 'Washington', 48),
    ('US', 'administrative_area', 'WV', 'West Virginia', 49),
    ('US', 'administrative_area', 'WI', 'Wisconsin', 50),
    ('US', 'administrative_area', 'WY', 'Wyoming', 51);
```

#### Seed Data: Canada (CA)

```sql
INSERT INTO address_field_config
    (country_code, generic_field_name, display_label, display_order, is_required, input_type, placeholder, validation_pattern, validation_message, max_length)
VALUES
    ('CA', 'address_line1',      'Street Address',       1, TRUE,  'text',   '123 Maple Ave', NULL,                                       NULL,                                             255),
    ('CA', 'address_line2',      'Apt / Suite / Unit',   2, FALSE, 'text',   'Unit 5',        NULL,                                       NULL,                                             255),
    ('CA', 'city',               'City',                 3, TRUE,  'text',   'Toronto',       NULL,                                       NULL,                                             100),
    ('CA', 'administrative_area','Province / Territory', 4, TRUE,  'select', NULL,            NULL,                                       'Please select a province or territory',          NULL),
    ('CA', 'postal_code',        'Postal Code',          5, TRUE,  'text',   'K1A 0B1',       '^[A-Za-z]\\d[A-Za-z]\\s?\\d[A-Za-z]\\d$','Enter a valid postal code (e.g. K1A 0B1)',       7);

-- Canadian Provinces and Territories
INSERT INTO address_field_options (country_code, generic_field_name, option_value, option_label, display_order) VALUES
    ('CA', 'administrative_area', 'AB', 'Alberta', 1),
    ('CA', 'administrative_area', 'BC', 'British Columbia', 2),
    ('CA', 'administrative_area', 'MB', 'Manitoba', 3),
    ('CA', 'administrative_area', 'NB', 'New Brunswick', 4),
    ('CA', 'administrative_area', 'NL', 'Newfoundland and Labrador', 5),
    ('CA', 'administrative_area', 'NS', 'Nova Scotia', 6),
    ('CA', 'administrative_area', 'NT', 'Northwest Territories', 7),
    ('CA', 'administrative_area', 'NU', 'Nunavut', 8),
    ('CA', 'administrative_area', 'ON', 'Ontario', 9),
    ('CA', 'administrative_area', 'PE', 'Prince Edward Island', 10),
    ('CA', 'administrative_area', 'QC', 'Quebec', 11),
    ('CA', 'administrative_area', 'SK', 'Saskatchewan', 12),
    ('CA', 'administrative_area', 'YT', 'Yukon', 13);
```

#### Seed Data: India (IN)

```sql
INSERT INTO address_field_config
    (country_code, generic_field_name, display_label, display_order, is_required, input_type, placeholder, validation_pattern, validation_message, max_length)
VALUES
    ('IN', 'address_line1',      'Street Address',  1, TRUE,  'text',   'House No, Street Name',       NULL,        NULL,                                              255),
    ('IN', 'address_line2',      'Landmark / Area', 2, FALSE, 'text',   'Near City Mall, Sector 5',    NULL,        NULL,                                              255),
    ('IN', 'city',               'City / Town',     3, TRUE,  'text',   'Mumbai',                      NULL,        NULL,                                              100),
    ('IN', 'administrative_area','State',           4, TRUE,  'select', NULL,                          NULL,        'Please select a state or union territory',        NULL),
    ('IN', 'postal_code',        'PIN Code',        5, TRUE,  'text',   '400001',                      '^\\d{6}$',  'Enter a valid 6-digit PIN code',                  6);

-- Indian States and Union Territories
INSERT INTO address_field_options (country_code, generic_field_name, option_value, option_label, display_order) VALUES
    ('IN', 'administrative_area', 'AN', 'Andaman and Nicobar Islands', 1),
    ('IN', 'administrative_area', 'AP', 'Andhra Pradesh', 2),
    ('IN', 'administrative_area', 'AR', 'Arunachal Pradesh', 3),
    ('IN', 'administrative_area', 'AS', 'Assam', 4),
    ('IN', 'administrative_area', 'BR', 'Bihar', 5),
    ('IN', 'administrative_area', 'CH', 'Chandigarh', 6),
    ('IN', 'administrative_area', 'CT', 'Chhattisgarh', 7),
    ('IN', 'administrative_area', 'DN', 'Dadra and Nagar Haveli and Daman and Diu', 8),
    ('IN', 'administrative_area', 'DL', 'Delhi', 9),
    ('IN', 'administrative_area', 'GA', 'Goa', 10),
    ('IN', 'administrative_area', 'GJ', 'Gujarat', 11),
    ('IN', 'administrative_area', 'HR', 'Haryana', 12),
    ('IN', 'administrative_area', 'HP', 'Himachal Pradesh', 13),
    ('IN', 'administrative_area', 'JK', 'Jammu and Kashmir', 14),
    ('IN', 'administrative_area', 'JH', 'Jharkhand', 15),
    ('IN', 'administrative_area', 'KA', 'Karnataka', 16),
    ('IN', 'administrative_area', 'KL', 'Kerala', 17),
    ('IN', 'administrative_area', 'LA', 'Ladakh', 18),
    ('IN', 'administrative_area', 'LD', 'Lakshadweep', 19),
    ('IN', 'administrative_area', 'MP', 'Madhya Pradesh', 20),
    ('IN', 'administrative_area', 'MH', 'Maharashtra', 21),
    ('IN', 'administrative_area', 'MN', 'Manipur', 22),
    ('IN', 'administrative_area', 'ML', 'Meghalaya', 23),
    ('IN', 'administrative_area', 'MZ', 'Mizoram', 24),
    ('IN', 'administrative_area', 'NL', 'Nagaland', 25),
    ('IN', 'administrative_area', 'OR', 'Odisha', 26),
    ('IN', 'administrative_area', 'PY', 'Puducherry', 27),
    ('IN', 'administrative_area', 'PB', 'Punjab', 28),
    ('IN', 'administrative_area', 'RJ', 'Rajasthan', 29),
    ('IN', 'administrative_area', 'SK', 'Sikkim', 30),
    ('IN', 'administrative_area', 'TN', 'Tamil Nadu', 31),
    ('IN', 'administrative_area', 'TG', 'Telangana', 32),
    ('IN', 'administrative_area', 'TR', 'Tripura', 33),
    ('IN', 'administrative_area', 'UP', 'Uttar Pradesh', 34),
    ('IN', 'administrative_area', 'UT', 'Uttarakhand', 35),
    ('IN', 'administrative_area', 'WB', 'West Bengal', 36);
```

#### Example Queries

```sql
-- 1. Get form field configuration for a given country
--    Returns one row per field, ordered for rendering.
SELECT
    generic_field_name,
    display_label,
    display_order,
    is_required,
    input_type,
    placeholder,
    validation_pattern,
    validation_message,
    max_length
FROM address_field_config
WHERE country_code = 'US'
ORDER BY display_order;

-- 2. Get dropdown options for a specific select field
SELECT option_value, option_label
FROM address_field_options
WHERE country_code = 'US'
  AND generic_field_name = 'administrative_area'
ORDER BY display_order;

-- 3. Full form config in one shot (field config + options via LEFT JOIN)
--    Rows with input_type != 'select' will have NULL option columns.
SELECT
    fc.generic_field_name,
    fc.display_label,
    fc.display_order,
    fc.is_required,
    fc.input_type,
    fc.placeholder,
    fc.validation_pattern,
    fc.validation_message,
    fc.max_length,
    fo.option_value,
    fo.option_label,
    fo.display_order AS option_order
FROM address_field_config fc
LEFT JOIN address_field_options fo
    ON fc.country_code = fo.country_code
   AND fc.generic_field_name = fo.generic_field_name
WHERE fc.country_code = 'IN'
ORDER BY fc.display_order, fo.display_order;
```

---

## API Documentation

### 1. Get Country Configuration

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

### 2. Search Addresses

```
GET /address
```

**Description:** Searches addresses using flexible query parameters. Supports country-specific and cross-country lookup.

#### Example Requests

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

**Response — 200 OK:**

```json
[
  {
    "name": "John Doe",
    "country": "USA",
    "addressLine1": "123 Main St",
    "city": "Seattle",
    "stateProvince": "WA",
    "postalCode": "98101"
  }
]
```

**Error Responses:**

| Status | Meaning |
|--------|---------|
| 400 | No search parameters provided |
| 404 | No matching addresses |
| 500 | Internal server error |

---

## UI Wireframes

### Feature: Verify Address Entered is Valid for a Specific Country

**User Stories:**
- "As a user, I want to select a country from the drop down list and see a country-specific form rendered with the appropriate address fields."
- "As a user, if I enter an address incorrectly in the address validation form, I want to know why it is incorrect and how to fix it."

**Requirements:**
- UI validates form fields of country-specific form based on country-specific validations
- If the entry passes all UI form validations, the API validates that the address actually exists in our database
- The goal is that the user can't enter an incorrect address for the validation form
- UI alerts that the user has entered the address correctly and why

*(Wireframe to be inserted)*

---

### Feature: Search for an Address Across All Supported Countries

**User Story:**
- "As a user, I want to be able to search for a given address across different countries by entering a partial name or address."

**Requirements:**
- UI allows user to enter text in an open field without selecting a specific country
- API returns closest related addresses based on a search across all supported countries
- Results within 75 ms *(non-functional requirement)*

*(Wireframe to be inserted)*

---

### Feature: Search for an Address Across Specific Countries

**User Story:**
- "As a user, I want to be able to search for a given address in a specific country by entering a partial name or address."

**Requirements:**
- UI allows user to enter text in an open field and select one or more specific countries
- API returns closest related addresses based on a search across selected countries
- Results within 75 ms *(non-functional requirement)*

*(Wireframe to be inserted)*
