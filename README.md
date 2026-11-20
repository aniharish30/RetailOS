# RetailOS — Mobile Client Application

> *"One platform. Every retail business."*

A production-quality dark-mode retail management and POS application built with Flutter, designed with a premium fintech-inspired dark aesthetic, emerald-green brand accents, tabular numeral metrics, and 4px-grid spacing.

---

## 🎨 Design Tokens & Visual Language

- **Main Application Background:** `#101312` (Charcoal Black)
- **Secondary Background:** `#141A17`
- **Surface / Card Background:** `#1A211E`
- **Surface Variant (Elevated):** `#202824`
- **Input Background:** `#171E1A`
- **Primary Brand Accent:** `#00D68F` (Emerald Green)
- **Secondary Brand Accent:** `#00A86B` (Deep Emerald)
- **Border / Outline:** `#29312D`
- **Primary Text:** `#FFFFFF`
- **Secondary Text:** `#A5AEA9`
- **Muted Text:** `#727D76`
- **Status Colors:**
  - Success: `#00D68F`
  - Warning: `#E5A12B`
  - Error: `#FF6262`
  - Info: `#55A8FF`
- **Typography:** Inter (Primary text) + JetBrains Mono (Tabular financial metrics)

---

## 📱 Modules & Screens Implemented

### 1. Module A: Splash & Authentication
- `SplashScreen`: Emerald glowing logo, brand tagline, and circular loader matching Page 1 DslDocument.
- `WelcomeScreen`: Hero brand showcase, value pillars, and fast onboarding trigger.
- `LoginScreen`: Email/phone login, password toggle, demo shortcut.
- `RegisterScreen`: Merchant registration with term compliance.
- `ForgotPasswordScreen`: 6-digit OTP verification flow.

### 2. Module B: Business Onboarding
- `BusinessTypeScreen`: Supermarket, Grocery, Clothing, Electronics, Wholesale, and General Retail categories.
- `BusinessInfoScreen`: Store name, owner, branch, base currency (`INR ₹`) and GST regime.
- `OnboardingCompletionScreen`: Provisioning confirmation and direct entry to Dashboard.

### 3. Module C: Business Dashboard & Analytics
- `DashboardScreen`:
  - Financial pulse metrics: Today's sales (`₹84,590.00`), Total orders (`248`), Gross profit (`₹18,450.00`), Average order value (`₹341.09`).
  - Interactive trailing 7-day revenue curve with gradient fill.
  - Low stock warning banners (`Cooking Oil 1L`, `Fresh Milk 500ml`).
  - Live transaction stream.
- `SalesAnalyticsScreen`: Daily, weekly, monthly time filters, category sales distribution, and payment tender breakdown.
- `NotificationsScreen`: Low-stock triggers, sales receipts, and cashier activity logs.

### 4. Module D: Product Management
- `ProductsListScreen`: Search, category filtering, grid/list view switcher, stock badges.
- `AddProductScreen`: SKU, barcode scanning, purchase price, selling price, GST tax rates, units.
- `ProductDetailScreen`: Detailed profit margin (`%`), cost vs selling price, variants (clothing sizes/colors), quick add-to-cart.

### 5. Module E: Inventory Management
- `InventoryScreen`: Total inventory valuation at cost, total warehouse units, low-stock filter.
- `StockAdjustmentScreen`: Physical recount audits, damage adjustments, and stock reconciliation.

### 6. Module F: High-Speed POS Billing
- `PosScreen`: Rapid product grid, barcode scanner tap, instant cart addition.
- `CartSheet`: Quantity adjusters, discount calculation, GST tax breakdown.
- `CheckoutModal`: Cash calculation with change due, dynamic UPI QR code generator, Card, Split payment.
- `PaymentSuccessScreen`: Instant receipt confirmation and navigation to thermal invoice.
- `InvoiceScreen`: Compliant tax invoice with GSTIN, 80mm thermal receipt format, WhatsApp/Email sharing, and PDF export.

### 7. Module G: Sales History & Returns
- `SalesHistoryScreen`: Historical invoices and status filters.
- `SaleDetailScreen`: Full sale audit and restock refund dialog.

### 8. Module H: Customer Management
- `CustomerListScreen`: Directory with total purchases, visit frequency, and loyalty points.

### 9. Module I: Suppliers & POs
- `SupplierListScreen`: Vendor address book, cumulative purchase volumes.

### 10. Module J: Expense Management
- `ExpenseListScreen`: Store overheads, electricity bills, packaging costs, and ledger additions.

### 11. Module K: Reports & P&L
- `ReportsScreen`: Consolidated financial & operational reporting hub.
- `ProfitLossScreen`: Detailed distinction between Gross Revenue, GST tax collected, Net Sales, COGS, Gross Margin, Overheads, and Net Operating Profit (EBITDA).

### 12. Module L: Staff Management
- `StaffListScreen`: Employee directory and role permissions (Owner, Manager, Cashier, Inventory Clerk).

### 13. Module M: Multi-Branch Sync
- `BranchListScreen`: Multi-outlet network (Indiranagar Main, Jayanagar Hub, Whitefield Tech Corridor) with live comparison.

### 14. Module N: Settings & SaaS Plans
- `SettingsScreen`: Store profile, hardware printer configs, operational shortcuts.
- `SubscriptionScreen`: RetailOS Growth Pro subscription tier management.

---

## 🚀 How to Run

```bash
cd retailOs/retailos-frontend
flutter pub get
flutter run
```
