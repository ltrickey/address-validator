import { useEffect, useMemo, useState } from "react";
import { addressApi } from "../api.js";
import { debounce } from "../utils/debounce.js";

const PAGE_SIZE = 25;

export default function MultiCountrySearch() {
  const [countries, setCountries] = useState([]);
  const [selectedCountries, setSelectedCountries] = useState([]);
  const [nameQuery, setNameQuery] = useState("");
  const [addressQuery, setAddressQuery] = useState("");
  const [results, setResults] = useState([]);
  const [total, setTotal] = useState(0);
  const [offset, setOffset] = useState(0);
  const [selected, setSelected] = useState(null);
  const [formattedAddress, setFormattedAddress] = useState(null);
  const [message, setMessage] = useState("");
  const [loading, setLoading] = useState(false);
  const [loadingMore, setLoadingMore] = useState(false);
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
      setTotal(0);
      setOffset(0);
      return;
    }

    setLoading(true);
    setMessage("");
    try {
      const params = { countries: countryParam, limit: PAGE_SIZE, offset: 0 };
      if (type === "name") params.name = query;
      else params.address = query;

      const response = await addressApi.searchAddress(params);
      setResults(response.data || []);
      setTotal(response.total || 0);
      setOffset(0);
    } catch (err) {
      setMessage(err.message);
    } finally {
      setLoading(false);
    }
  };

  const loadMore = async () => {
    const query = activeInput === "name" ? nameQuery.trim() : addressQuery.trim();
    if (!query) return;

    const nextOffset = offset + PAGE_SIZE;
    setLoadingMore(true);
    try {
      const params = { countries: countryParam, limit: PAGE_SIZE, offset: nextOffset };
      if (activeInput === "name") params.name = query;
      else params.address = query;

      const response = await addressApi.searchAddress(params);
      setResults((prev) => [...prev, ...(response.data || [])]);
      setOffset(nextOffset);
    } catch (err) {
      setMessage(err.message);
    } finally {
      setLoadingMore(false);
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

  const onSelectResult = async (record) => {
    setSelected(record);
    setFormattedAddress(null);

    try {
      const response = await addressApi.verifyAddress({
        country: record.country_code,
        admin_area: record.administrative_area,
        city: record.city,
        street_name: record.street_name,
        street_number: record.street_number,
        postal_code: record.postal_code,
      });
      if (response.status === "verified") {
        setFormattedAddress(response.formatted_address);
      }
    } catch {
      // formatted address unavailable — fall back to raw display
    }
  };

  const toggleCountry = (country) => {
    setSelected(null);
    setFormattedAddress(null);
    setResults([]);
    setTotal(0);
    setOffset(0);
    setSelectedCountries((prev) =>
      prev.includes(country) ? prev.filter((c) => c !== country) : [...prev, country]
    );
  };

  const renderSuggestionLabel = (record) => {
    const street = [record.street_number, record.street_name].filter(Boolean).join(" ");
    const locality = [record.city, record.administrative_area, record.postal_code].filter(Boolean).join(", ");
    const name = activeInput === "name" ? record.name : null;
    const lines = [name, street, locality, record.country_code].filter(Boolean);
    return lines.join(" — ");
  };

  const hasMore = results.length < total;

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

      {selected ? (
        <div className="results">
          <div className="results-detail">
            <h3>Selected Address</h3>
            {formattedAddress ? (
              <pre>{[activeInput === "name" ? selected.name : null, formattedAddress].filter(Boolean).join("\n")}</pre>
            ) : (
              <pre>
                {[
                  activeInput === "name" ? selected.name : null,
                  [selected.street_number, selected.street_name].filter(Boolean).join(" "),
                  [selected.city, selected.administrative_area, selected.postal_code].filter(Boolean).join(", "),
                  selected.country_code,
                ].filter(Boolean).join("\n")}
              </pre>
            )}
          </div>
        </div>
      ) : null}

      {results.length > 0 ? (
        <>
          <p className="hint">Showing {results.length} of {total} results</p>
          <ul className="suggestions">
            {results.map((record, index) => (
              <li
                key={`${record.country_code}-${record.administrative_area}-${record.city}-${record.street_name}-${record.street_number}-${index}`}
                className={`suggestion-item${selected === record ? " selected" : ""}`}
                onClick={() => onSelectResult(record)}
              >
                {renderSuggestionLabel(record)}
              </li>
            ))}
          </ul>
          {hasMore ? (
            <button onClick={loadMore} disabled={loadingMore}>
              {loadingMore ? "Loading..." : `Load more (${total - results.length} remaining)`}
            </button>
          ) : null}
        </>
      ) : !loading && (nameQuery.trim() || addressQuery.trim()) && selectedCountries.length > 0 ? (
        <p className="hint">No results found.</p>
      ) : null}
    </section>
  );
}
