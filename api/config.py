import os
from dotenv import load_dotenv
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from dal.config_dal import ConfigDAL

load_dotenv()

config_dal = ConfigDAL()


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
    
    config = config_dal.get_config(countryCode)
    return {"config": config}
