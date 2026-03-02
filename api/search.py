"""
Search API for Address Validation
This API is used to search for an address in the address table.
"""


from fastapi import FastAPI         #import the FastAPI library
from fastapi.responses import JSONResponse  #import the JSONResponse class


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
    """,
    version="1.0.0",
    contact={
        "name": "CPSC-5200-02-Team4",
        "url": "https://github.com/AJ199/CPSC-5200-02-Team4",
    },
)


@app.get("/v1/address")
def get_address(countryName: str, adminArea: str, city: str, street: str):
    """
    Once we have collected the address fields, we can call the address table, to fetch the full address.
    """
    return {"address": countryName + " " + adminArea + " " + city + " " + street}