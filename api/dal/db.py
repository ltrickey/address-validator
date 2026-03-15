import os
import mysql.connector
from dotenv import load_dotenv

load_dotenv()

def get_connection():
    return mysql.connector.connect(
        host=os.getenv("DB_HOST", "localhost"),
        user=os.getenv("DB_USER", "root"),
        password=os.getenv("DB_PASSWORD", ""),
        database=os.getenv("DB_NAME", "address_verification"),
        use_pure=True 
        """
            use_pure=True is needed to tell mysql-connector-python to use its pure-Python implementation 
            instead of the C extension.  There is a known issue with mysql-connector-python C extension 
            (_mysql_connector.cpython-313-darwin.so) crashing inside mysql_real_connect when used with
            Python 3.13.
        """
    )