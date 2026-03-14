from .db import get_connection

class ConfigDAL:

    def get_config(self, country_code):

        conn = get_connection()
        cursor = conn.cursor(dictionary=True)

        query = """
        SELECT *
        FROM address_format_config
        WHERE country_code = %s
        """

        cursor.execute(query, (country_code,))

        results = cursor.fetchall()

        cursor.close()
        conn.close()

        return results