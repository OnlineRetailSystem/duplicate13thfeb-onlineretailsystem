import React, { useState } from "react";
import { useNavigate } from "react-router-dom";
import { FiEye, FiEyeOff } from "react-icons/fi";
import { AUTH_SERVICE_URL } from "../../config/api.config";
import "../AdminLogin/AdminLogin.css";

export default function AdminLogin() {
  const [username, setUsername] = useState("");
  const [pw, setPw] = useState("");
  const [pwView, setPwView] = useState(false);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);
  const navigate = useNavigate();

  async function handleLogin(e) {
    e.preventDefault();
    setLoading(true);
    setError("");
    
    try {
      const res = await fetch(`${AUTH_SERVICE_URL}/signin`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ username, password: pw }),
      });
      
      if (!res.ok) {
        let errorMessage = "Invalid credentials";
        try {
          const errorData = await res.json();
          errorMessage = errorData.message || errorData || errorMessage;
        } catch {
          const errorText = await res.text();
          errorMessage = errorText || errorMessage;
        }
        throw new Error(errorMessage);
      }
      
      const responseData = await res.json();
      console.log("Admin login response:", responseData);
      
      // Verify admin role (backend returns "ROLE_ADMIN")
      if (!responseData.roles || !responseData.roles.includes("ROLE_ADMIN")) {
        throw new Error("Access denied. Admin privileges required.");
      }
      
      // Store JWT token and user info
      if (responseData.token) {
        localStorage.setItem("token", responseData.token);
        localStorage.setItem("username", responseData.username);
        localStorage.setItem("roles", responseData.roles);
        console.log("Admin JWT token stored:", responseData.token);
      } else {
        throw new Error("No authentication token received");
      }
      
      navigate("/admindashboard");
    } catch (err) {
      console.error("Admin login error:", err);
      setError(err.message || "Login failed");
    }
    setLoading(false);
  }

  return (
    <div className="admin-login-bg">
      <form className="admin-login-card" onSubmit={handleLogin} autoComplete="off">
        <div className="admin-login-title">Login</div>
        <input
          className="admin-login-input"
          placeholder="Username"
          type="text"
          value={username}
          onChange={e => setUsername(e.target.value)}
          autoFocus
        />
        <div className="admin-login-pw-wrap">
          <input
            className="admin-login-input"
            placeholder="Password"
            type={pwView ? "text" : "password"}
            value={pw}
            onChange={e => setPw(e.target.value)}
          />
          <button
            className="admin-login-eye"
            type="button"
            tabIndex={-1}
            onClick={() => setPwView(v => !v)}
            aria-label={pwView ? "Hide password" : "Show password"}
          >
            {pwView ? <FiEyeOff /> : <FiEye />}
          </button>
        </div>
        <button className="admin-login-btn" type="submit" disabled={loading}>
          {loading ? "Logging in..." : "Login"}
        </button>
        {error && <div className="admin-login-error">{error}</div>}
        <div className="admin-login-support">
          <div>Need help?</div>
          <div>Contact support for assistance.</div>
        </div>
      </form>
    </div>
  );
}