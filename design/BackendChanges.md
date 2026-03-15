# Backend Changes Needed for UI to Work

This document summarizes the **backend fixes required** so the React UI can function as specified.  
No UI or backend code changes are made here; this is guidance for the backend owner.

## Why these changes are required

The UI depends on backend data for all dropdowns and searches.  
Right now, the API returns placeholders (`"all"`) and some endpoints are missing, which causes:

- Country dropdown and country checkboxes to be empty.
- State/Province and City dropdowns to never populate.
- Street Name / Street Number dropdowns to never populate.
- Search to return no results (DAL queries use `address_line1`, but DB uses `street_name` + `street_number`).
- Frontend shows “Failed to fetch” or “No results.”

## Required API endpoints (must return real data)

These endpoints already exist but return placeholders. They must return **actual lists** from the database:

1. `GET /v1/countries`  
   - Expected: `{"countries": ["US", "CA", "IN"]}`
   - Current: `{"countries": "all"}`
   - Source: `international_addresses.country_code`

2. `GET /v1/countries/{country_id}/admin_areas`  
   - Expected: `{"admin_areas": ["WA", "CA", ...]}`  
   - Source: `international_addresses.administrative_area`

3. `GET /v1/admin_areas/{admin_area_id}/cities`  
   - Expected: `{"cities": ["Seattle", "Tacoma", ...]}`  
   - Source: `international_addresses.city`

## Missing endpoints needed for Address Form

These endpoints are **not implemented** but the UI requires them:

4. `GET /v1/streets?country_id=&admin_area_id=&city_id=`  
   - Expected: `{"streets": ["Queen St W", "Main St", ...]}`
   - Source: `international_addresses.street_name`
   - Should return **distinct street_name** filtered by country/admin/city.

5. `GET /v1/streets/numbers?country_id=&admin_area_id=&city_id=&street_name=`  
   - Expected: `{"street_numbers": ["1", "2", "3", ...]}`
   - Source: `international_addresses.street_number`
   - Should return **distinct street_number** filtered by country/admin/city/street_name.

## Search & Verification behavior (must align with DB schema)

### Search (`GET /v1/address`)

Current DAL uses:
```
MATCH(address_line1, address_line2, address_line3, city, administrative_area)
```

But DB schema uses:
```
street_name, street_number, address_line2, address_line3, city, administrative_area
```

**Fix:** use `street_name` + `street_number` in the FULLTEXT search.

### Verify (`GET /v1/address/verify`)

The verify endpoint is correct in API signature:
- `country_id`, `admin_area_id`, `city_id`, `street_name`, `street_number`, `postal_code`

Make sure the DAL query uses these fields (it already does).

## Reasoning / Requirement mapping

- **Dynamic UI flow** requires dropdowns populated from actual DB data.
- **No free-form entries** requires street names and street numbers to be selectable.
- **Immediate validation** requires correct postal code regex and correct DB lookups.
- **Multi-country search** requires free-text search across selected countries and real DB fields.

## Summary of minimum backend changes

1) Replace placeholder responses with real DB queries for countries, admin areas, and cities.  
2) Add `GET /v1/streets` and `GET /v1/streets/numbers`.  
3) Update FULLTEXT search to use `street_name` + `street_number`.  
4) Ensure DB indexes exist for performance (already present in SQL schema).
