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
//TODO: Update API config based on additional calls for /admin_area, city, street
// TODO: how handle pagination DO IT AT API LEVEL

https://fastapi.tiangolo.com/tutorial/sql-databases/
https://uriyyo-fastapi-pagination.netlify.app/

## Running Locally

## Testing

## API Design
These are our publically available endpints for our front end client


1. Get Country Configuration 

GET /config/{countryName}

Description - Returns the address format configuration for a specific country. This enables the UI to dynamically render the correct address form.


Example Request - GET /api/v1/config/USA


Response - 200 OK
{
  "country": "USA",
  "fields": [
   {
"generic_field_name": "addressLine1", 
“display_label”: “Street Address”, 
“display_order”: 1, 
“is_required”: true, 
“input_type”: “text”, 
“placeholder”: “123 Main St”,
“validation_pattern”: NULL,
“validation_message”: NULL, 
“max_length”: 255
   },
   {
"generic_field_name": "addressLine2", 
“display_label”: “Apt / Suite / Unit”, 
“display_order”: 2, 
“is_required”: false, 
“input_type”: “text”, 
“placeholder”: “Apt 4B”,
“validation_pattern”: NULL,
“validation_message”: NULL, 
“max_length”: 255
     },
    {
"generic_field_name": "'city'", 
“display_label”: “City”, 
“display_order”: 3, 
“is_required”: true, 
“input_type”: “text”, 
“placeholder”: “Seattle”,
“validation_pattern”: NULL,
“validation_message”: NULL, 
“max_length”: 100
     },
    {
"generic_field_name": “administrative_area”, 
“display_label”: “'State'”, 
“display_order”: 4, 
“is_required”: true, 
“input_type”: “select”, #indicates drop down menu 
“placeholder”: NULL,
“validation_pattern”: NULL,
“validation_message”: “Please select a state”, 
“max_length”: NULL
     },
    {
"generic_field_name": “postal_code”, 
“display_label”: “Zip Code”, 
“display_order”: 5, 
“is_required”: true, 
“input_type”: “text”,
“placeholder”: “98101”,
“validation_pattern”: “^\\d{5}(-\\d{4})?$”,
“validation_message”: 'Enter a valid ZIP (e.g. 98101 or 98101-1234)', 
“max_length”: 10
     },
 	 ],
}


Error Responses:
Status
Meaning
404
Country configuration not found
400
Invalid country name



2. Search Addresses

GET /address

Description - Searches addresses using flexible query parameters. Supports country specific and cross country lookup.


Example Requests
Search by country
GET /api/v1/address?country=USA
Search by name + country
GET /api/v1/address?country=USA&name=John
Cross country search
GET /api/v1/address?postalCode=98101

Response - 200 OK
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


Status
Meaning
400
No search parameters provided
404
No matching addresses
500
Internal server error


