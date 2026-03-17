from .db import get_connection

class AddressDAL:

    def search(self, name, address_text, country_ids, country_code, admin_area, city, postal_code, limit, offset):
        """
        Unified search supporting two modes, combinable in a single query:

        - name: prefix match against the name column only (LIKE 'query%', uses idx_name)
        - address_text: partial address matched across street and locality columns (FULLTEXT idx_ft)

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

        # Name search — LIKE prefix match against the name column only (uses idx_name)
        if name:
            conditions.append("name LIKE %s")
            params.append(name + "%")

        if address_text:
            if len(address_text) < 3:
                like = "%" + address_text + "%"
                conditions.append(
                    "(street_number LIKE %s OR street_name LIKE %s OR city LIKE %s OR administrative_area LIKE %s)"
                )
                params.extend([like, like, like, like])
            else:
                conditions.append(
                    "MATCH(street_number, street_name, address_line2, address_line3, "
                    "city, administrative_area) AGAINST(%s IN BOOLEAN MODE)"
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

        # Total count across all matching rows (not just the page)
        cursor.execute(f"SELECT COUNT(*) as total FROM international_addresses {where}", params)
        total = cursor.fetchone()["total"]

        # Paginated results
        cursor.execute(
            f"SELECT * FROM international_addresses {where} LIMIT %s OFFSET %s",
            params + [limit, offset]
        )
        results = cursor.fetchall()

        cursor.close()
        conn.close()

        return {"data": results, "total": total}

    def get_countries(self):
        conn = get_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute(
            "SELECT DISTINCT country_code FROM international_addresses ORDER BY country_code"
        )
        results = cursor.fetchall()
        cursor.close()
        conn.close()
        return [r["country_code"] for r in results]

    def get_admin_areas(self, country_code):
        conn = get_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute(
            "SELECT DISTINCT administrative_area FROM international_addresses "
            "WHERE country_code = %s ORDER BY administrative_area",
            (country_code,)
        )
        results = cursor.fetchall()
        cursor.close()
        conn.close()
        return [r["administrative_area"] for r in results]

    def get_cities(self, admin_area):
        conn = get_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute(
            "SELECT DISTINCT city FROM international_addresses "
            "WHERE administrative_area = %s ORDER BY city",
            (admin_area,)
        )
        results = cursor.fetchall()
        cursor.close()
        conn.close()
        return [r["city"] for r in results]

    def get_street_names(self, country_code, admin_area, city):
        conn = get_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute(
            "SELECT DISTINCT street_name FROM international_addresses "
            "WHERE country_code = %s AND administrative_area = %s AND city = %s "
            "ORDER BY street_name",
            (country_code, admin_area, city)
        )
        results = cursor.fetchall()
        cursor.close()
        conn.close()
        return [r["street_name"] for r in results]

    def get_street_numbers(self, country_code, admin_area, city, street_name):
        conn = get_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute(
            "SELECT DISTINCT street_number FROM international_addresses "
            "WHERE country_code = %s AND administrative_area = %s AND city = %s AND street_name = %s "
            "ORDER BY street_number",
            (country_code, admin_area, city, street_name)
        )
        results = cursor.fetchall()
        cursor.close()
        conn.close()
        return [r["street_number"] for r in results]

    def verify(self, country_code, administrative_area, city, street_name, street_number, postal_code):
        conn = get_connection()
        cursor = conn.cursor(dictionary=True)

        conditions = [
            "country_code = %s",
            "administrative_area = %s",
            "city = %s",
            "street_name = %s",
        ]
        params = [country_code, administrative_area, city, street_name]

        if street_number:
            conditions.append("street_number = %s")
            params.append(street_number)

        if postal_code:
            conditions.append("postal_code = %s")
            params.append(postal_code)

        cursor.execute(
            f"SELECT * FROM international_addresses WHERE {' AND '.join(conditions)}",
            params
        )
        results = cursor.fetchall()

        cursor.close()
        conn.close()

        return results
