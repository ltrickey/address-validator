import os
from dotenv import load_dotenv
from fastapi import FastAPI, Path
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from typing import Any, Dict, List
from dal.config_dal import ConfigDAL

load_dotenv()

config_dal = ConfigDAL()


# ---------------------------------------------------------------------------
# Response models
# ---------------------------------------------------------------------------

class AddressFieldConfig(BaseModel):
    """A single row from the address_field_config table describing how one
    field should be displayed for a given country."""
    model_config = {"extra": "allow"}


class ConfigResponse(BaseModel):
    config: List[AddressFieldConfig] = Field(..., description="Ordered list of address field configuration rows for the requested country.")


class HealthCheckResponse(BaseModel):
    healthCheck: str = Field(..., description="Returns `OK` when the service is healthy.", examples=["OK"])


class ErrorResponse(BaseModel):
    detail: str = Field(..., description="Human-readable description of the error.", examples=["No config found for country 'ZZ'."])


app = FastAPI(
    title="API for Address Configuration",
    description="""
        API for Address Configuration as part of the Team Project 
        CPSC-5200-02-Team4 for Seattle University.

        Includes the following endpoints:
        - GET /v1/config/{countryCode}
            Retrieve the address format configuration for a specific country.
            Helps the client render the correct address form.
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

@app.get("/", response_model=HealthCheckResponse, include_in_schema=False)
@app.get("/health-check", response_model=HealthCheckResponse, summary="Health Check", description="Returns `OK` when the service is running and reachable.")
def health_check():
    """
    Check the health of the API.
    """
    return {"healthCheck": "OK"}


@app.get(
    "/v1/config/{countryCode}",
    response_model=ConfigResponse,
    responses={404: {"model": ErrorResponse, "description": "No configuration found for the given country code."}},
    summary="Get Address Format Config",
    description=(
        "Retrieve the address field configuration for a specific country. "
        "Each row describes one field (label, display order, whether it is required) "
        "so the client can render the correct address form for that country."
    ),
)
def get_config(
    countryCode: str = Path(..., description="ISO 2-letter country code (e.g. `US`, `CA`, `IN`).", examples=["US"]),
):
    """
    Retrieve the address format configuration for a specific country.

    - **countryCode**: ISO 2-letter country code for which to retrieve the configuration.
    """
    config = config_dal.get_config(countryCode)
    return {"config": config}
