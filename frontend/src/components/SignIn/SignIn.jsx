import React, { useState } from "react";
import { useNavigate } from "react-router-dom";
import { AUTH_SERVICE_URL, apiCall } from "../../config/api.config";
import "../SignIn/SignIn.css";

export default function SignIn() {
  const [form, setForm] = useState({
    username: "",
    password: "",
  });
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");
  const navigate = useNavigate();

  function handleChange(e) {
    setForm({ ...form, [e.target.name]: e.target.value });
  }

  async function handleSubmit(e) {
    e.preventDefault();
    setLoading(true);
    setError("");
    try {
      const res = await fetch(`${AUTH_SERVICE_URL}/signin`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(form),
      });
      
      if (!res.ok) {
        // Try to get error message from response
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
      
      // Parse JSON response
      const responseData = await res.json();
      console.log("Login response:", responseData);
      
      // Store JWT token and user info
      if (responseData.token) {
        localStorage.setItem("token", responseData.token);
        localStorage.setItem("username", responseData.username);
        localStorage.setItem("roles", responseData.roles);
        console.log("JWT token stored:", responseData.token);
      } else {
        // Fallback to basic auth if no token
        localStorage.setItem("username", form.username);
        localStorage.setItem("password", form.password);
        console.log("Using basic auth fallback");
      }
      
      navigate("/dashboard");
    } catch (err) {
      console.error("Sign In error:", err);
      setError(err.message || "Sign In failed");
    }
    setLoading(false);
  }

  return (
    <div style={{ position: "relative", minHeight: "100vh", width: "100vw" }}>
      {/* Animated gradient background */}
      <div className="bg"></div>
      <div className="bg bg2"></div>
      <div className="bg bg3"></div>
      {/* Centered form */}
      <div className="auth-bg">
        <form className="auth-form" onSubmit={handleSubmit}>
          <h2 className="auth-title">Sign In</h2>
          <div className="auth-fieldgroup">
            <input
              name="username"
              className="auth-input"
              placeholder="Username"
              value={form.username}
              onChange={handleChange}
              autoFocus
              required
            />
          </div>
          <div className="auth-fieldgroup">
            <input
              name="password"
              className="auth-input"
              placeholder="Password"
              type="password"
              value={form.password}
              onChange={handleChange}
              required
            />
          </div>
          {error && <div className="auth-error">{error}</div>}
          <button className="auth-btn" type="submit" disabled={loading}>
            {loading ? "Signing In..." : "Sign In"}
          </button>
          <div className="auth-alt">
            Don't have an account?
            <button
              type="button"
              className="auth-link"
              onClick={() => navigate("/usersignup")}
            >
              Sign Up
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}