import { useEffect, useMemo, useState } from "react";
import { configApi, addressApi } from "../api.js";

const initialValues = {
  country: "",
  adminArea: "",
  city: "",
  streetName: "",
  streetNumber: "",
  addressLine2: "",
  postalCode: ""
};

export default function AddressForm() {
  const [countries, setCountries] = useState([]);
  const [configFields, setConfigFields] = useState([]);
  const [values, setValues] = useState(initialValues);
  const [errors, setErrors] = useState({});
  const [adminAreas, setAdminAreas] = useState([]);
  const [cities, setCities] = useState([]);
  const [streets, setStreets] = useState([]);
  const [streetNumbers, setStreetNumbers] = useState([]);
  const [status, setStatus] = useState(null);
  const [loading, setLoading] = useState(false);
  const [message, setMessage] = useState("");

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

  useEffect(() => {
    if (!values.country) return;
    setLoading(true);
    Promise.all([
      configApi.getConfig(values.country),
      addressApi.getAdminAreas(values.country)
    ])
      .then(([configData, adminData]) => {
        setConfigFields(configData.config || configData.fields || []);
        setAdminAreas(adminData.admin_areas || []);
      })
      .catch((err) => setMessage(err.message))
      .finally(() => setLoading(false));
  }, [values.country]);

  useEffect(() => {
    if (!values.adminArea) return;
    setLoading(true);
    addressApi
      .getCities(values.adminArea)
      .then((data) => setCities(data.cities || []))
      .catch((err) => setMessage(err.message))
      .finally(() => setLoading(false));
  }, [values.adminArea]);

  useEffect(() => {
    if (!values.city || !values.country || !values.adminArea) return;
    setLoading(true);
    addressApi
      .searchStreets({
        country: values.country,
        admin_area: values.adminArea,
        city: values.city
      })
      .then((data) => setStreets(data.streets || []))
      .catch((err) => setMessage(err.message))
      .finally(() => setLoading(false));
  }, [values.city, values.country, values.adminArea]);

  useEffect(() => {
    if (!values.streetName || !values.city || !values.country || !values.adminArea) return;
    setLoading(true);
    addressApi
      .getStreetNumbers({
        country: values.country,
        admin_area: values.adminArea,
        city: values.city,
        street_name: values.streetName
      })
      .then((data) => setStreetNumbers(data.street_numbers || []))
      .catch((err) => setMessage(err.message))
      .finally(() => setLoading(false));
  }, [values.streetName, values.city, values.country, values.adminArea]);

  useEffect(() => {
    if (!values.streetNumber || !values.streetName || !values.city || !values.country || !values.adminArea) return;
    addressApi
      .verifyAddress({
        country: values.country,
        admin_area: values.adminArea,
        city: values.city,
        street_name: values.streetName,
        street_number: values.streetNumber,
      })
      .then((data) => {
        const postal =
          (data.status === "verified" && data.address?.postal_code) ||
          (data.status === "unverified" && data.postal_code);
        if (postal) {
          setValues((prev) => ({ ...prev, postalCode: postal }));
        }
      })
      .catch(() => {});
  }, [values.streetNumber, values.streetName, values.city, values.country, values.adminArea]);

  const configMap = useMemo(() => {
    const map = {};
    configFields.forEach((field) => {
      map[field.generic_field_name] = field;
    });
    return map;
  }, [configFields]);

  const postalConfig = configMap.postal_code || {};
  const isIndia = values.country === "IN";
  const adminAreaLabel = values.country === "CA" ? "Province" : "State";

  const updateValue = (key, value) => {
    setValues((prev) => ({ ...prev, [key]: value }));
    setErrors((prev) => ({ ...prev, [key]: "" }));
    setStatus(null);
  };

  const validate = () => {
    const nextErrors = {};
    if (!values.country) nextErrors.country = "Select a country.";
    if (!values.adminArea) nextErrors.adminArea = "Select an admin area.";
    if (!values.city) nextErrors.city = "Select a city.";
    if (!values.streetName) nextErrors.streetName = "Select a street name.";
    if (!values.streetNumber) nextErrors.streetNumber = "Select a street number.";
    if (isIndia && !values.streetNumber) {
      nextErrors.streetNumber = "Unit / House Number is required.";
    }
    if (values.streetNumber && streetNumbers.length > 0 && !streetNumbers.includes(values.streetNumber)) {
      nextErrors.streetNumber = "Choose a valid street number from the list.";
    }

    if (postalConfig.validation_pattern) {
      const re = new RegExp(postalConfig.validation_pattern);
      if (!re.test(values.postalCode)) {
        nextErrors.postalCode = postalConfig.validation_message || "Invalid postal code.";
      }
    } else if (!values.postalCode) {
      nextErrors.postalCode = "Postal code is required.";
    }

    setErrors(nextErrors);
    return Object.keys(nextErrors).length === 0;
  };

  const canShowAdmin = values.country;
  const canShowCity = canShowAdmin && values.adminArea;
  const canShowStreetName = canShowCity && values.city;
  const canShowStreetNumber = canShowStreetName && values.streetName;
  const validStreetNumber =
    values.streetNumber &&
    (streetNumbers.length === 0 || streetNumbers.includes(values.streetNumber));
  const canShowPostal = canShowStreetNumber && validStreetNumber;

  const onSubmit = async (event) => {
    event.preventDefault();
    setMessage("");
    if (!validate()) return;

    setLoading(true);
    try {
      const payload = {
        country: values.country,
        admin_area: values.adminArea,
        city: values.city,
        street_number: values.streetNumber,
        street_name: values.streetName,
        postal_code: values.postalCode
      };
      if (values.addressLine2) {
        payload.address_line2 = values.addressLine2;
      }

      const response = await addressApi.verifyAddress(payload);
      setStatus(response);
    } catch (err) {
      setMessage(err.message);
    } finally {
      setLoading(false);
    }
  };

  return (
    <section className="panel">
      <h1>Dynamic Address Form</h1>
      <p className="subtitle">Select values from dropdowns. Each field validates immediately.</p>

      {message ? <div className="alert error">{message}</div> : null}

      <form className="form" onSubmit={onSubmit}>
        <div className="field">
          <label>Country</label>
          <select
            value={values.country}
            onChange={(e) => {
              setValues({ ...initialValues, country: e.target.value });
              setAdminAreas([]);
              setCities([]);
              setStreets([]);
              setStreetNumbers([]);
              setStatus(null);
              setErrors({});
            }}
          >
            <option value="">Select country</option>
            {countries.map((country) => (
              <option key={country} value={country}>
                {country}
              </option>
            ))}
          </select>
          {errors.country ? <span className="error-text">{errors.country}</span> : null}
        </div>

        {canShowAdmin ? (
          <div className="field">
            <label>{configMap.administrative_area?.display_label || adminAreaLabel}</label>
            <select value={values.adminArea} onChange={(e) => {
              setValues((prev) => ({ ...prev, adminArea: e.target.value, city: "", streetName: "", streetNumber: "", addressLine2: "", postalCode: "" }));
              setCities([]);
              setStreets([]);
              setStreetNumbers([]);
              setStatus(null);
              setErrors({});
            }}>
              <option value="">Select</option>
              {adminAreas.map((area) => (
                <option key={area} value={area}>
                  {area}
                </option>
              ))}
            </select>
            {errors.adminArea ? <span className="error-text">{errors.adminArea}</span> : null}
          </div>
        ) : null}

        {canShowCity ? (
          <div className="field">
            <label>{configMap.city?.display_label || "City"}</label>
            <select value={values.city} onChange={(e) => {
              setValues((prev) => ({ ...prev, city: e.target.value, streetName: "", streetNumber: "", addressLine2: "", postalCode: "" }));
              setStreets([]);
              setStreetNumbers([]);
              setStatus(null);
              setErrors({});
            }}>
              <option value="">Select</option>
              {cities.map((city) => (
                <option key={city} value={city}>
                  {city}
                </option>
              ))}
            </select>
            {errors.city ? <span className="error-text">{errors.city}</span> : null}
          </div>
        ) : null}

        {canShowStreetName ? (
          <div className="field">
            <label>Street Name</label>
            <select value={values.streetName} onChange={(e) => {
              setValues((prev) => ({ ...prev, streetName: e.target.value, streetNumber: "", addressLine2: "", postalCode: "" }));
              setStreetNumbers([]);
              setStatus(null);
              setErrors({});
            }}>
              <option value="">Select</option>
              {streets.map((street) => (
                <option key={street} value={street}>
                  {street}
                </option>
              ))}
            </select>
            {errors.streetName ? <span className="error-text">{errors.streetName}</span> : null}
          </div>
        ) : null}

        {canShowStreetNumber ? (
          <div className="field">
            <label>{isIndia ? "Unit / House Number" : "Street Number"}</label>
            <input
              list="street-number-options"
              value={values.streetNumber}
              placeholder={isIndia ? "House / Unit Number" : "Street Number"}
              onChange={(e) => {
                setValues((prev) => ({ ...prev, streetNumber: e.target.value, addressLine2: "", postalCode: "" }));
                setStatus(null);
                setErrors({});
              }}
              onBlur={validate}
            />
            <datalist id="street-number-options">
              {streetNumbers.map((number) => (
                <option key={number} value={number} />
              ))}
            </datalist>
            {errors.streetNumber ? <span className="error-text">{errors.streetNumber}</span> : null}
          </div>
        ) : null}

        {canShowStreetNumber && !isIndia ? (
          <div className="field">
            <label>{configMap.address_line2?.display_label || "Unit / Apt (optional)"}</label>
            <input
              type="text"
              value={values.addressLine2}
              placeholder={configMap.address_line2?.placeholder || "Unit / Apt"}
              onChange={(e) => updateValue("addressLine2", e.target.value)}
            />
          </div>
        ) : null}

        {canShowPostal ? (
          <div className="field">
            <label>{postalConfig.display_label || "Postal Code"}</label>
            <input
              type="text"
              value={values.postalCode}
              placeholder={postalConfig.placeholder || "Postal Code"}
              onChange={(e) => updateValue("postalCode", e.target.value)}
              onBlur={validate}
            />
            {errors.postalCode ? <span className="error-text">{errors.postalCode}</span> : null}
          </div>
        ) : null}

        <button type="submit" disabled={loading || !canShowPostal}>
          {loading ? "Verifying..." : "Verify Address"}
        </button>
      </form>

      {status ? (
        <div className={`result ${status.status === "verified" ? "success" : "warning"}`}>
          {status.status === "verified" ? (
            <>
              <h3>Verified Address</h3>
              <pre>{status.formatted_address || JSON.stringify(status.address, null, 2)}</pre>
            </>
          ) : (
            <>
              <h3>Address Not Verified</h3>
              <p>No match found or multiple matches returned.</p>
            </>
          )}
        </div>
      ) : null}
    </section>
  );
}
