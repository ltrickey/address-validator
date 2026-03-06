from fastapi import FastAPI
from fastapi.responses import JSONResponse
from typing import Optional


app = FastAPI(
    title="API for Address Search",
    description="""
        API for Address Search as part of the Team Project 
        CPSC-5200-02-Team4 for Seattle University.

        Includes the following endpoints:
        - GET /v1/address
            Search for an address in the address table. 
            Optional query parameters should match the columns in the address table.
            - name: name
            - addressLine1: address_line1
            - addressLine2: address_line2
            - city: city_name
            - administrativeArea: administrative_area_name
            - countryCode: country_code
            - postalCode: postal_code

            The API will return a list of addresses that match the query parameters.
        # Countries
GET v1/countries
# Administrative areas (states, provinces, etc.)
GET v1/countries/{country_id}/admin_areas

# Cities
GET v1/admin_areas/{admin_area_id}/cities

# Streets — flattened with filters
GET v2/streets?country_id=US&admin_area_id=WA&city_id=seattle
GET v2/streets?postal_code=98101

# Full address lookup
GET /addresses?country_id=US&admin_area_id=WA&city_id=seattle&street=main
    """,
    version="1.0.0",
    contact={
        "name": "CPSC-5200-02-Team4",
        "url": "https://github.com/AJ199/CPSC-5200-02-Team4",
    },
)

@app.get("/v1/countries")
def get_countries():
    """
    Get all countries.
    """
    return {"countries": "all"}

@app.get("/v1/countries/{country_id}/admin_areas")
def get_admin_areas(country_id: str):
    """
    Get all administrative areas for a specific country.
    """
    return {"admin_areas": "all"}

@app.get("/v1/admin_areas/{admin_area_id}/cities")
def get_cities(admin_area_id: str):
    """
    Get all cities for a specific administrative area.
    """
    return {"cities": "all"}

# Streets — flattened with filters.  Takes optional postal code
@app.get("/v2/streets")
def get_streets(country_id: Optional[str] = None,
    admin_area_id: Optional[str] = None,
    city_id: Optional[str] = None,
    postal_code: Optional[str] = None,
):
    """
    Get all streets for a specific country, administrative area, and city.
    """
    return {"streets": "all"}



@app.get("/v1/address")
def get_address(
    name: Optional[str] = None,
    address_line1: Optional[str] = None,
    address_line2: Optional[str] = None,
    city_id: Optional[str] = None,    
    admin_area_id: Optional[str] = None,
    country_id: Optional[str] = None,   #TODO: could also be list of countries
    postal_code: Optional[str] = None,
):
    """
    Query for a list of addresses that match the query parameters.
    """
    parts = [p for p in [name, address_line1, address_line2, city_id, admin_area_id, country_id, postal_code] if p]
    return {"address": " ".join(parts)}