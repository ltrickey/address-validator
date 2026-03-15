import React, { useEffect, useMemo, useState } from "react";
import { configApi, addressApi } from "../api.js";
import { debounce } from "../utils/debounce.js";

export default function MultiCountrySearch() {
  const [countries, setCountries] = useState([]);
  const [selectedCountries, setSelectedCountries] = useState([]);
  const [nameQuery, setNameQuery] = useState("");
  const [addressQuery, setAddressQuery] = useState("");
  const [results, setResults] = useState([]);
  const [selected, setSelected] = useState(null);
  const [message, setMessage] = useState("");
  const [loading, setLoading] = useState(false);
  const [activeInput, setActiveInput] = useState(null);

  useEffect(() => {
    addressApi
      .getCountries()
      .then((data) => {
        const list = Array.isArray(data.countries) ? data.countries : ["US", "CA", "IN"];
        setCountries(list);
        if (!Array.isArray(data.countries)) {
          setMessage("Using fallback country list (US, CA, IN).");
        }
      })
      .catch(() => {
        setCountries(["US", "CA", "IN"]);
        setMessage("Using fallback country list (US, CA, IN).");
      });
  }, []);

  const countryParam = useMemo(() => selectedCountries.join(","), [selectedCountries]);

  const runSearch = async (type, query) => {
    if (!query || selectedCountries.length === 0) {
      setResults([]);
      return;
    }

    setLoading(true);
    setMessage("");
    try {
      const params = {
        countries: countryParam,
        limit: 25,
        offset: 0
      };

      if (type === "name") {
        params.name = query;
      } else {
        params.address = query;
      }

      const response = await addressApi.searchAddress(params);
      setResults(response.data || response.results || []);
    } catch (err) {
      setMessage(err.message);
    } finally {
      setLoading(false);
    }
  };

  const debouncedSearch = useMemo(() => debounce(runSearch, 300), [countryParam]);

  useEffect(() => {
    if (activeInput === "name") {
      debouncedSearch("name", nameQuery.trim());
    }
  }, [nameQuery, activeInput, debouncedSearch]);

  useEffect(() => {
    if (activeInput === "address") {
      debouncedSearch("address", addressQuery.trim());
    }
  }, [addressQuery, activeInput, debouncedSearch]);

  const toggleCountry = (country) => {
    setSelected(null);
    setResults([]);
    setSelectedCountries((prev) =>
      prev.includes(country) ? prev.filter((c) => c !== country) : [...prev, country]
    );
  };

  const onSelectResult = (record) => {
    setSelected(record);
  };

  const renderSuggestionLabel = (record) => {
    if (activeInput === "name") {
      return record.name || "(no name)";
    }

    const street = [record.street_number, record.street_name].filter(Boolean).join(" ");
    const city = record.city ? `, ${record.city}` : "";
    return `${street}${city}`.trim();
  };

  return (
    <section className="panel">
      <h1>Multi-Country Search</h1>
      <p className="subtitle">
        Choose one or more countries, then search by name or by address. Results return full
        records.
      </p>

      {message ? <div className="alert error">{message}</div> : null}

      <div className="checkbox-row">
        {countries.map((country) => (
          <label key={country} className="checkbox">
            <input
              type="checkbox"
              checked={selectedCountries.includes(country)}
              onChange={() => toggleCountry(country)}
            />
            {country}
          </label>
        ))}
      </div>

      <div className="search-grid">
        <div className="field">
          <label>Name Search</label>
          <input
            type="text"
            placeholder="Type a name (e.g., James)"
            value={nameQuery}
            onChange={(e) => {
              setActiveInput("name");
              setNameQuery(e.target.value);
              setAddressQuery("");
              setSelected(null);
            }}
            disabled={selectedCountries.length === 0}
          />
        </div>

        <div className="field">
          <label>Address Search</label>
          <input
            type="text"
            placeholder="Type a partial address (e.g., 123 Queen)"
            value={addressQuery}
            onChange={(e) => {
              setActiveInput("address");
              setAddressQuery(e.target.value);
              setNameQuery("");
              setSelected(null);
            }}
            disabled={selectedCountries.length === 0}
          />
        </div>
      </div>

      {loading ? <div className="hint">Searching...</div> : null}

      <div className="results">
        <div className="results-list">
          <h3>{activeInput === "name" ? "Matching Names" : "Matching Addresses"}</h3>
          {results.length === 0 ? <p className="hint">No results yet.</p> : null}
          <ul>
            {results.map((record) => (
              <li
                key={record.address_id || `${record.name}-${record.street_number}`}
                onClick={() => onSelectResult(record)}
              >
                {renderSuggestionLabel(record)}
              </li>
            ))}
          </ul>
        </div>

        <div className="results-detail">
          <h3>Selected Address</h3>
          {selected ? (
            <pre>{JSON.stringify(selected, null, 2)}</pre>
          ) : (
            <p className="hint">Select a match to view the full record.</p>
          )}
        </div>
      </div>
    </section>
  );
}
