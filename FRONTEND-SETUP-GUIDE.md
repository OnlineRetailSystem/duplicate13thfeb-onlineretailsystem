# Frontend Setup and Testing Guide

## Prerequisites
- Node.js installed (v16 or higher)
- npm or yarn package manager
- Backend services running (see BACKEND-TESTING-GUIDE.md)

## Quick Start

### Step 1: Navigate to Frontend Directory
```bash
cd frontend
```

### Step 2: Install Dependencies (First Time Only)
```bash
npm install
```

This will install all required packages including:
- React 19
- Vite (build tool)
- React Router
- Axios
- Stripe
- SweetAlert2
- React Icons
- And more...

**Time**: 2-3 minutes

### Step 3: Start Development Server
```bash
npm run dev
```

This will:
- Start Vite development server
- Open on http://localhost:3000 (or next available port)
- Enable hot module replacement (auto-refresh on changes)

**Expected Output**:
```
VITE v7.1.2  ready in 500 ms

➜  Local:   http://localhost:3000/
➜  Network: use --host to expose
➜  press h + enter to show help
```

### Step 4: Open in Browser
Open your browser and go to:
```
http://localhost:3000
```

## What You'll See

### New Modern UI
The frontend now has a completely redesigned modern interface:

1. **Modern SignIn Page** (`/usersign`)
   - Animated gradient background
   - Glass morphism effects
   - Icon-enhanced inputs
   - Social login buttons (UI only)
   - JWT authentication integrated

2. **Features**:
   - Smooth animations
   - Responsive design
   - Modern color scheme (Blue/Purple gradients)
   - Professional typography
   - Loading states
   - Error handling

## Testing the Frontend

### Test 1: View the New SignIn Page
```
http://localhost:3000/usersign
```

You should see:
- Beautiful animated background with floating blobs
- Modern login form with icons
- "ShopHub" branding on the left
- Social login buttons

### Test 2: Sign In with Backend
**Prerequisites**: Backend must be running!

1. Go to http://localhost:3000/usersign
2. Enter credentials:
   - Username: `testuser`
   - Password: `test123`
3. Click "Sign In"
4. Should redirect to dashboard on success

### Test 3: Check JWT Token Storage
After signing in:
1. Open Browser DevTools (F12)
2. Go to "Application" tab → "Local Storage"
3. Check for:
   - `token` (JWT token)
   - `username`
   - `roles`

### Test 4: View Other Pages
```
http://localhost:3000/              - Home page
http://localhost:3000/usersignup    - Sign up page
http://localhost:3000/dashboard     - User dashboard
http://localhost:3000/cart          - Shopping cart
http://localhost:3000/products      - Product listing
```

## Available Scripts

### Development
```bash
npm run dev
```
Starts development server with hot reload

### Build for Production
```bash
npm run build
```
Creates optimized production build in `dist/` folder

### Preview Production Build
```bash
npm run preview
```
Preview the production build locally

### Lint Code
```bash
npm run lint
```
Check code for errors and style issues

## Environment Variables

The frontend uses these environment variables (already configured):

### Development (`.env.development`):
```env
VITE_API_GATEWAY_URL=http://localhost:8090
VITE_AUTH_SERVICE_URL=http://localhost:8090
VITE_PRODUCT_SERVICE_URL=http://localhost:8090
VITE_ORDER_SERVICE_URL=http://localhost:8090
VITE_CART_SERVICE_URL=http://localhost:8090
VITE_PAYMENT_SERVICE_URL=http://localhost:8090
VITE_CATEGORY_SERVICE_URL=http://localhost:8090
VITE_USER_SERVICE_URL=http://localhost:8090
```

All services point to API Gateway (port 8090) ✓

## Troubleshooting

### Issue: `npm install` fails
**Solution**:
```bash
# Clear npm cache
npm cache clean --force

# Delete node_modules and package-lock.json
rm -rf node_modules package-lock.json

# Reinstall
npm install
```

### Issue: Port 3000 already in use
**Solution**:
Vite will automatically use the next available port (3001, 3002, etc.)

Or specify a different port:
```bash
npm run dev -- --port 3001
```

### Issue: "Cannot connect to backend"
**Solution**:
1. Verify backend is running:
   ```bash
   curl http://localhost:8090/products
   ```
2. Check API Gateway is accessible
3. Check CORS configuration
4. Check browser console for errors

### Issue: Page shows old UI
**Solution**:
1. Hard refresh: `Ctrl + Shift + R` (Windows) or `Cmd + Shift + R` (Mac)
2. Clear browser cache
3. Check if you're using the correct route

### Issue: Hot reload not working
**Solution**:
1. Restart dev server
2. Check file permissions
3. Try: `npm run dev -- --force`

## Project Structure

```
frontend/
├── public/              # Static assets
├── src/
│   ├── assets/         # Images, fonts
│   ├── components/     # React components
│   │   ├── SignIn/
│   │   │   ├── SignIn.jsx          # Old SignIn
│   │   │   ├── SignInModern.jsx    # New Modern SignIn
│   │   │   └── SignInModern.css
│   │   ├── Cart/
│   │   ├── ProductDetails/
│   │   └── ...
│   ├── config/
│   │   └── api.config.js  # API configuration
│   ├── styles/
│   │   └── modern-theme.css  # New design system
│   ├── Page/           # Page components
│   ├── App.jsx         # Main app component
│   └── main.jsx        # Entry point
├── .env.development    # Dev environment variables
├── .env.production     # Prod environment variables
├── package.json        # Dependencies
└── vite.config.js      # Vite configuration
```

## Using the New Modern UI

### To Use New SignIn Component:

**Option 1: Update the route in App.jsx**
```javascript
// Change this:
import SignInPage from "./Page/SignInPage";

// To this:
import SignInModern from "./components/SignIn/SignInModern";

// Then update the route:
<Route path="/usersign" element={<SignInModern />} />
```

**Option 2: Create a new route**
```javascript
<Route path="/signin-modern" element={<SignInModern />} />
```
Then visit: http://localhost:3000/signin-modern

### Import the Modern Theme
Add to your main component or App.jsx:
```javascript
import "./styles/modern-theme.css";
```

## Next Steps

### 1. Create More Modern Components
Would you like me to create modern versions of:
- Sign Up page
- Dashboard
- Product cards
- Shopping cart
- Navigation bar

### 2. Test JWT Authentication
1. Start backend (minimal setup)
2. Start frontend
3. Test signup/signin flow
4. Verify JWT token storage
5. Test protected routes

### 3. Customize the Design
Edit these files to customize:
- `src/styles/modern-theme.css` - Design system
- `src/components/SignIn/SignInModern.css` - SignIn styles
- Color variables in `:root` section

## Quick Commands Reference

```bash
# Install dependencies
npm install

# Start development server
npm run dev

# Build for production
npm run build

# Preview production build
npm run preview

# Run linter
npm run lint

# Clear cache and reinstall
npm cache clean --force && rm -rf node_modules && npm install
```

## Testing Checklist

- [ ] Frontend starts without errors
- [ ] Can access http://localhost:3000
- [ ] New modern SignIn page loads
- [ ] Can sign in with test credentials
- [ ] JWT token is stored in localStorage
- [ ] Redirects to dashboard after login
- [ ] API calls go through port 8090
- [ ] No CORS errors in console
- [ ] Hot reload works when editing files

## Common Development Workflow

1. **Start Backend** (in one terminal):
   ```bash
   cd Ecom-Backend-Final
   rebuild-and-start-minimal.cmd
   ```

2. **Start Frontend** (in another terminal):
   ```bash
   cd frontend
   npm run dev
   ```

3. **Open Browser**:
   ```
   http://localhost:3000
   ```

4. **Make Changes**:
   - Edit files in `src/`
   - Save
   - Browser auto-refreshes

5. **Test**:
   - Test functionality
   - Check console for errors
   - Verify API calls

## Support

If you encounter issues:
1. Check browser console for errors
2. Check terminal for build errors
3. Verify backend is running
4. Check network tab in DevTools
5. Clear cache and restart

## Summary

**To start frontend**:
```bash
cd frontend
npm install  # First time only
npm run dev  # Every time
```

**Then open**: http://localhost:3000

The new modern UI is ready to use with JWT authentication already integrated!
