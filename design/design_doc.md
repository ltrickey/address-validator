# Software Design Description
## For Address Verification System

Version 0.1
Prepared by Sritha Krishna, Yashashree Bedmutha, Lynn Trickey, Anurag Jindal  
Seattle University — CPSC 5200-02 26WQ  
2/23/2026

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
|      |         |                     |           |
|      |         |                     |           |
|      |         |                     |           |

## 1. Introduction
> This section should provide an overview of the entire document

### 1.1 Document Purpose
Describe the purpose of the SDD and its intended audience.

### 1.2 Subject Scope
<!-- TODO -->

### 1.3 Definitions, Acronyms and Abbreviations
<!-- TODO -->

### 1.4 References
List any other documents or Web addresses to which this SDD refers. Provide enough information so that the reader could access a copy of each reference, including title, author, version number, date, and source or location.

**GitHub Repo:** [https://github.com/AJ199/CPSC-5200-02-Team4](https://github.com/AJ199/CPSC-5200-02-Team4)

### 1.5 Document Overview
Describe what the rest of the document contains and how it is organized.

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

*(Diagram to be inserted)*

---

#### Sequence Diagrams

##### Search Across Countries

*(Diagram to be inserted)*

##### Render Form and Verify Country Specific Address

*(Diagram to be inserted)*

---

#### C4 Diagrams

*(Diagrams to be inserted)*

---

#### Data Model

##### international_addresses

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
    ('US', 'address_line1',      'Street Address',    1, TRUE,  'text',   '123 Main St', NULL,                 NULL,                                          255),
    ('US', 'address_line2',      'Apt / Suite / Unit',2, FALSE, 'text',   'Apt 4B',      NULL,                 NULL,                                          255),
    ('US', 'city',               'City',              3, TRUE,  'text',   'Seattle',     NULL,                 NULL,                                          100),
    ('US', 'administrative_area','State',             4, TRUE,  'select', NULL,          NULL,                 'Please select a state',                       NULL),
    ('US', 'postal_code',        'ZIP Code',          5, TRUE,  'text',   '98101',       '^\\d{5}(-\\d{4})?$','Enter a valid ZIP (e.g. 98101 or 98101-1234)', 10);



###### Seed Data: Canada (CA)

```sql
INSERT INTO address_field_config
    (country_code, generic_field_name, display_label, display_order, is_required, input_type, placeholder, validation_pattern, validation_message, max_length)
VALUES
    ('CA', 'address_line1',      'Street Address',       1, TRUE,  'text',   '123 Maple Ave', NULL,                                       NULL,                                             255),
    ('CA', 'address_line2',      'Apt / Suite / Unit',   2, FALSE, 'text',   'Unit 5',        NULL,                                       NULL,                                             255),
    ('CA', 'city',               'City',                 3, TRUE,  'text',   'Toronto',       NULL,                                       NULL,                                             100),
    ('CA', 'administrative_area','Province / Territory', 4, TRUE,  'select', NULL,            NULL,                                       'Please select a province or territory',          NULL),
    ('CA', 'postal_code',        'Postal Code',          5, TRUE,  'text',   'K1A 0B1',       '^[A-Za-z]\\d[A-Za-z]\\s?\\d[A-Za-z]\\d$','Enter a valid postal code (e.g. K1A 0B1)',       7);




###### Seed Data: India (IN)

```sql
INSERT INTO address_field_config
    (country_code, generic_field_name, display_label, display_order, is_required, input_type, placeholder, validation_pattern, validation_message, max_length)
VALUES
    ('IN', 'address_line1',      'Street Address',  1, TRUE,  'text',   'House No, Street Name',       NULL,        NULL,                                              255),
    ('IN', 'address_line2',      'Landmark / Area', 2, FALSE, 'text',   'Near City Mall, Sector 5',    NULL,        NULL,                                              255),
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

*(Wireframe to be inserted)*

---

##### Feature: Search for an Address Across All Supported Countries

**User Story:**
- "As a user, I want to be able to search for a given address across different countries by entering a partial name or address."

**Requirements:**
- UI allows user to enter text in an open field without selecting a specific country
- API returns closest related addresses based on a search across all supported countries
- Results within 75 ms *(non-functional requirement)*

*(Wireframe to be inserted)*

---

##### Feature: Search for an Address Across Specific Countries

**User Story:**
- "As a user, I want to be able to search for a given address in a specific country by entering a partial name or address."

**Requirements:**
- UI allows user to enter text in an open field and select one or more specific countries
- API returns closest related addresses based on a search across selected countries
- Results within 75 ms *(non-functional requirement)*

*(Wireframe to be inserted)*

---

## 3. Appendixes
