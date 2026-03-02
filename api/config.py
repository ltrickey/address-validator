from fastapi import FastAPI


app = FastAPI(
    title="API for Address Configuration",
    description="""
        API for Address Configuration as part of the Team Project 
        CPSC-5200-02-Team4 for Seattle University.

        Includes the following endpoints:
        - GET /v1/config/{countryCode}
            Retrieve the address format configuration for a specific country.
            Helps the client render the correct address form.
        - GET /v1/config/{countryCode}/admin-areas
            Retrieve the administrative areas for a specific country.
            Next level of dropdown for the address form.
        - GET /v1/config/{countryCode}/{adminArea}/cities
            Retrieve the cities for a specific country and administrative area.
            Next level of dropdown for the address form.
        - GET /v1/config/{countryCode}/{adminArea}/{city}/streets
            Retrieve the streets for a specific country and administrative area and city.
            Last level of dropdown for the address form.
    """,
    version="1.0.0",
    contact={
        "name": "CPSC-5200-02-Team4",
        "url": "https://github.com/AJ199/CPSC-5200-02-Team4",
    },
)

@app.get("/")
@app.get("/health-check")
def health_check():
    """
    Check the health of the API.
    """
    return {"healthCheck": "OK"}


@app.get("/v1/config/{countryCode}")
def get_config(countryCode: str):
    """
    Retrieve the address format configuration for a specific country.

    - **countryCode**: The two letter code of the country for which to retrieve the configuration
    """
    return {"config": countryCode}


@app.get("/v1/config/{countryName}/admin-areas")
def get_admin_areas(countryName: str):
    """
    Retrieve the administrative areas for a specific country.

    - **countryName**: The name of the country to retrieve the administrative areas for
    """
    return {"adminAreas": countryName}


@app.get("/v1/config/{countryName}/{adminArea}/cities")
def get_cities(countryName: str, adminArea: str):
    """
    Retrieve the cities for a specific country and administrative area.

    - **countryName**: The name of the country to retrieve the cities for
    - **adminArea**: The name of the administrative area to retrieve the cities for
    """
    return {"cities": countryName + " " + adminArea}


@app.get("/v1/config/{countryName}/{adminArea}/{city}/streets")
def get_streets(countryName: str, adminArea: str, city: str):
    """
    Retrieve the streets for a specific country and administrative area and city.

    - **countryName**: The name of the country to retrieve the streets for
    - **adminArea**: The name of the administrative area to retrieve the streets for
    - **city**: The name of the city to retrieve the streets for
    """
    return {"streets": countryName + " " + adminArea + " " + city}
