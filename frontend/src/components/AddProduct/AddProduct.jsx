import React, { useState } from "react";
import { useNavigate } from "react-router-dom";
import { PRODUCT_SERVICE_URL, apiCall } from "../../config/api.config";
import "../AddProduct/AddProduct.css";

export default function AddProduct() {
  const [form, setForm] = useState({
    name: "",
    description: "",
    price: "",
    quantity: "",
    category: "",
    imageUrl: "",
  });
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");
  const navigate = useNavigate();

  function handleChange(e) {
    setForm({ ...form, [e.target.name]: e.target.value });
  }

  async function handleSubmit(e) {
    e.preventDefault();
    setLoading(true); setError("");
    if (!form.name || !form.price || !form.quantity || !form.category) {
      setError("Name, price, quantity, and category are required.");
      setLoading(false);
      return;
    }
    try {
      const res = await apiCall(`${PRODUCT_SERVICE_URL}/products`, {
        method: "POST",
        body: JSON.stringify({
          ...form,
          price: Number(form.price),
          quantity: Number(form.quantity),
        }),
      });
      if (!res.ok) throw new Error("Failed to add product.");
      navigate("/admindashboard");
    } catch (err) {
      console.error("Add product error:", err);
      setError(err.message || "Failed to add product.");
    }
    setLoading(false);
  }

  return (
    <div className="addproduct-bg">
      <form className="addproduct-form" onSubmit={handleSubmit}>
        <h2 className="addproduct-title">Add Product</h2>
        <div className="addproduct-form-group">
          <label>Name *</label>
          <input
            className="addproduct-input"
            name="name"
            value={form.name}
            onChange={handleChange}
            type="text"
            placeholder="Product name"
            autoFocus
            required
          />
        </div>
        <div className="addproduct-form-group">
          <label>Description</label>
          <textarea
            className="addproduct-input addproduct-textarea"
            name="description"
            value={form.description}
            onChange={handleChange}
            placeholder="Product description"
            rows={3}
          />
        </div>
        <div className="addproduct-form-row">
          <div className="addproduct-form-group">
            <label>Price *</label>
            <input
              className="addproduct-input"
              name="price"
              value={form.price}
              onChange={handleChange}
              type="number"
              min="0"
              step="0.01"
              placeholder="Price (₹)"
              required
            />
          </div>
          <div className="addproduct-form-group">
            <label>Quantity *</label>
            <input
              className="addproduct-input"
              name="quantity"
              value={form.quantity}
              onChange={handleChange}
              type="number"
              min="0"
              step="1"
              placeholder="Stock quantity"
              required
            />
          </div>
        </div>
        <div className="addproduct-form-group">
          <label>Category *</label>
          <select
            className="addproduct-input"
            name="category"
            value={form.category}
            onChange={handleChange}
            required
          >
            <option value="">Select Category</option>
            <option value="Electronics">Electronics</option>
            <option value="Clothing">Clothing</option>
            <option value="Books">Books</option>
            <option value="Home & Garden">Home & Garden</option>
            <option value="Sports">Sports</option>
            <option value="Toys">Toys</option>
            <option value="Beauty">Beauty</option>
            <option value="Automotive">Automotive</option>
          </select>
        </div>
        <div className="addproduct-form-group">
          <label>Image URL</label>
          <input
            className="addproduct-input"
            name="imageUrl"
            value={form.imageUrl}
            onChange={handleChange}
            type="url"
            placeholder="https://example.com/image.jpg"
          />
          {form.imageUrl && (
            <div style={{ marginTop: '10px' }}>
              <img 
                src={form.imageUrl} 
                alt="Preview" 
                style={{ 
                  maxWidth: '200px', 
                  maxHeight: '200px', 
                  objectFit: 'cover',
                  border: '1px solid #ddd',
                  borderRadius: '4px'
                }}
                onError={(e) => {
                  e.target.style.display = 'none';
                }}
              />
            </div>
          )}
        </div>
        {error && <div className="addproduct-error">{error}</div>}
        <button className="addproduct-btn" type="submit" disabled={loading}>
          {loading ? "Adding Product..." : "Add Product"}
        </button>
        <button 
          type="button" 
          className="addproduct-btn" 
          style={{ backgroundColor: '#6c757d', marginTop: '10px' }}
          onClick={() => navigate("/admindashboard")}
        >
          Cancel
        </button>
      </form>
    </div>
  );
}