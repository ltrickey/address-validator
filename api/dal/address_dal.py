from .db import get_connection

class AddressDAL:

    def search(self, filters, limit, offset):

        conn = get_connection()
        cursor = conn.cursor(dictionary=True)

        query = "SELECT * FROM international_addresses WHERE 1=1"
        params = []

        if filters:
            query += " AND address_line1 LIKE %s"
            params.append(f"%{filters[0]}%")

        query += " LIMIT %s OFFSET %s"
        params.extend([limit, offset])

        cursor.execute(query, params)

        results = cursor.fetchall()

        cursor.close()
        conn.close()

        return {
            "data": results,
            "total": len(results)
        }