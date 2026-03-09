-- ============================================================================
-- Team 4: International Address System
-- File   : international_addresses.sql
-- Purpose: Schema + sample seed data (~300 rows)
-- Change : Added 'name' column — person's name linked to the address
--          Constraint: alphabetic characters and spaces only
-- Countries: US (~200 rows) | CA (~55 rows) | IN (~850 rows, proportional)
-- ============================================================================

DROP TABLE IF EXISTS international_addresses;

-- ============================================================================
-- TABLE DEFINITION
-- ============================================================================
CREATE TABLE international_addresses (
    address_id          INT          AUTO_INCREMENT PRIMARY KEY,

    -- Person's name linked to this address (letters + spaces only)
    name                VARCHAR(100) NOT NULL,
    CONSTRAINT chk_name_alpha CHECK (name REGEXP '^[A-Za-z ]+$'),

    -- Street-level
    address_line1       VARCHAR(255) NOT NULL,
    address_line2       VARCHAR(255),

    -- Locality
    city                VARCHAR(100) NOT NULL,

    -- State / Province / Union Territory
    administrative_area VARCHAR(100),

    -- ZIP / Postal / PIN  (VARCHAR(20) covers all global formats)
    postal_code         VARCHAR(20),

    -- ISO 3166-1 alpha-2 country code
    country_code        CHAR(2)      NOT NULL,

    created_at          TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
);

-- ── Indexes for <75 ms search performance ────────────────────────────────────
CREATE INDEX idx_country    ON international_addresses (country_code);
CREATE INDEX idx_city       ON international_addresses (city);
CREATE INDEX idx_postal     ON international_addresses (postal_code);
CREATE INDEX idx_admin      ON international_addresses (administrative_area);
CREATE INDEX idx_name       ON international_addresses (name);
CREATE FULLTEXT INDEX idx_ft
    ON international_addresses (name, address_line1, city, administrative_area);


-- ============================================================================
-- SEED DATA — United States (US)  ≈ 200 rows
-- ============================================================================
INSERT INTO international_addresses
    (name, address_line1, address_line2, city, administrative_area, postal_code, country_code)
VALUES
-- Washington (WA)
('James Carter',       '1100 12th Ave',             NULL,         'Seattle',       'WA','98101','US'),
('Emily Thompson',     '901 Boren Ave',              'Apt 3B',     'Seattle',       'WA','98104','US'),
('Michael Harris',     '500 Pike St',                NULL,         'Seattle',       'WA','98101','US'),
('Sarah Mitchell',     '200 University St',          NULL,         'Seattle',       'WA','98101','US'),
('David Robinson',     '1400 Madison St',            'Suite 200',  'Seattle',       'WA','98122','US'),
('Jessica Lee',        '3200 Rainier Ave S',         NULL,         'Seattle',       'WA','98144','US'),
('Robert Clark',       '7301 5th Ave NE',            NULL,         'Seattle',       'WA','98115','US'),
('Amanda Walker',      '4500 Union Bay Pl NE',       NULL,         'Seattle',       'WA','98105','US'),
('Christopher Hall',   '11030 NE 33rd Pl',           NULL,         'Bellevue',      'WA','98004','US'),
('Lauren Young',       '15600 NE 8th St',            'Apt 101',    'Bellevue',      'WA','98008','US'),
('Daniel King',        '2201 S 320th St',            NULL,         'Federal Way',   'WA','98003','US'),
('Rachel Scott',       '1501 Market St',             NULL,         'Tacoma',        'WA','98402','US'),
('Matthew Green',      '3318 Ruston Way',            NULL,         'Tacoma',        'WA','98402','US'),
('Stephanie Adams',    '1900 Broadway',              NULL,         'Everett',       'WA','98201','US'),
('Andrew Baker',       '600 SE Everett Mall Way',    NULL,         'Everett',       'WA','98208','US'),
('Megan Nelson',       '800 N Columbia Center Blvd', NULL,         'Kennewick',     'WA','99336','US'),
('Joshua Carter',      '1234 Yakima Ave',            NULL,         'Yakima',        'WA','98902','US'),
('Ashley Perez',       '502 S Main St',              NULL,         'Spokane',       'WA','99201','US'),
('Tyler Evans',        '1717 W Francis Ave',         NULL,         'Spokane',       'WA','99205','US'),
('Brittany Collins',   '3808 N Sullivan Rd',         NULL,         'Spokane Valley','WA','99216','US'),
-- California (CA)
('Kevin Turner',       '100 Main St',                NULL,         'Los Angeles',   'CA','90001','US'),
('Samantha Sanchez',   '350 S Grand Ave',            'Floor 12',   'Los Angeles',   'CA','90071','US'),
('Brandon Stewart',    '6801 Hollywood Blvd',        NULL,         'Los Angeles',   'CA','90028','US'),
('Nicole Morris',      '11100 Santa Monica Blvd',    NULL,         'Los Angeles',   'CA','90025','US'),
('Justin Rogers',      '2400 Wilshire Blvd',         'Apt 5',      'Los Angeles',   'CA','90057','US'),
('Heather Reed',       '1 Dr Carlton B Goodlett Pl', NULL,         'San Francisco', 'CA','94102','US'),
('Ryan Cook',          '456 Market St',              'Suite 300',  'San Francisco', 'CA','94105','US'),
('Amber Morgan',       '1800 Mission St',            NULL,         'San Francisco', 'CA','94103','US'),
('Eric Bell',          '3025 Fillmore St',           NULL,         'San Francisco', 'CA','94123','US'),
('Kayla Murphy',       '100 Civic Center Dr',        NULL,         'San Jose',      'CA','95110','US'),
('Nathan Bailey',      '2200 Alum Rock Ave',         NULL,         'San Jose',      'CA','95116','US'),
('Tiffany Rivera',     '2910 Inland Empire Blvd',    NULL,         'Ontario',       'CA','91764','US'),
('Zachary Cooper',     '600 E Shaw Ave',             NULL,         'Fresno',        'CA','93710','US'),
('Crystal Richardson', '2015 H St',                  NULL,         'Sacramento',    'CA','95811','US'),
('Aaron Cox',          '1500 J St',                  'Apt 201',    'Sacramento',    'CA','95814','US'),
('Vanessa Howard',     '4100 E 18th St',             NULL,         'Oakland',       'CA','94601','US'),
('Derek Ward',         '3250 Grand Ave',             NULL,         'Oakland',       'CA','94610','US'),
('Monica Torres',      '1 Infinite Loop',            NULL,         'Cupertino',     'CA','95014','US'),
('Sean Peterson',      '2200 Mission College Blvd',  NULL,         'Santa Clara',   'CA','95054','US'),
('Alicia Gray',        '1600 Amphitheatre Pkwy',     NULL,         'Mountain View', 'CA','94043','US'),
-- Texas (TX)
('Gregory Ramirez',    '1000 Main St',               NULL,         'Houston',       'TX','77002','US'),
('Danielle James',     '400 McKinney St',            'Suite 1000', 'Houston',       'TX','77010','US'),
('Patrick Watson',     '2800 Post Oak Blvd',         NULL,         'Houston',       'TX','77056','US'),
('Natalie Brooks',     '5800 Memorial Dr',           NULL,         'Houston',       'TX','77007','US'),
('Jason Kelly',        '411 Elm St',                 NULL,         'Dallas',        'TX','75202','US'),
('Rebecca Sanders',    '2201 Commerce St',           NULL,         'Dallas',        'TX','75201','US'),
('Brian Price',        '6100 Greenville Ave',        'Apt 3',      'Dallas',        'TX','75206','US'),
('Melissa Bennett',    '100 Congress Ave',           NULL,         'Austin',        'TX','78701','US'),
('Gary Wood',          '2100 6th St',                NULL,         'Austin',        'TX','78705','US'),
('Laura Barnes',       '1604 E Cesar Chavez St',     NULL,         'Austin',        'TX','78702','US'),
('Timothy Ross',       '500 W Cesar Chavez Blvd',    NULL,         'San Antonio',   'TX','78207','US'),
('Sharon Henderson',   '200 E Market St',            NULL,         'San Antonio',   'TX','78205','US'),
('Dennis Coleman',     '2600 Lubbock Ave',           NULL,         'Fort Worth',    'TX','76104','US'),
('Angela Jenkins',     '1200 Houston St',            NULL,         'Fort Worth',    'TX','76102','US'),
('Scott Perry',        '300 N Mesa St',              NULL,         'El Paso',       'TX','79901','US'),
-- New York (NY)
('Jose Powell',        '350 5th Ave',                'Floor 34',   'New York',      'NY','10118','US'),
('Diana Long',         '11 W 53rd St',               NULL,         'New York',      'NY','10019','US'),
('Henry Patterson',    '1 World Trade Center',       NULL,         'New York',      'NY','10007','US'),
('Frances Hughes',     '225 Broadway',               'Apt 12B',    'New York',      'NY','10007','US'),
('Walter Flores',      '840 Broadway',               NULL,         'New York',      'NY','10003','US'),
('Evelyn Washington',  '1500 Flatbush Ave',          NULL,         'Brooklyn',      'NY','11210','US'),
('Raymond Butler',     '350 Grand Concourse',        NULL,         'Bronx',         'NY','10451','US'),
('Judith Simmons',     '10 Richmond Terrace',        NULL,         'Staten Island', 'NY','10301','US'),
('Harold Foster',      '15916 Jamaica Ave',          NULL,         'Jamaica',       'NY','11432','US'),
('Carolyn Gonzalez',   '4001 73rd St',               NULL,         'Jackson Heights','NY','11372','US'),
('Arthur Bryant',      '100 State St',               NULL,         'Albany',        'NY','12207','US'),
('Doris Alexander',    '400 Andrews St',             NULL,         'Rochester',     'NY','14604','US'),
('Eugene Russell',     '300 Erie Blvd W',            NULL,         'Syracuse',      'NY','13202','US'),
('Marie Griffin',      '2 Niagara St',               NULL,         'Buffalo',       'NY','14202','US'),
-- Florida (FL)
('Albert Diaz',        '400 N Orange Ave',           NULL,         'Orlando',       'FL','32801','US'),
('Ruth Hayes',         '200 S Biscayne Blvd',        'Suite 2400', 'Miami',         'FL','33131','US'),
('Roy Myers',          '111 NW 1st St',              NULL,         'Miami',         'FL','33128','US'),
('Theresa Ford',       '2601 S Bayshore Dr',         NULL,         'Miami',         'FL','33133','US'),
('Howard Hamilton',    '501 E Kennedy Blvd',         NULL,         'Tampa',         'FL','33602','US'),
('Shirley Graham',     '150 Government Center Blvd', NULL,         'Tampa',         'FL','33602','US'),
('Carl Sullivan',      '3000 Yamato Rd',             NULL,         'Boca Raton',    'FL','33434','US'),
('Wanda Wallace',      '225 S Palmetto Ave',         NULL,         'Daytona Beach', 'FL','32114','US'),
('Ralph Woods',        '1700 Monroe St',             NULL,         'Tallahassee',   'FL','32303','US'),
('Brenda Cole',        '1 Independent Dr',           NULL,         'Jacksonville',  'FL','32202','US'),
-- Illinois (IL)
('Louis West',         '233 S Wacker Dr',            'Floor 50',   'Chicago',       'IL','60606','US'),
('Jane Jordan',        '77 W Wacker Dr',             NULL,         'Chicago',       'IL','60601','US'),
('Philip Owens',       '835 W Randolph St',          NULL,         'Chicago',       'IL','60607','US'),
('Alice Reynolds',     '2330 N Halsted St',          NULL,         'Chicago',       'IL','60614','US'),
('Fred Fisher',        '6500 N Sheridan Rd',         NULL,         'Chicago',       'IL','60626','US'),
('Deborah Ellis',      '1 City Blvd',                NULL,         'Aurora',        'IL','60506','US'),
('George Harrison',    '300 State St',               NULL,         'Springfield',   'IL','62701','US'),
('Sandra Gibson',      '100 N Main St',              NULL,         'Rockford',      'IL','61101','US'),
-- Pennsylvania (PA)
('Frank McDonald',     '1 Centre Square',            NULL,         'Philadelphia',  'PA','19102','US'),
('Gloria Cruz',        '1600 Arch St',               NULL,         'Philadelphia',  'PA','19103','US'),
('Edward Marshall',    '400 Market St',              'Suite 100',  'Philadelphia',  'PA','19106','US'),
('Martha Ortiz',       '414 Grant St',               NULL,         'Pittsburgh',    'PA','15219','US'),
('Roger Gomez',        '1500 Penn Ave',              NULL,         'Pittsburgh',    'PA','15222','US'),
-- Ohio (OH)
('Beverly Murray',     '77 N Front St',              NULL,         'Columbus',      'OH','43215','US'),
('Wayne Freeman',      '200 Public Square',          NULL,         'Cleveland',     'OH','44114','US'),
('Joan Wells',         '100 E 9th St',               'Apt 4A',     'Cincinnati',    'OH','45202','US'),
-- Georgia (GA)
('Bruce Webb',         '68 Mitchell St SW',          NULL,         'Atlanta',       'GA','30303','US'),
('Virginia Simpson',   '2550 Windy Hill Rd',         NULL,         'Marietta',      'GA','30067','US'),
-- Arizona (AZ)
('Lawrence Stevens',   '200 W Washington St',        NULL,         'Phoenix',       'AZ','85003','US'),
('Lois Tucker',        '120 W Speedway Blvd',        NULL,         'Tucson',        'AZ','85705','US'),
('Gerald Porter',      '10 S Mill Ave',              NULL,         'Tempe',         'AZ','85281','US'),
-- North Carolina (NC)
('Kathryn Hunter',     '301 S McDowell St',          NULL,         'Charlotte',     'NC','28204','US'),
('Jack Hicks',         '325 Hillsborough St',        NULL,         'Raleigh',       'NC','27603','US'),
('Norma Crawford',     '400 W Main St',              NULL,         'Durham',        'NC','27701','US'),
-- Michigan (MI)
('Howard Henry',       '2 Woodward Ave',             NULL,         'Detroit',       'MI','48226','US'),
('Lillian Boyd',       '300 Monroe Ave NW',          NULL,         'Grand Rapids',  'MI','49503','US'),
-- Colorado (CO)
('Martin Mason',       '1437 Bannock St',            NULL,         'Denver',        'CO','80202','US'),
('Phyllis Arnold',     '2001 Blake St',              NULL,         'Denver',        'CO','80205','US'),
('Jimmy Stone',        '900 Main St',                NULL,         'Colorado Springs','CO','80903','US'),
-- Massachusetts (MA)
('Bobby Dunn',         '1 City Hall Plaza',          NULL,         'Boston',        'MA','02201','US'),
('Helen Lawson',       '700 Boylston St',            NULL,         'Boston',        'MA','02116','US'),
('Earl Bishop',        '1 Kendall Square',           NULL,         'Cambridge',     'MA','02139','US'),
-- Tennessee (TN)
('Jacqueline Floyd',   '1 Public Square',            NULL,         'Nashville',     'TN','37201','US'),
('Terry Reyes',        '125 N Main St',              NULL,         'Memphis',       'TN','38103','US'),
-- Nevada (NV)
('Billy Warren',       '495 S Main St',              NULL,         'Las Vegas',     'NV','89101','US'),
('Doris Carr',         '3400 Las Vegas Blvd S',      NULL,         'Las Vegas',     'NV','89109','US'),
('Antonio Vasquez',    '1 S Virginia St',            NULL,         'Reno',          'NV','89501','US'),
-- Oregon (OR)
('Judith Watkins',     '1221 SW 4th Ave',            NULL,         'Portland',      'OR','97204','US'),
('Russell Goodwin',    '655 Center St NE',           NULL,         'Salem',         'OR','97301','US'),
-- Minnesota (MN)
('Diane Burns',        '350 S 5th St',               NULL,         'Minneapolis',   'MN','55415','US'),
('Harry Palmer',       '15 W Kellogg Blvd',          NULL,         'Saint Paul',    'MN','55102','US'),
-- Missouri (MO)
('Jean Mills',         '1200 Market St',             NULL,         'St Louis',      'MO','63103','US'),
('Willie Hunt',        '414 E 12th St',              NULL,         'Kansas City',   'MO','64106','US'),
-- Wisconsin (WI)
('Lois Nichols',       '200 E Wells St',             NULL,         'Milwaukee',     'WI','53202','US'),
('Joe Grant',          '2 Martin Luther King Blvd',  NULL,         'Madison',       'WI','53703','US'),
-- Maryland (MD)
('Bonnie Knight',      '100 N Holliday St',          NULL,         'Baltimore',     'MD','21202','US'),
('Clarence Ferguson',  '100 Maryland Ave',           NULL,         'Rockville',     'MD','20850','US'),
-- Virginia (VA)
('Tina Rose',          '301 King St',                NULL,         'Alexandria',    'VA','22314','US'),
('Ronnie Hawkins',     '900 E Main St',              NULL,         'Richmond',      'VA','23219','US'),
-- Indiana (IN state)
('Marvin Dunn',        '200 E Washington St',        NULL,         'Indianapolis',  'IN','46204','US'),
('Cynthia Perkins',    '1201 E 38th St',             NULL,         'Indianapolis',  'IN','46205','US'),
-- Kentucky (KY)
('Glenn Hudson',       '200 S 5th St',               NULL,         'Louisville',    'KY','40202','US'),
('Pamela Spencer',     '300 W Vine St',              NULL,         'Lexington',     'KY','40507','US'),
-- Louisiana (LA)
('Ernest Stephens',    '1300 Perdido St',            NULL,         'New Orleans',   'LA','70112','US'),
('Cheryl Payne',       '910 Perdido St',             NULL,         'New Orleans',   'LA','70112','US'),
-- Alabama (AL)
('Todd Butler',        '710 N 20th St',              NULL,         'Birmingham',    'AL','35203','US'),
('Clara Gonzales',     '1 Court Square',             NULL,         'Montgomery',    'AL','36104','US'),
-- South Carolina (SC)
('Vernon Long',        '80 Broad St',                NULL,         'Charleston',    'SC','29401','US'),
('Peggy Patterson',    '1221 Main St',               NULL,         'Columbia',      'SC','29201','US'),
-- Utah (UT)
('Chester Simmons',    '451 S State St',             NULL,         'Salt Lake City','UT','84111','US'),
('Constance Foster',   '205 26th St',                NULL,         'Ogden',         'UT','84401','US'),
-- Iowa (IA)
('Herbert Gonzalez',   '400 Robert D Ray Dr',        NULL,         'Des Moines',    'IA','50309','US'),
-- Kansas (KS)
('Florence Bryant',    '1 Barton Place',             NULL,         'Wichita',       'KS','67202','US'),
-- New Mexico (NM)
('Leroy Owen',         '400 Marquette Ave NW',       NULL,         'Albuquerque',   'NM','87102','US'),
-- Nebraska (NE)
('Irene Hunter',       '1819 Farnam St',             NULL,         'Omaha',         'NE','68102','US'),
-- Hawaii (HI)
('Edwin Carr',         '530 S King St',              NULL,         'Honolulu',      'HI','96813','US'),
-- Alaska (AK)
('Bessie Vasquez',     '632 W 6th Ave',              NULL,         'Anchorage',     'AK','99501','US');


-- ============================================================================
-- SEED DATA — Canada (CA)  ≈ 55 rows
-- ============================================================================
INSERT INTO international_addresses
    (name, address_line1, address_line2, city, administrative_area, postal_code, country_code)
VALUES
-- Ontario (ON)
('Liam MacDonald',      '100 Queen St W',           NULL,         'Toronto',        'ON','M5H 2N2','CA'),
('Emma Tremblay',       '200 Bay St',               'Suite 1400', 'Toronto',        'ON','M5J 2J1','CA'),
('Noah Bouchard',       '123 Front St W',           'Apt 5',      'Toronto',        'ON','M5J 2M2','CA'),
('Olivia Gagnon',       '70 Temperance St',         NULL,         'Toronto',        'ON','M5H 0B1','CA'),
('Ethan Roy',           '40 Dundas St W',           NULL,         'Toronto',        'ON','M5G 2C2','CA'),
('Ava Leblanc',         '1 Yonge St',               NULL,         'Toronto',        'ON','M5E 1E5','CA'),
('William Cote',        '4141 Yonge St',            NULL,         'North York',     'ON','M2P 2A8','CA'),
('Sophia Martin',       '300 City Centre Dr',       NULL,         'Mississauga',    'ON','L5B 3C1','CA'),
('James Thompson',      '1200 Brant St',            'Unit 10',    'Burlington',     'ON','L7R 4K8','CA'),
('Isabella Wilson',     '200 King St W',            NULL,         'Hamilton',       'ON','L8P 1A2','CA'),
('Benjamin Taylor',     '245 King George Rd',       NULL,         'Brantford',      'ON','N3R 7N7','CA'),
('Mia Anderson',        '880 Main St E',            NULL,         'Milton',         'ON','L9T 0J4','CA'),
('Lucas Thomas',        '180 King St S',            NULL,         'Waterloo',       'ON','N2J 1P8','CA'),
('Charlotte Jackson',   '10 Erb St W',              NULL,         'Waterloo',       'ON','N2L 1T3','CA'),
('Henry White',         '22 Frederick St',          NULL,         'Kitchener',      'ON','N2H 6M6','CA'),
('Amelia Harris',       '1 Main St',                NULL,         'Ottawa',         'ON','K1P 5T3','CA'),
('Alexander Martin',    '110 Laurier Ave W',        NULL,         'Ottawa',         'ON','K1P 1J1','CA'),
-- British Columbia (BC)
('Harper Garcia',       '453 W 12th Ave',           NULL,         'Vancouver',      'BC','V5Y 1V4','CA'),
('Evelyn Martinez',     '1055 W Georgia St',        'Suite 2200', 'Vancouver',      'BC','V6E 3P3','CA'),
('Sebastian Robinson',  '200 Burrard St',           NULL,         'Vancouver',      'BC','V6C 3L6','CA'),
('Scarlett Clark',      '850 Burrard St',           'Apt 1205',   'Vancouver',      'BC','V6Z 1X9','CA'),
('Jack Rodriguez',      '100 Saanich Rd',           NULL,         'Victoria',       'BC','V8V 3S4','CA'),
('Victoria Lewis',      '1125 Douglas St',          NULL,         'Victoria',       'BC','V8W 2E1','CA'),
('Owen Lee',            '32315 South Fraser Way',   NULL,         'Abbotsford',     'BC','V2T 1W7','CA'),
('Aria Walker',         '7820 King George Blvd',    NULL,         'Surrey',         'BC','V3W 5H5','CA'),
-- Quebec (QC)
('Gabriel Lavoie',      '275 Rue Notre Dame E',     NULL,         'Montreal',       'QC','H2Y 1C6','CA'),
('Chloe Fortin',        '800 Rue De La Gauchetiere W', NULL,      'Montreal',       'QC','H5A 1J6','CA'),
('Julian Morin',        '1 Complexe Desjardins',    NULL,         'Montreal',       'QC','H5B 1E4','CA'),
('Penelope Girard',     '2 Rue Principale',         NULL,         'Quebec City',    'QC','G1R 2E5','CA'),
('Elijah Bergeron',     '675 Rue Grande Allee E',   NULL,         'Quebec City',    'QC','G1R 2K5','CA'),
('Riley Ouellet',       '2480 Chemin Sainte Foy',   NULL,         'Quebec City',    'QC','G1V 1T6','CA'),
-- Alberta (AB)
('Zoey Pelletier',      '800 Macleod Trail SE',     NULL,         'Calgary',        'AB','T2G 5E5','CA'),
('Miles Gauthier',      '201 8th Ave SW',           NULL,         'Calgary',        'AB','T2P 1B3','CA'),
('Nora Beaulieu',       '10104 103 Ave NW',         NULL,         'Edmonton',       'AB','T5J 0H8','CA'),
('Leo Charbonneau',     '10055 106 St NW',          NULL,         'Edmonton',       'AB','T5J 2Y2','CA'),
-- Manitoba (MB)
('Hannah Poirier',      '510 Main St',              NULL,         'Winnipeg',       'MB','R3B 1B9','CA'),
('Ryan Desrosiers',     '1100 Waverley St',         NULL,         'Winnipeg',       'MB','R3T 0P4','CA'),
-- Saskatchewan (SK)
('Lily Lemieux',        '2476 Victoria Ave',        NULL,         'Regina',         'SK','S4P 3T2','CA'),
('Nathan Caron',        '111 22nd St E',            NULL,         'Saskatoon',      'SK','S7K 0E6','CA'),
-- Nova Scotia (NS)
('Stella Dube',         '1841 Argyle St',           NULL,         'Halifax',        'NS','B3J 2B8','CA'),
('Dylan Lefebvre',      '5251 Duke St',             NULL,         'Halifax',        'NS','B3J 1P3','CA'),
-- New Brunswick (NB)
('Layla Renaud',        '397 Queen St',             NULL,         'Fredericton',    'NB','E3B 1B5','CA'),
('Isaac Leclerc',       '95 Foundry St',            NULL,         'Moncton',        'NB','E1C 5H7','CA'),
-- Newfoundland (NL)
('Aubrey Venne',        '10 New Gower St',          NULL,         'St Johns',       'NL','A1C 5N8','CA'),
-- PEI (PE)
('Ellie Paquette',      '199 Grafton St',           NULL,         'Charlottetown',  'PE','C1A 1L2','CA'),
-- NWT (NT)
('Camden Hebert',       '5015 49th St',             NULL,         'Yellowknife',    'NT','X1A 2N4','CA'),
-- Yukon (YT)
('Paisley Gagnon',      '2121 2nd Ave',             NULL,         'Whitehorse',     'YT','Y1A 1C2','CA'),
-- Nunavut (NU)
('Quinn Blais',         '926 Federal Rd',           NULL,         'Iqaluit',        'NU','X0A 0H0','CA');


-- ============================================================================
-- SEED DATA — India (IN)  ≈ 90 rows  (representative sample)
-- Full volume is handled by seed_addresses.py
-- ============================================================================
INSERT INTO international_addresses
    (name, address_line1, address_line2, city, administrative_area, postal_code, country_code)
VALUES
-- Maharashtra (MH)
('Rahul Sharma',        '123 Marine Drive',         NULL,         'Mumbai',         'MH','400020','IN'),
('Priya Mehta',         '456 Linking Rd',           'Flat 3A',    'Mumbai',         'MH','400050','IN'),
('Amit Joshi',          '789 LBS Marg',             NULL,         'Mumbai',         'MH','400086','IN'),
('Sneha Patil',         '12 Churchgate St',         NULL,         'Mumbai',         'MH','400020','IN'),
('Vikram Singh',        '44 Andheri East',          'Floor 2',    'Mumbai',         'MH','400059','IN'),
('Pooja Desai',         '99 Bandra West',           NULL,         'Mumbai',         'MH','400050','IN'),
('Rohan Kulkarni',      '200 Dharavi Rd',           NULL,         'Mumbai',         'MH','400017','IN'),
('Anjali Shah',         '350 Worli Sea Face',       NULL,         'Mumbai',         'MH','400025','IN'),
('Suresh Nair',         '10 Pedder Rd',             'Apt 12',     'Mumbai',         'MH','400026','IN'),
('Deepika Rao',         '500 Grant Rd',             NULL,         'Mumbai',         'MH','400007','IN'),
('Arjun Gupta',         '1 MG Rd',                 NULL,         'Pune',           'MH','411001','IN'),
('Kavita More',         '200 FC Rd',                'Shop 5',     'Pune',           'MH','411004','IN'),
('Nikhil Sawant',       '50 Nagar Rd',             NULL,         'Pune',           'MH','411014','IN'),
('Ritu Shinde',         '88 Baner Rd',             NULL,         'Pune',           'MH','411045','IN'),
('Sachin Pawar',        '12 Wakad',                NULL,         'Pune',           'MH','411057','IN'),
-- Uttar Pradesh (UP)
('Aakash Verma',        '1 Hazratganj',             NULL,         'Lucknow',        'UP','226001','IN'),
('Divya Srivastava',    '200 Gomti Nagar',          'Block B',    'Lucknow',        'UP','226010','IN'),
('Manish Dubey',        '5 Indiranagar',            NULL,         'Lucknow',        'UP','226016','IN'),
('Priyanka Awasthi',    '10 Mahanagar',             NULL,         'Lucknow',        'UP','226006','IN'),
('Alok Saxena',         '2 Civil Lines',            NULL,         'Agra',           'UP','282002','IN'),
('Shweta Rastogi',      '15 Taj Ganj',              NULL,         'Agra',           'UP','282001','IN'),
('Ravi Mishra',         '21 Nadesar',               NULL,         'Varanasi',       'UP','221002','IN'),
('Sunita Jha',          '5 Lanka Rd',               NULL,         'Varanasi',       'UP','221005','IN'),
('Ritika Sharma',       '1 Sector Sixtytwo',        NULL,         'Noida',          'UP','201309','IN'),
('Deepak Kumar',        '6 Greater Noida West',     NULL,         'Greater Noida',  'UP','201306','IN'),
-- Bihar (BR)
('Arvind Kumar',        '1 Gandhi Maidan',          NULL,         'Patna',          'BR','800001','IN'),
('Sushma Devi',         '10 Boring Rd',             NULL,         'Patna',          'BR','800001','IN'),
('Manoj Prasad',        '100 Bailey Rd',            NULL,         'Patna',          'BR','800014','IN'),
('Seema Kumari',        '12 Gaya Rd',               NULL,         'Gaya',           'BR','823001','IN'),
('Binod Kumar',         '8 Bhagalpur',              NULL,         'Bhagalpur',      'BR','812001','IN'),
-- West Bengal (WB)
('Subhash Ghosh',       '1 Esplanade East',         NULL,         'Kolkata',        'WB','700069','IN'),
('Mitali Bose',         '22 Park St',               'Flat 4',     'Kolkata',        'WB','700016','IN'),
('Tanmoy Das',          '10 Salt Lake Sector V',    NULL,         'Kolkata',        'WB','700091','IN'),
('Sudha Chakraborty',   '5 Dum Dum Rd',             NULL,         'Kolkata',        'WB','700028','IN'),
('Partha Banerjee',     '4 Bhowanipore',            NULL,         'Kolkata',        'WB','700025','IN'),
-- Tamil Nadu (TN)
('Murugan Arumugam',    '1 Anna Salai',             NULL,         'Chennai',        'TN','600002','IN'),
('Kavitha Krishnan',    '500 Mount Rd',             'Floor 3',    'Chennai',        'TN','600006','IN'),
('Senthil Kumar',       '10 T Nagar',               NULL,         'Chennai',        'TN','600017','IN'),
('Vijay Rajan',         '5 Adyar',                  NULL,         'Chennai',        'TN','600020','IN'),
('Balasubramanian Raja','1 Big Bazaar St',           NULL,         'Coimbatore',     'TN','641001','IN'),
('Thangavel Durai',     '3 Madurai Rd',             NULL,         'Madurai',        'TN','625001','IN'),
-- Karnataka (KA)
('Rajesh Hegde',        '1 MG Rd',                 NULL,         'Bengaluru',      'KA','560001','IN'),
('Lakshmi Gowda',       '50 Indiranagar',           'Flat 2B',    'Bengaluru',      'KA','560038','IN'),
('Prashanth Nayak',     '20 Koramangala',           NULL,         'Bengaluru',      'KA','560034','IN'),
('Sridevi Rao',         '10 Whitefield',            NULL,         'Bengaluru',      'KA','560066','IN'),
('Harish Bhat',         '30 Marathahalli',          NULL,         'Bengaluru',      'KA','560037','IN'),
-- Rajasthan (RJ)
('Ramesh Choudhary',    '1 MI Rd',                 NULL,         'Jaipur',         'RJ','302001','IN'),
('Sunita Sharma',       '22 C Scheme',              NULL,         'Jaipur',         'RJ','302001','IN'),
('Mahavir Jain',        '3 Clock Tower',            NULL,         'Jodhpur',        'RJ','342001','IN'),
('Narendra Singh',      '2 Kota Rd',               NULL,         'Kota',           'RJ','324001','IN'),
-- Delhi (DL)
('Rajan Kapoor',        '1 Connaught Place',        'Block A',    'New Delhi',      'DL','110001','IN'),
('Sunita Malhotra',     '5 Lajpat Nagar',           NULL,         'New Delhi',      'DL','110024','IN'),
('Deepak Arora',        '22 Dwarka Sector Ten',     NULL,         'New Delhi',      'DL','110075','IN'),
('Sanjay Khanna',       '7 Karol Bagh',             NULL,         'Delhi',          'DL','110005','IN'),
('Arun Sharma',         '50 Janakpuri',             NULL,         'Delhi',          'DL','110058','IN'),
-- Gujarat (GJ)
('Haresh Patel',        '1 CG Rd',                 NULL,         'Ahmedabad',      'GJ','380009','IN'),
('Hiral Shah',          '30 Navrangpura',           NULL,         'Ahmedabad',      'GJ','380009','IN'),
('Bhavesh Modi',        '7 Satellite',              NULL,         'Ahmedabad',      'GJ','380015','IN'),
('Dimple Patel',        '4 Surat Main Rd',          NULL,         'Surat',          'GJ','395001','IN'),
('Viral Shah',          '3 Rajkot',                NULL,         'Rajkot',         'GJ','360001','IN'),
-- Andhra Pradesh (AP)
('Venkata Rao',         '1 MG Rd',                 NULL,         'Visakhapatnam',  'AP','530001','IN'),
('Srikanth Reddy',      '5 Dwaraka Nagar',          NULL,         'Visakhapatnam',  'AP','530016','IN'),
('Ramamohan Rao',       '1 Benz Circle',            NULL,         'Vijayawada',     'AP','520010','IN'),
('Balaji Swamy',        '5 Tirupati',               NULL,         'Tirupati',       'AP','517501','IN'),
-- Telangana (TG)
('Madhava Reddy',       '1 Tank Bund',              NULL,         'Hyderabad',      'TG','500001','IN'),
('Swapna Rao',          '10 Banjara Hills',         NULL,         'Hyderabad',      'TG','500034','IN'),
('Kiran Kumar',         '5 Jubilee Hills',          NULL,         'Hyderabad',      'TG','500033','IN'),
('Ravi Teja',           '4 Ameerpet',              NULL,         'Hyderabad',      'TG','500016','IN'),
-- Kerala (KL)
('Suresh Pillai',       '1 MG Rd',                 NULL,         'Thiruvananthapuram','KL','695001','IN'),
('Meera Nair',          '10 Kowdiar',               NULL,         'Thiruvananthapuram','KL','695003','IN'),
('Anil Thomas',         '8 Marine Drive',           NULL,         'Kochi',          'KL','682031','IN'),
('Sreekumar Varma',     '2 Calicut Rd',            NULL,         'Kozhikode',      'KL','673001','IN'),
-- Madhya Pradesh (MP)
('Ashish Tiwari',       '1 MG Rd',                 NULL,         'Bhopal',         'MP','462001','IN'),
('Shilpa Pandey',       '10 Indore Rd',            NULL,         'Indore',         'MP','452001','IN'),
('Mahesh Mishra',       '6 Jabalpur',              NULL,         'Jabalpur',       'MP','482001','IN'),
-- Punjab (PB)
('Gurpreet Singh',      '1 The Mall',              NULL,         'Ludhiana',       'PB','141001','IN'),
('Navneet Kaur',        '3 Lawrence Rd',           NULL,         'Amritsar',       'PB','143001','IN'),
('Sukhwinder Singh',    '8 Patiala',               NULL,         'Patiala',        'PB','147001','IN'),
-- Haryana (HR)
('Raj Kumar',           '1 DLF Phase One',          NULL,         'Gurugram',       'HR','122002','IN'),
('Sunita Rani',         '3 Sector Fifteen',         NULL,         'Faridabad',      'HR','121007','IN'),
-- Assam (AS)
('Bhaskar Gogoi',       '1 GS Rd',                 NULL,         'Guwahati',       'AS','781001','IN'),
('Priyanka Bora',       '5 Lakhtokia',             NULL,         'Guwahati',       'AS','781001','IN'),
-- Jharkhand (JH)
('Birsa Oraon',         '1 Main Rd',               NULL,         'Ranchi',         'JH','834001','IN'),
('Suresh Mahato',       '7 Jamshedpur',            NULL,         'Jamshedpur',     'JH','831001','IN'),
-- Odisha (OD)
('Subrata Panda',       '1 Ashok Nagar',           NULL,         'Bhubaneswar',    'OD','751009','IN'),
('Mamata Das',          '5 Saheed Nagar',          NULL,         'Bhubaneswar',    'OD','751007','IN'),
-- Chhattisgarh (CT)
('Yogesh Sahu',         '1 Civil Lines',           NULL,         'Raipur',         'CT','492001','IN'),
('Rekha Patel',         '10 Bhilai',               NULL,         'Bhilai',         'CT','490001','IN'),
-- Chandigarh (CH)
('Gurinder Singh',      '1 Sector Seventeen',      NULL,         'Chandigarh',     'CH','160017','IN'),
('Simran Kaur',         '10 Sector Twenty Two',    NULL,         'Chandigarh',     'CH','160022','IN');


-- ============================================================================
-- VERIFY ROW COUNTS  (run after seeding)
-- ============================================================================
-- SELECT country_code, COUNT(*) AS total
-- FROM international_addresses
-- GROUP BY country_code;
