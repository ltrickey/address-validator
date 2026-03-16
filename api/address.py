import os
from dotenv import load_dotenv
from fastapi import FastAPI, Query, HTTPException, Path
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from typing import Optional, List
from dal.address_dal import AddressDAL
from dal.config_dal import ConfigDAL

load_dotenv()

address_dal = AddressDAL()
config_dal = ConfigDAL()


# ---------------------------------------------------------------------------
# Response models — define the shape of every endpoint's 200 response so
# FastAPI can include a real schema in the generated OpenAPI spec.
# ---------------------------------------------------------------------------

class AddressRecord(BaseModel):
    name: Optional[str] = Field(None, description="Name associated with the address (person, business, etc.).", examples=["Jane Doe"])
    street_number: Optional[str] = Field(None, description="Street number, including any unit suffix.", examples=["123"])
    street_name: Optional[str] = Field(None, description="Street name.", examples=["Pike St"])
    city: Optional[str] = Field(None, description="City name.", examples=["Seattle"])
    administrative_area: Optional[str] = Field(None, description="State, province, or administrative area name.", examples=["Washington"])
    country_code: Optional[str] = Field(None, description="ISO 2-letter country code.", examples=["US"])
    postal_code: Optional[str] = Field(None, description="ZIP / postal code / PIN.", examples=["98101"])


class CountriesResponse(BaseModel):
    countries: List[str] = Field(..., description="Sorted list of ISO 2-letter country codes available in the database.", examples=[["CA", "IN", "US"]])


class AdminAreasResponse(BaseModel):
    admin_areas: List[str] = Field(..., description="Sorted list of administrative area names for the given country.", examples=[["California", "Texas", "Washington"]])


class CitiesResponse(BaseModel):
    cities: List[str] = Field(..., description="Sorted list of city names within the given administrative area.", examples=[["Bellevue", "Seattle", "Tacoma"]])


class StreetsResponse(BaseModel):
    streets: List[str] = Field(..., description="Sorted list of distinct street names in the specified city.", examples=[["1st Ave", "Broadway", "Pike St"]])


class StreetNumbersResponse(BaseModel):
    street_numbers: List[str] = Field(..., description="Sorted list of distinct street numbers on the specified street.", examples=[["100", "101", "102", "103"]])


class PaginatedAddressResponse(BaseModel):
    data: List[AddressRecord] = Field(..., description="Address records for this page.")
    total: int = Field(..., description="Total number of matching records across all pages.", examples=[42])
    limit: int = Field(..., description="Maximum number of records returned per page.", examples=[25])
    offset: int = Field(..., description="Number of records skipped before this page.", examples=[0])


class VerifyResponse(BaseModel):
    status: str = Field(..., description="`verified` — address was uniquely matched; `unverified` — zero or multiple records matched.", examples=["verified"])
    count: Optional[int] = Field(None, description="Number of matching records found. Present only when `status` is `unverified`.", examples=[0])
    address: Optional[AddressRecord] = Field(None, description="The matched address record. Present only when `status` is `verified`.")
    formatted_address: Optional[str] = Field(None, description="Address rendered in the country-specific multi-line format. Present only when `status` is `verified`.", examples=["123 Pike St\nSeattle, WA 98101\nUS"])
    postal_code: Optional[str] = Field(None, description="Auto-resolved postal code. Present when `postal_code` was omitted from the request and all matching records share a single postal code.", examples=["98101"])


class ErrorResponse(BaseModel):
    detail: str = Field(..., description="Human-readable description of the error.", examples=["At least one search parameter is required."])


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

@app.get("/v1/countries", response_model=CountriesResponse)
def get_countries():
    """
    Get all distinct country codes present in the database.
    """
    return {"countries": address_dal.get_countries()}

@app.get(
    "/v1/countries/{country}/admin_areas",
    response_model=AdminAreasResponse,
    responses={404: {"model": ErrorResponse, "description": "No administrative areas found for the given country code."}},
)
def get_admin_areas(
    country: str = Path(..., description="ISO 2-letter country code (e.g. `US`, `CA`, `IN`).", examples=["US"]),
):
    """
    Get all distinct administrative areas (states, provinces, etc.) for a country.
    """
    return {"admin_areas": address_dal.get_admin_areas(country)}

@app.get(
    "/v1/admin_areas/{admin_area}/cities",
    response_model=CitiesResponse,
    responses={404: {"model": ErrorResponse, "description": "No cities found for the given administrative area."}},
)
def get_cities(
    admin_area: str = Path(..., description="Administrative area name as returned by `GET /v1/countries/{country}/admin_areas`.", examples=["Washington"]),
):
    """
    Get all distinct cities for an administrative area.
    """
    return {"cities": address_dal.get_cities(admin_area)}

@app.get(
    "/v1/streets",
    response_model=StreetsResponse,
    responses={404: {"model": ErrorResponse, "description": "No streets found for the given location."}},
)
def get_streets(
    country: str = Query(..., description="ISO 2-letter country code (e.g. `US`, `CA`, `IN`).", examples=["US"]),
    admin_area: str = Query(..., description="Administrative area name as returned by `GET /v1/countries/{country}/admin_areas`.", examples=["Washington"]),
    city: str = Query(..., description="City name as returned by `GET /v1/admin_areas/{admin_area}/cities`.", examples=["Seattle"]),
):
    """
    Get all distinct street names for a given country, administrative area, and city.
    Used to populate the street name dropdown on the address entry form.
    """
    return {"streets": address_dal.get_street_names(country, admin_area, city)}

@app.get(
    "/v1/streets/numbers",
    response_model=StreetNumbersResponse,
    responses={404: {"model": ErrorResponse, "description": "No street numbers found for the given street."}},
)
def get_street_numbers(
    country: str = Query(..., description="ISO 2-letter country code (e.g. `US`, `CA`, `IN`).", examples=["US"]),
    admin_area: str = Query(..., description="Administrative area name as returned by `GET /v1/countries/{country}/admin_areas`.", examples=["Washington"]),
    city: str = Query(..., description="City name as returned by `GET /v1/admin_areas/{admin_area}/cities`.", examples=["Seattle"]),
    street_name: str = Query(..., description="Street name as returned by `GET /v1/streets`.", examples=["Pike St"]),
):
    """
    Get all distinct street numbers for a given street.
    Used to populate the street number dropdown on the address entry form.
    """
    return {"street_numbers": address_dal.get_street_numbers(country, admin_area, city, street_name)}


@app.get(
    "/v1/address",
    response_model=PaginatedAddressResponse,
    responses={400: {"model": ErrorResponse, "description": "No search parameters were provided."}},
)
def get_address(
    name: Optional[str] = Query(default=None, description="Partial name — prefix matched against the name column (e.g. `Ja` matches 'James', 'Jane').", examples=["Jane"]),
    address: Optional[str] = Query(default=None, description="Partial address text — FULLTEXT matched across street, city, and administrative area.", examples=["123 Main"]),
    countries: Optional[str] = Query(default=None, description="Comma-separated ISO 2-letter country codes to restrict free-text search results (e.g. `US,CA`).", examples=["US,CA"]),
    country: Optional[str] = Query(default=None, description="Exact ISO 2-letter country code filter — used for dropdown population.", examples=["US"]),
    admin_area: Optional[str] = Query(default=None, description="Exact administrative area name filter — used for dropdown population.", examples=["Washington"]),
    city: Optional[str] = Query(default=None, description="Exact city name filter — used for dropdown population.", examples=["Seattle"]),
    postal_code: Optional[str] = Query(default=None, description="Exact postal code filter (ZIP, PIN, or equivalent).", examples=["98101"]),
    limit: int = Query(default=25, ge=1, le=100, description="Maximum number of results to return. Must be between 1 and 100.", examples=[25]),
    offset: int = Query(default=0, ge=0, description="Number of results to skip before returning. Used for pagination.", examples=[0]),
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


@app.get("/v1/address/verify", response_model=VerifyResponse, response_model_exclude_none=True)
def verify_address(
    country: str = Query(..., description="ISO 2-letter country code (e.g. `US`, `CA`, `IN`).", examples=["US"]),
    admin_area: str = Query(..., description="State, province, or administrative area name.", examples=["Washington"]),
    city: str = Query(..., description="City name.", examples=["Seattle"]),
    street_name: str = Query(..., description="Street name.", examples=["Pike St"]),
    street_number: str = Query(..., description="Street number, including any unit suffix (e.g. `123`, `42B`).", examples=["123"]),
    postal_code: Optional[str] = Query(default=None, description="ZIP / postal code / PIN. Omit to enable auto-resolution: if all matching records share a single postal code it will be returned in the response.", examples=["98101"]),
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
