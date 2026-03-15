const configBase = import.meta.env.VITE_CONFIG_BASE_URL || "http://localhost:8001";
const addressBase = import.meta.env.VITE_ADDRESS_BASE_URL || "http://localhost:8000";

async function apiGet(baseUrl, path, params = {}) {
  const url = new URL(path, baseUrl);
  Object.entries(params).forEach(([key, value]) => {
    if (value === undefined || value === null || value === "") return;
    url.searchParams.set(key, value);
  });

  const response = await fetch(url.toString());
  if (!response.ok) {
    const text = await response.text();
    throw new Error(text || `Request failed: ${response.status}`);
  }
  return response.json();
}

export const configApi = {
  getConfig(countryCode) {
    return apiGet(configBase, `/v1/config/${countryCode}`);
  },
};

export const addressApi = {
  getCountries() {
    return apiGet(addressBase, "/v1/countries");
  },
  getAdminAreas(countryId) {
    return apiGet(addressBase, `/v1/countries/${countryId}/admin_areas`);
  },
  getCities(adminAreaId) {
    return apiGet(addressBase, `/v1/admin_areas/${adminAreaId}/cities`);
  },
  searchStreets(params) {
    return apiGet(addressBase, "/v1/streets", params);
  },
  getStreetNumbers(params) {
    return apiGet(addressBase, "/v1/streets/numbers", params);
  },
  verifyAddress(params) {
    return apiGet(addressBase, "/v1/address/verify", params);
  },
  searchAddress(params) {
    return apiGet(addressBase, "/v1/address", params);
  }
};
