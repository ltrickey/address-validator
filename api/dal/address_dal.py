from .db import get_connection

class AddressDAL:

    def search(self, name, address_text, country_ids, country_code, admin_area, city, postal_code, limit, offset):
        """
        Unified search supporting two modes, combinable in a single query:

        Free-text (FULLTEXT index):
        - name: partial name matched against the name column
        - address_text: partial address matched across address_line1/2/3, city, administrative_area

        Exact filters (for dropdown population):
        - country_code: exact ISO country code
        - admin_area: exact administrative area
        - city: exact city
        - postal_code: exact postal code

        country_ids: optional list of ISO codes to restrict free-text results to specific countries
        """
        conn = get_connection()
        cursor = conn.cursor(dictionary=True)

        conditions = []
        params = []

        # FULLTEXT conditions
        if name:
            conditions.append("MATCH(name) AGAINST(%s IN BOOLEAN MODE)")
            params.append(name + "*")

        if address_text:
            conditions.append(
                "MATCH(address_line1, address_line2, address_line3, city, administrative_area) "
                "AGAINST(%s IN BOOLEAN MODE)"
            )
            params.append(address_text + "*")

        # Exact filter conditions
        if country_code:
            conditions.append("country_code = %s")
            params.append(country_code)
        elif country_ids:
            placeholders = ", ".join(["%s"] * len(country_ids))
            conditions.append(f"country_code IN ({placeholders})")
            params.extend(country_ids)

        if admin_area:
            conditions.append("administrative_area = %s")
            params.append(admin_area)

        if city:
            conditions.append("city = %s")
            params.append(city)

        if postal_code:
            conditions.append("postal_code = %s")
            params.append(postal_code)

        where = f"WHERE {' AND '.join(conditions)}" if conditions else ""
        query = f"SELECT * FROM international_addresses {where} LIMIT %s OFFSET %s"
        params.extend([limit, offset])

        cursor.execute(query, params)
        results = cursor.fetchall()

        cursor.close()
        conn.close()

        return {
            "data": results,
            "total": len(results)
        }

    def verify(self, country_code, administrative_area, city, street_name, street_number, postal_code):

        conn = get_connection()
        cursor = conn.cursor(dictionary=True)

        query = """
            SELECT *
            FROM international_addresses
            WHERE country_code = %s
              AND administrative_area = %s
              AND city = %s
              AND street_name = %s
              AND street_number = %s
              AND postal_code = %s
        """
        params = [country_code, administrative_area, city, street_name, street_number, postal_code]

        cursor.execute(query, params)
        results = cursor.fetchall()

        cursor.close()
        conn.close()

        return results