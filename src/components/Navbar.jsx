import { Stack } from "@mui/material";
import { Link } from "react-router-dom";

import { SearchBar } from "./";

// Navbar — top sticky navigation bar with platform branding and search
const Navbar = () => (
  <Stack
    direction="row"
    alignItems="center"
    p={2}
    sx={{
      position: "sticky",
      top: 0,
      zIndex: 100,
      background: "#0d1117",
      borderBottom: "1px solid #21262d",
      justifyContent: "space-between",
    }}
  >
    {/* Platform logo / home link */}
    <Link to="/" style={{ display: "flex", alignItems: "center", textDecoration: "none" }}>
      <Stack direction="row" alignItems="center" gap={1}>
        {/* Shield icon SVG — inline to avoid external dependency */}
        <svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
          <path
            d="M16 2L4 7v9c0 7.18 5.16 13.9 12 15.93C22.84 29.9 28 23.18 28 16V7L16 2z"
            fill="#238636"
            stroke="#2ea043"
            strokeWidth="1"
          />
          <path
            d="M13 16.5l2.5 2.5 5-5"
            stroke="#ffffff"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
          />
        </svg>
        <span style={{ color: "#f0f6fc", fontWeight: 700, fontSize: "16px", letterSpacing: "0.02em" }}>
          DevSecOps<span style={{ color: "#58a6ff" }}> Platform</span>
        </span>
      </Stack>
    </Link>

    <SearchBar />
  </Stack>
);

export default Navbar;
