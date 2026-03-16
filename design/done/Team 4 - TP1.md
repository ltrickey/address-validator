Team 4: Sritha Krishna, Yashashree Bedmutha, Lynn Trickey, Anurag Jindal TP1 \- Team Project   
Date \- 2/9/2026   
CPSC 5200-02 26WQ 

Github Repo Link :  [https://github.com/AJ199/CPSC-5200-02-Team4](https://github.com/AJ199/CPSC-5200-02-Team4)

* System context Diagram  
  ![][image1]

* What architectural style are you choosing, and why?   
  Answer. Client-Server Architecture  
* Clear separation between client and server responsibilities  
* Centralized data management on the server  
* Easy to support multiple clients  
* Fits REST based web applications well  
* Simplifies maintenance and security

* Where are you storing data? 

  Answer.  All data is stored on the server side in our database.  Data storage is represented as a single logical component and Clients do not directly access storage. Also, server controls all reads and writes.


* High level info on what data you are storing, how it is broken out?

  Answer: Address Data

*  Country  
*  State / Province  
*  City  
*  ZIP / Postal Code  
*  Street Address  
  Metadata  
* Country specific address rules  
* Validation constraints  
* Normalized address fields

  Example:  
  USA → WA → Seattle → 98177 → 123 St  
  India → MH → Mumbai → 400000 → 123 St

* What top-level components are you planning to build?

  **i) React Dynamic Frontend**  
   A client-side UI that renders a country-specific strict address form. It dynamically adjusts fields (e.g., ZIP vs. PIN vs. Province) and enforces real-time input validation such as preventing invalid characters.

  **ii) Flask Back-End API**  
   The central server component that coordinates three internal services:

* **Configuration Service** – Supplies country-specific address form metadata (USA, India, Canada) in JSON format.  
* **Validation Engine** – Enforces business rules to ensure only valid addresses are saved.  
* **Search Service** – Supports fast, country-specific or cross-country address searches.

  **iii) Relational Database**  
   A structured data store containing:

* Country configuration metadata  
* Street-level address records

* Can I understand what capabilities you are giving to users of your API?

  * **Form Configuration** – Allows clients to retrieve country-specific address templates for dynamic UI rendering.  
    * **Strict Data Validation** – Validates address inputs and rejects invalid data before storage.  
      * **Global Search** – Enables fast searching across all countries or within a selected country.

        1\) Sample API Call: Metadata Fetch   
        **Goal:** Provide the frontend with the required fields and rules for the USA.  
        **Request:** GET /api/config?country=USA  
        **Response (JSON):**

      { "country": "USA", "fields": \["State", "City", "Address1", "Address2", "ZIP"\], "validation\_rules": { "ZIP": {"pattern": "^\[0-9\]{5}$", "error\_msg": "ZIP must be 5 digits"}  }, "options": {"State": \["AL", "AK", "AZ", "..."\] } }

        

1) Sample API Call: Cross-Country Search

   **Goal:** Find all addresses with "Main Street" in the USA, Canada, and India.  
   **Request:** GET /api/search?q=Main+Street\&countries=USA,CAN,IND  
   **Response (JSON):** \[{"country": "USA", "city": "Seattle", "street": "Main Street", "zip": "98104"}, {"country": "CANADA", "city": "Vancouver", "street": "Main Street", "Zip": "V6B"} \]

* What data moves between your components, and the external entities that talk to your system? What assumptions are you making? And why?

  Answer. Data Movement (High Level)  
    
  **Client → Server**  
    Address data \+ country metadata (JSON)  
    Search parameters

  ### **Inside Server**     API forwards request to Address Service     Address Service validates and queries data     Data Access Layer interacts with storage

  ### **Server → Client**     Validated address data     Search results     Errors or warnings

  ## Assumptions

* **Country specific address formats \-** Addresses differ by country  
* **Single centralized server \-** Simplifies validation and consistency  
* **Moderate performance expectations \-** Diagram shows \~75ms–400ms response times  
* **Stateless requests \-** Each request contains full context  
* **Future extensibility \-** New countries can be added later  
* **Database writes \-** No writes to 

[image1]: <data:image/png;base64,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>