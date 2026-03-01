-- ============================================================================
-- Address Format Configuration Schema
-- ============================================================================
--
-- Maps generic fields in `international_addresses` to country-specific form
-- rendering: labels, ordering, input types, validation, and dropdown options.
--
-- Client workflow:
--   1. User Selects a country from our supported countries to render a form
--   2. SQL query: SELECT * FROM address_field_config WHERE country_code = ? ORDER BY display_order
--   3. For fields with input_type = 'select':
--      SQL query: SELECT * FROM valid_administrative_areas WHERE country_code = ? AND generic_field_name = ? ORDER BY display_order
--   4. Client-side: Render form, applying validation_pattern as a regex on the client.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- Table: address_field_config
-- One row per generic field per country. Drives form rendering and validation.
-- ---------------------------------------------------------------------------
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

-- ---------------------------------------------------------------------------
-- Table: valid_administrative_areas
-- Dropdown values for fields with input_type = 'select'.
-- ---------------------------------------------------------------------------
CREATE TABLE valid_administrative_areas (
    option_id           INT AUTO_INCREMENT PRIMARY KEY,
    country_code        CHAR(2) NOT NULL,
    generic_field_name  VARCHAR(50) NOT NULL,
    option_value        VARCHAR(100) NOT NULL,  -- stored value (e.g. "WA", "ON")
    option_label        VARCHAR(100) NOT NULL,  -- displayed text (e.g. "Washington", "Ontario")
    display_order       INT NOT NULL DEFAULT 0,

    UNIQUE KEY uq_country_field_value (country_code, generic_field_name, option_value)
);

-- ---------------------------------------------------------------------------
-- Table: valid_cities
-- One row per valid city, keyed to a country and administrative area.
-- Used for cascading validation: user picks admin area -> city list populates.
-- ---------------------------------------------------------------------------
CREATE TABLE valid_cities (
    country_code     CHAR(2) NOT NULL,
    admin_area_code  VARCHAR(10) NOT NULL,   -- matches option_value in valid_administrative_areas
    city_name        VARCHAR(100) NOT NULL,

    PRIMARY KEY (country_code, admin_area_code, city_name)
);

-- ---------------------------------------------------------------------------
-- Table: valid_streets
-- One row per valid street, keyed to a country, admin area, and city.
-- Used for cascading validation: user picks city -> street list populates.
-- ---------------------------------------------------------------------------
CREATE TABLE valid_streets (
    street_id        INT AUTO_INCREMENT PRIMARY KEY,
    country_code     CHAR(2) NOT NULL,
    admin_area_code  VARCHAR(10) NOT NULL,
    city_name        VARCHAR(100) NOT NULL,
    street_name      VARCHAR(255) NOT NULL,

    INDEX idx_street_lookup (country_code, admin_area_code, city_name)
);


-- ============================================================================
-- SEED DATA: United States (US)
-- ============================================================================

INSERT INTO address_field_config
    (country_code, generic_field_name, display_label, display_order, is_required, input_type, placeholder, validation_pattern, validation_message, max_length)
VALUES
    ('US', 'address_line1', 'Street Address',    1, TRUE,  'text',   '123 Main St',  NULL,                     NULL, 255),
    ('US', 'address_line2', 'Apt / Suite / Unit', 2, FALSE, 'text',   'Apt 4B',       NULL,                     NULL, 255),
    ('US', 'city',          'City',              3, TRUE,  'text',   'Seattle',       NULL,                     NULL, 100),
    ('US', 'administrative_area', 'State',       4, TRUE,  'select', NULL,            NULL,                     'Please select a state', NULL),
    ('US', 'postal_code',   'ZIP Code',          5, TRUE,  'text',   '98101',         '^\\d{5}(-\\d{4})?$',     'Enter a valid ZIP (e.g. 98101 or 98101-1234)', 10);

-- US States + DC
INSERT INTO valid_administrative_areas (country_code, generic_field_name, option_value, option_label, display_order) VALUES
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

-- US Cities (sample)
INSERT INTO valid_cities (country_code, admin_area_code, city_name) VALUES
    ('US', 'WA', 'Seattle'),
    ('US', 'WA', 'Tacoma'),
    ('US', 'WA', 'Spokane'),
    ('US', 'WA', 'Bellevue'),
    ('US', 'CA', 'Los Angeles'),
    ('US', 'CA', 'San Francisco'),
    ('US', 'CA', 'San Diego'),
    ('US', 'CA', 'Sacramento'),
    ('US', 'NY', 'New York'),
    ('US', 'NY', 'Buffalo'),
    ('US', 'NY', 'Albany'),
    ('US', 'NY', 'Rochester');

-- US Streets (sample)
INSERT INTO valid_streets (country_code, admin_area_code, city_name, street_name) VALUES
    ('US', 'WA', 'Seattle', '1st Ave'),
    ('US', 'WA', 'Seattle', 'Pike St'),
    ('US', 'WA', 'Seattle', 'Broadway'),
    ('US', 'WA', 'Seattle', 'Rainier Ave S'),
    ('US', 'WA', 'Tacoma', 'Pacific Ave'),
    ('US', 'WA', 'Tacoma', '6th Ave'),
    ('US', 'WA', 'Tacoma', 'S Tacoma Way'),
    ('US', 'WA', 'Spokane', 'W Sprague Ave'),
    ('US', 'WA', 'Spokane', 'N Division St'),
    ('US', 'WA', 'Bellevue', 'Bellevue Way NE'),
    ('US', 'WA', 'Bellevue', 'NE 8th St'),
    ('US', 'CA', 'Los Angeles', 'Sunset Blvd'),
    ('US', 'CA', 'Los Angeles', 'Hollywood Blvd'),
    ('US', 'CA', 'Los Angeles', 'Wilshire Blvd'),
    ('US', 'CA', 'San Francisco', 'Market St'),
    ('US', 'CA', 'San Francisco', 'Mission St'),
    ('US', 'CA', 'San Francisco', 'Lombard St'),
    ('US', 'CA', 'San Diego', 'Broadway'),
    ('US', 'CA', 'San Diego', 'Harbor Dr'),
    ('US', 'CA', 'Sacramento', 'Capitol Mall'),
    ('US', 'CA', 'Sacramento', 'J St'),
    ('US', 'NY', 'New York', 'Broadway'),
    ('US', 'NY', 'New York', '5th Ave'),
    ('US', 'NY', 'New York', 'Wall St'),
    ('US', 'NY', 'New York', 'Madison Ave'),
    ('US', 'NY', 'Buffalo', 'Main St'),
    ('US', 'NY', 'Buffalo', 'Delaware Ave'),
    ('US', 'NY', 'Albany', 'State St'),
    ('US', 'NY', 'Albany', 'Washington Ave'),
    ('US', 'NY', 'Rochester', 'East Ave'),
    ('US', 'NY', 'Rochester', 'Monroe Ave');


-- ============================================================================
-- SEED DATA: Canada (CA)
-- ============================================================================

INSERT INTO address_field_config
    (country_code, generic_field_name, display_label, display_order, is_required, input_type, placeholder, validation_pattern, validation_message, max_length)
VALUES
    ('CA', 'address_line1', 'Street Address',            1, TRUE,  'text',   '123 Maple Ave', NULL,                                      NULL, 255),
    ('CA', 'address_line2', 'Apt / Suite / Unit',        2, FALSE, 'text',   'Unit 5',        NULL,                                      NULL, 255),
    ('CA', 'city',          'City',                      3, TRUE,  'text',   'Toronto',       NULL,                                      NULL, 100),
    ('CA', 'administrative_area', 'Province / Territory', 4, TRUE,  'select', NULL,            NULL,                                      'Please select a province or territory', NULL),
    ('CA', 'postal_code',   'Postal Code',               5, TRUE,  'text',   'K1A 0B1',       '^[A-Za-z]\\d[A-Za-z]\\s?\\d[A-Za-z]\\d$', 'Enter a valid postal code (e.g. K1A 0B1)', 7);

-- Canadian Provinces and Territories
INSERT INTO valid_administrative_areas (country_code, generic_field_name, option_value, option_label, display_order) VALUES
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

-- Canadian Cities (sample)
INSERT INTO valid_cities (country_code, admin_area_code, city_name) VALUES
    ('CA', 'ON', 'Toronto'),
    ('CA', 'ON', 'Ottawa'),
    ('CA', 'ON', 'Mississauga'),
    ('CA', 'ON', 'Hamilton'),
    ('CA', 'BC', 'Vancouver'),
    ('CA', 'BC', 'Victoria'),
    ('CA', 'BC', 'Surrey'),
    ('CA', 'BC', 'Burnaby'),
    ('CA', 'QC', 'Montreal'),
    ('CA', 'QC', 'Quebec City'),
    ('CA', 'QC', 'Laval'),
    ('CA', 'QC', 'Gatineau');

-- Canadian Streets (sample)
INSERT INTO valid_streets (country_code, admin_area_code, city_name, street_name) VALUES
    ('CA', 'ON', 'Toronto', 'Yonge St'),
    ('CA', 'ON', 'Toronto', 'Bay St'),
    ('CA', 'ON', 'Toronto', 'Queen St W'),
    ('CA', 'ON', 'Toronto', 'Bloor St W'),
    ('CA', 'ON', 'Ottawa', 'Rideau St'),
    ('CA', 'ON', 'Ottawa', 'Wellington St'),
    ('CA', 'ON', 'Ottawa', 'Bank St'),
    ('CA', 'ON', 'Mississauga', 'Hurontario St'),
    ('CA', 'ON', 'Mississauga', 'Dundas St W'),
    ('CA', 'ON', 'Hamilton', 'King St W'),
    ('CA', 'ON', 'Hamilton', 'James St N'),
    ('CA', 'BC', 'Vancouver', 'Granville St'),
    ('CA', 'BC', 'Vancouver', 'Robson St'),
    ('CA', 'BC', 'Vancouver', 'Main St'),
    ('CA', 'BC', 'Victoria', 'Government St'),
    ('CA', 'BC', 'Victoria', 'Douglas St'),
    ('CA', 'BC', 'Surrey', 'King George Blvd'),
    ('CA', 'BC', 'Surrey', 'Fraser Hwy'),
    ('CA', 'BC', 'Burnaby', 'Kingsway'),
    ('CA', 'BC', 'Burnaby', 'Hastings St'),
    ('CA', 'QC', 'Montreal', 'Rue Sainte-Catherine'),
    ('CA', 'QC', 'Montreal', 'Boulevard Saint-Laurent'),
    ('CA', 'QC', 'Montreal', 'Rue Sherbrooke'),
    ('CA', 'QC', 'Quebec City', 'Rue Saint-Jean'),
    ('CA', 'QC', 'Quebec City', 'Boulevard Laurier'),
    ('CA', 'QC', 'Laval', 'Boulevard des Laurentides'),
    ('CA', 'QC', 'Laval', 'Boulevard Curé-Labelle'),
    ('CA', 'QC', 'Gatineau', 'Boulevard Maloney'),
    ('CA', 'QC', 'Gatineau', 'Rue Principale');


-- ============================================================================
-- SEED DATA: India (IN)
-- ============================================================================

INSERT INTO address_field_config
    (country_code, generic_field_name, display_label, display_order, is_required, input_type, placeholder, validation_pattern, validation_message, max_length)
VALUES
    ('IN', 'address_line1', 'Street Address',  1, TRUE,  'text',   'House No, Street Name',    NULL,       NULL, 255),
    ('IN', 'address_line2', 'Landmark / Area', 2, FALSE, 'text',   'Near City Mall, Sector 5', NULL,       NULL, 255),
    ('IN', 'city',          'City / Town',     3, TRUE,  'text',   'Mumbai',                   NULL,       NULL, 100),
    ('IN', 'administrative_area', 'State',     4, TRUE,  'select', NULL,                       NULL,       'Please select a state or union territory', NULL),
    ('IN', 'postal_code',   'PIN Code',        5, TRUE,  'text',   '400001',                   '^\\d{6}$', 'Enter a valid 6-digit PIN code', 6);

-- Indian States and Union Territories
INSERT INTO valid_administrative_areas (country_code, generic_field_name, option_value, option_label, display_order) VALUES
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

-- Indian Cities (sample)
INSERT INTO valid_cities (country_code, admin_area_code, city_name) VALUES
    ('IN', 'MH', 'Mumbai'),
    ('IN', 'MH', 'Pune'),
    ('IN', 'MH', 'Nagpur'),
    ('IN', 'MH', 'Nashik'),
    ('IN', 'KA', 'Bengaluru'),
    ('IN', 'KA', 'Mysuru'),
    ('IN', 'KA', 'Mangaluru'),
    ('IN', 'KA', 'Hubli'),
    ('IN', 'DL', 'New Delhi'),
    ('IN', 'DL', 'Dwarka'),
    ('IN', 'DL', 'Rohini'),
    ('IN', 'DL', 'Saket');

-- Indian Streets (sample)
INSERT INTO valid_streets (country_code, admin_area_code, city_name, street_name) VALUES
    ('IN', 'MH', 'Mumbai', 'Marine Drive'),
    ('IN', 'MH', 'Mumbai', 'Linking Road'),
    ('IN', 'MH', 'Mumbai', 'S V Road'),
    ('IN', 'MH', 'Mumbai', 'Colaba Causeway'),
    ('IN', 'MH', 'Pune', 'FC Road'),
    ('IN', 'MH', 'Pune', 'JM Road'),
    ('IN', 'MH', 'Pune', 'MG Road'),
    ('IN', 'MH', 'Nagpur', 'Sitabuldi Main Rd'),
    ('IN', 'MH', 'Nagpur', 'Wardha Rd'),
    ('IN', 'MH', 'Nashik', 'College Rd'),
    ('IN', 'MH', 'Nashik', 'Trimbak Rd'),
    ('IN', 'KA', 'Bengaluru', 'MG Road'),
    ('IN', 'KA', 'Bengaluru', 'Brigade Road'),
    ('IN', 'KA', 'Bengaluru', 'Church Street'),
    ('IN', 'KA', 'Bengaluru', '100 Feet Road'),
    ('IN', 'KA', 'Mysuru', 'Sayyaji Rao Road'),
    ('IN', 'KA', 'Mysuru', 'Dhanvantri Road'),
    ('IN', 'KA', 'Mangaluru', 'Hampankatta Rd'),
    ('IN', 'KA', 'Mangaluru', 'Lighthouse Hill Rd'),
    ('IN', 'KA', 'Hubli', 'Lamington Rd'),
    ('IN', 'KA', 'Hubli', 'Station Rd'),
    ('IN', 'DL', 'New Delhi', 'Rajpath'),
    ('IN', 'DL', 'New Delhi', 'Janpath'),
    ('IN', 'DL', 'New Delhi', 'Connaught Place'),
    ('IN', 'DL', 'Dwarka', 'Sector 10 Main Rd'),
    ('IN', 'DL', 'Dwarka', 'Sector 21 Main Rd'),
    ('IN', 'DL', 'Rohini', 'Outer Ring Rd'),
    ('IN', 'DL', 'Rohini', 'Sector 3 Main Rd'),
    ('IN', 'DL', 'Saket', 'Press Enclave Marg'),
    ('IN', 'DL', 'Saket', 'Mehrauli-Badarpur Rd');


-- ============================================================================
-- EXAMPLE QUERIES
-- ============================================================================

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
FROM valid_administrative_areas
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
LEFT JOIN valid_administrative_areas fo
    ON fc.country_code = fo.country_code
   AND fc.generic_field_name = fo.generic_field_name
WHERE fc.country_code = 'IN'
ORDER BY fc.display_order, fo.display_order;

-- 4. Get cities for a given country + administrative area (cascading dropdown)
SELECT city_name
FROM valid_cities
WHERE country_code = 'US'
  AND admin_area_code = 'WA'
ORDER BY city_name;

-- 5. Get streets for a given country + admin area + city (cascading dropdown)
SELECT street_name
FROM valid_streets
WHERE country_code = 'US'
  AND admin_area_code = 'WA'
  AND city_name = 'Seattle'
ORDER BY street_name;
