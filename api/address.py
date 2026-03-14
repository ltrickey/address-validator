from fastapi import FastAPI, Query, HTTPException
from fastapi.responses import JSONResponse
from typing import Optional
from dal.address_dal import AddressDAL

address_dal = AddressDAL()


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


@app.get("/v1/address")
def get_address(
    name: Optional[str] = None,
    address_line1: Optional[str] = None,
    address_line2: Optional[str] = None,
    city_id: Optional[str] = None,
    admin_area_id: Optional[str] = None,
    country_id: Optional[str] = None,   #TODO: could also be list of countries
    postal_code: Optional[str] = None,
    limit: int = Query(default=25, ge=1, le=100, description="Number of results to return (max 100)"),
    offset: int = Query(default=0, ge=0, description="Number of results to skip"),
):
    """
    Query for a list of addresses that match the query parameters.

    Pagination:
    - limit: number of results per page (default 25, max 100)
    - offset: number of results to skip (default 0)

    DAL contract: the API will pass `limit` and `offset` as integers directly to the
    DAL search method. The DAL is responsible for applying these to the underlying query
    (e.g. SQL LIMIT/OFFSET) and returning a dict with:
        {
            "data": list[Address],   # the page of results
            "total": int             # total matching rows (for client-side paging math)
        }
    The API will not re-validate or transform these values before passing them.
    """
    parts = [p for p in [name, address_line1, address_line2, city_id, admin_area_id, country_id, postal_code] if p]

    # TODO: replace with DAL call, e.g.:
    #   result = address_dal.search(filters=parts, limit=limit, offset=offset)
    #   return {"data": result["data"], "total": result["total"], "limit": limit, "offset": offset}

    result = address_dal.search(parts, limit, offset)

    return {
    "data": result["data"],
    "total": result["total"],
    "limit": limit,
    "offset": offset
    }