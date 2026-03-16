import os
from dotenv import load_dotenv
from fastapi import FastAPI, Query, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from typing import Optional
from dal.address_dal import AddressDAL
from dal.config_dal import ConfigDAL

load_dotenv()

address_dal = AddressDAL()
config_dal = ConfigDAL()


def _build_formatted_address(address: dict, config: list) -> str:
    """
    Render a verified address record into a country-specific multi-line string
    using the field_order from address_format_config rows.
    Falls back to a simple comma-joined string if no config is found.
    """
    if not config:
        parts = [
            address.get("street_number", ""),
            address.get("street_name", ""),
            address.get("city", ""),
            address.get("administrative_area", ""),
            address.get("postal_code", ""),
            address.get("country_code", ""),
        ]
        return ", ".join(p for p in parts if p)

    # Group into a multi-line format: street on line 1, locality on line 2, country on line 3
    street = f"{address.get('street_number', '')} {address.get('street_name', '')}".strip()
    locality = ", ".join(f for f in [
        address.get("city"),
        address.get("administrative_area"),
        address.get("postal_code"),
    ] if f)
    country = address.get("country_code", "")
    return "\n".join(line for line in [street, locality, country] if line)


app = FastAPI(
    title="Address Search and Verification API",
    description="""
        API for address search and verification built for CPSC-5200-02-Team4 at Seattle University.

        ## Countries & Administrative Areas
        - `GET /v1/countries` — list all available countries
        - `GET /v1/countries/{country}/admin_areas` — list states/provinces for a country
        - `GET /v1/admin_areas/{admin_area}/cities` — list cities for a state/province

        ## Address Search
        `GET /v1/address` — paginated search across all addresses. All parameters are optional
        and support partial matching. Any combination may be used to narrow results.

        | Parameter    | Matches against                   |
        |-------------|-----------------------------------|
        | name        | name column (prefix match)        |
        | address     | street, city, area (FULLTEXT)     |
        | countries   | comma-separated country codes|
        | country     | ISO 2-letter country code    |
        | admin_area  | state / province name        |
        | city        | city name                    |
        | postal_code | ZIP / postal code / PIN      |

        Supports `limit` (default 25, max 100) and `offset` for pagination.

        ## Address Verification
        `GET /v1/address/verify` — verify that a complete, exact address exists in the database.
        Returns `status: verified` with the address rendered in the country-specific format,
        or `status: unverified` if no unique match is found.
    """,
    version="1.0.0",
    contact={
        "name": "CPSC-5200-02-Team4",
        "url": "https://github.com/AJ199/CPSC-5200-02-Team4",
    },
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=[os.getenv("ALLOWED_ORIGIN", "http://localhost:5173")],
    allow_methods=["GET"],
    allow_headers=["*"],
)

@app.get("/v1/countries")
def get_countries():
    """
    Get all distinct country codes present in the database.
    """
    return {"countries": address_dal.get_countries()}

@app.get("/v1/countries/{country}/admin_areas")
def get_admin_areas(country: str):
    """
    Get all distinct administrative areas (states, provinces, etc.) for a country.
    """
    return {"admin_areas": address_dal.get_admin_areas(country)}

@app.get("/v1/admin_areas/{admin_area}/cities")
def get_cities(admin_area: str):
    """
    Get all distinct cities for an administrative area.
    """
    return {"cities": address_dal.get_cities(admin_area)}

@app.get("/v1/streets")
def get_streets(
    country: str = Query(..., description="ISO 2-letter country code"),
    admin_area: str = Query(..., description="Administrative area name"),
    city: str = Query(..., description="City name"),
):
    """
    Get all distinct street names for a given country, administrative area, and city.
    Used to populate the street name dropdown on the address entry form.
    """
    return {"streets": address_dal.get_street_names(country, admin_area, city)}

@app.get("/v1/streets/numbers")
def get_street_numbers(
    country: str = Query(..., description="ISO 2-letter country code"),
    admin_area: str = Query(..., description="Administrative area name"),
    city: str = Query(..., description="City name"),
    street_name: str = Query(..., description="Street name"),
):
    """
    Get all distinct street numbers for a given street.
    Used to populate the street number dropdown on the address entry form.
    """
    return {"street_numbers": address_dal.get_street_numbers(country, admin_area, city, street_name)}


@app.get("/v1/address")
def get_address(
    name: Optional[str] = Query(default=None, description="Partial name — prefix matched against the name column (e.g. 'Ja' matches 'James', 'Jane')"),
    address: Optional[str] = Query(default=None, description="Partial address text — FULLTEXT matched across street, city, and administrative area"),
    countries: Optional[str] = Query(default=None, description="Comma-separated ISO country codes to restrict free-text results (e.g. US,CA)"),
    country: Optional[str] = Query(default=None, description="Exact ISO country code filter — used for dropdown population"),
    admin_area: Optional[str] = Query(default=None, description="Exact administrative area name filter — used for dropdown population"),
    city: Optional[str] = Query(default=None, description="Exact city name filter — used for dropdown population"),
    postal_code: Optional[str] = Query(default=None, description="Exact postal code filter"),
    limit: int = Query(default=25, ge=1, le=100, description="Number of results to return (max 100)"),
    offset: int = Query(default=0, ge=0, description="Number of results to skip"),
):
    """
    Search for addresses. Supports two modes, combinable in a single request:

    **Free-text search** (verification form / search UI):
    - `name` — prefix match on name column (e.g. `Ja` matches "James", "Jane")
    - `address` — partial address text matched across street, city, and administrative area
    - `countries` — optional comma-separated country filter (e.g. `US,CA,IN`)

    **Exact filters** (address entry form dropdown population):
    - `country`, `admin_area`, `city`, `postal_code` — exact match on each field

    Both modes can be combined. Returns a paginated list.
    """
    if not any([name, address, countries, country, admin_area, city, postal_code]):
        raise HTTPException(status_code=400, detail="At least one search parameter is required.")

    country_ids = [c.strip().upper() for c in countries.split(",")] if countries else []

    result = address_dal.search(
        name=name,
        address_text=address,
        country_ids=country_ids,
        country_code=country,
        admin_area=admin_area,
        city=city,
        postal_code=postal_code,
        limit=limit,
        offset=offset,
    )

    return {
        "data": result["data"],
        "total": result["total"],
        "limit": limit,
        "offset": offset
    }


@app.get("/v1/address/verify")
def verify_address(
    country: str = Query(..., description="ISO 2-letter country code (e.g. US, CA, IN)"),
    admin_area: str = Query(..., description="State, province, or administrative area name"),
    city: str = Query(..., description="City name"),
    street_name: str = Query(..., description="Street name"),
    street_number: str = Query(..., description="Street number"),
    postal_code: Optional[str] = Query(default=None, description="ZIP / postal code / PIN — omit to auto-resolve"),
):
    """
    Verify that a complete address exists in the database.

    All parameters are required except `postal_code`. Omitting `postal_code`
    enables the frontend to auto-resolve it: if all matching records share one
    postal code, it is returned in the response for auto-population.

    Returns `status: verified` with the address formatted according to the
    country-specific template. Returns `status: unverified` if zero or more
    than one record matches.
    """
    matches = address_dal.verify(
        country_code=country,
        administrative_area=admin_area,
        city=city,
        street_name=street_name,
        street_number=street_number,
        postal_code=postal_code,
    )

    if len(matches) != 1:
        result = {"status": "unverified", "count": len(matches)}
        postal_codes = {m["postal_code"] for m in matches if m.get("postal_code")}
        if len(postal_codes) == 1:
            result["postal_code"] = postal_codes.pop()
        return result

    address = matches[0]
    config = config_dal.get_config(country)
    formatted = _build_formatted_address(address, config)

    return {
        "status": "verified",
        "address": address,
        "formatted_address": formatted,
    }
