import React from "react";
import { NavLink, Route, Routes } from "react-router-dom";
import AddressForm from "./components/AddressForm.jsx";
import MultiCountrySearch from "./components/MultiCountrySearch.jsx";

export default function App() {
  return (
    <div className="app">
      <header className="app-header">
        <div className="brand">International Address UI</div>
        <nav className="nav">
          <NavLink to="/" end className={({ isActive }) => (isActive ? "active" : "")}
            >Address Form</NavLink
          >
          <NavLink to="/multi-country" className={({ isActive }) => (isActive ? "active" : "")}
            >Multi-Country Search</NavLink
          >
        </nav>
      </header>
      <main className="app-main">
        <Routes>
          <Route path="/" element={<AddressForm />} />
          <Route path="/multi-country" element={<MultiCountrySearch />} />
        </Routes>
      </main>
    </div>
  );
}
