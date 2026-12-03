/**
 * RetailOS help knowledge base.
 *
 * Each topic describes how a feature works in the ACTUAL RetailOS app
 * (its real screens and navigation), in simple step-by-step language.
 * The assistant service selects the most relevant topics for a question
 * and gives them to the AI provider as grounding context, together with
 * a strict instruction to answer from this material and to admit when
 * the answer is not covered here.
 *
 * Keep this file in sync with the app: when a flow changes in Flutter,
 * update the matching topic in the same change.
 */
export const HELP_TOPICS = [
  {
    id: 'add-product',
    title: 'Add a new product',
    screens: ['products'],
    keywords: ['add product', 'new product', 'create product', 'product add'],
    content: `To add a new product:
1. Open the Products tab from the bottom navigation.
2. Tap the Add Product button.
3. Enter the product name, SKU, barcode (if available), selling price and category.
4. Add the opening stock quantity if you already have stock.
5. Tap Save. The product now appears in the Products list and can be billed from the POS screen.`,
  },
  {
    id: 'generate-invoice',
    title: 'Create a bill / invoice (POS billing)',
    screens: ['pos', 'dashboard'],
    keywords: ['invoice', 'bill', 'billing', 'generate invoice', 'checkout', 'pos'],
    content: `To create a bill or invoice:
1. Open the POS (billing) tab from the bottom navigation.
2. Add products to the bill by searching for them, or by entering/scanning a barcode.
3. Adjust quantities if needed and check the totals, discount and tax shown on the bill.
4. Select or add the customer if the sale is on credit or needs a customer record.
5. Choose the payment method (cash, card or UPI) and complete the payment.
6. The invoice is generated when the bill is completed, and it appears in Sales & Invoices History under Settings.`,
  },
  {
    id: 'scan-barcode',
    title: 'Scan a barcode',
    screens: ['pos', 'products', 'inventory'],
    keywords: ['barcode', 'scan', 'scanner', 'qr'],
    content: `To bill or find a product using a barcode:
1. On the POS screen, use the barcode option in the billing area.
2. Point the camera at the product barcode, or type the barcode number manually if you use a hardware scanner.
3. The matching product is added to the bill (on POS) or opened (from Products search).
If a barcode is not found, the product may not have that barcode saved yet. Open Products, edit the product, and add the barcode exactly as printed on the package.`,
  },
  {
    id: 'stock-incorrect',
    title: 'Why stock quantity may look incorrect',
    screens: ['inventory', 'products'],
    keywords: ['stock incorrect', 'stock wrong', 'quantity incorrect', 'stock mismatch', 'inventory wrong', 'stock quantity'],
    content: `If a stock quantity looks incorrect, check these common causes:
1. Branch: stock is tracked per branch. Make sure you are viewing the branch where the stock was received.
2. Purchase not received: creating a purchase order does not add stock. Stock increases only when the purchase is received (Purchases -> open the purchase -> Receive stock).
3. Partial receiving: if only part of a purchase was received, only that quantity was added.
4. Recent billing: completed bills reduce stock immediately for the branch that made the sale.
You can ask me "which products are low in stock" and I will check the live inventory for your current business and branch.`,
  },
  {
    id: 'add-branch',
    title: 'Add a new branch',
    screens: ['settings'],
    keywords: ['add branch', 'new branch', 'branch add', 'another store', 'second branch'],
    content: `To add a new branch:
1. Open the Settings tab.
2. Open the Branches section.
3. Tap Add Branch and enter the branch name, location and phone number.
4. Save. The branch is created under your business, and stock and purchases can then be managed for it separately.
Note: branch management actions may require the OWNER or MANAGER role.`,
  },
  {
    id: 'record-purchase',
    title: 'Record a purchase from a supplier',
    screens: ['purchases'],
    keywords: ['purchase', 'record purchase', 'supplier purchase', 'buy stock', 'purchase order'],
    content: `To record a purchase:
1. Open Purchases from Settings (Store Modules) or the Purchases section.
2. Tap Create Purchase and choose the branch and supplier.
3. Add the products with ordered quantities and unit costs.
4. Save the purchase order. This does NOT change stock yet.
5. When the goods arrive, open the purchase and choose Receive Stock, enter the received quantities, and confirm. Inventory increases only at this receiving step.`,
  },
  {
    id: 'todays-sales',
    title: "Check today's sales",
    screens: ['dashboard', 'reports'],
    keywords: ["today's sales", 'todays sales', 'sales today', 'today sales', 'daily sales'],
    content: `To check today's sales:
1. Open the Home (Dashboard) tab — the top cards show today's sales total and number of orders.
2. For detail, open Reports to see sales trends, or Settings -> Sales & Invoices History to see individual invoices.
Note: live sales answers from the assistant depend on the sales module being connected for your store. If I say sales data is not available yet, please check the Dashboard and Reports screens directly.`,
  },
  {
    id: 'add-customer',
    title: 'Add a customer',
    screens: ['customers', 'pos'],
    keywords: ['add customer', 'add a customer', 'new customer', 'customer add', 'create customer'],
    content: `To add a customer:
1. Open Customers from Settings (Store Modules) or during billing.
2. Tap Add Customer.
3. Enter the customer's name and mobile number (address and credit limit are optional).
4. Save. The customer can now be selected on bills and their balance can be tracked.`,
  },
  {
    id: 'create-staff',
    title: 'Create a staff account',
    screens: ['settings'],
    keywords: ['staff', 'employee', 'cashier', 'add staff', 'staff account', 'team member', 'user account'],
    content: `To add a staff member:
1. Open the Settings tab and open the Staff section.
2. Tap Add Staff and enter their name, contact details and role (for example CASHIER, MANAGER or INVENTORY_STAFF).
3. Save and share their sign-in details with them securely.
Roles decide what a person can do: OWNER has full access, MANAGER can manage operations, CASHIER mainly bills, and INVENTORY_STAFF manages stock. Only an OWNER should manage staff access.`,
  },
  {
    id: 'billing-sync',
    title: 'Billing not syncing — troubleshooting',
    screens: ['pos'],
    keywords: ['not syncing', 'sync', 'syncing', 'offline', 'data not updating', 'not saving'],
    content: `If billing data does not seem to sync:
1. Check the device's internet connection (Wi-Fi or mobile data).
2. Make sure you are still signed in — if the session expired, sign in again.
3. Close and reopen the app and check the bill in Sales & Invoices History.
4. If a bill is missing after these steps, note the bill time and amount and contact support before re-entering it, to avoid a duplicate invoice.`,
  },
  {
    id: 'monthly-profit',
    title: 'View monthly profit',
    screens: ['reports', 'dashboard'],
    keywords: ['profit', 'monthly profit', 'earnings', 'p&l', 'loss', 'margin'],
    content: `To view monthly profit:
1. Open the Reports tab.
2. Choose the monthly period at the top.
3. The profit summary shows sales minus purchase costs and expenses recorded for that month.
For accurate profit, make sure purchases are received with correct unit costs and expenses are recorded in the Expenses section.`,
  },
  {
    id: 'offline-billing',
    title: 'Use offline billing',
    screens: ['pos'],
    keywords: ['offline billing', 'offline', 'no internet', 'without internet'],
    content: `About offline billing:
1. RetailOS is designed so billing can continue when the internet drops — keep billing from the POS screen as usual.
2. When the connection returns, keep the app open for a short time so pending data can update.
3. If you reinstall the app or clear its data while offline bills are pending, those bills can be lost — avoid doing that until you are back online and synced.`,
  },
  {
    id: 'change-password',
    title: 'Change your password',
    screens: ['settings'],
    keywords: ['change password', 'password change', 'reset password', 'forgot password'],
    content: `To change your password while signed in:
1. Open the Settings tab.
2. Open your account/profile settings.
3. Choose Change Password, enter your current password and a new password of at least 8 characters.
4. Save. Other signed-in sessions may need to sign in again.
If you are signed out and forgot your password, use the Forgot Password option on the sign-in screen.`,
  },
  {
    id: 'low-stock',
    title: 'Find low-stock products',
    screens: ['inventory', 'dashboard'],
    keywords: ['low stock', 'low in stock', 'out of stock', 'reorder', 'running low'],
    content: `To find products that are running low:
1. Open the Inventory section, or check the low-stock alerts on the Dashboard.
2. Products at or below the low-stock level are highlighted.
You can also ask me "which products are low in stock" and I will check your live inventory and list them.`,
  },
];

/**
 * Selects the most relevant help topics for a question.
 * Keyword matches score highest; a screen match gives a smaller boost
 * so that, for example, billing questions asked from the POS screen
 * prefer POS topics. Returns at most `limit` topics.
 */
export function findRelevantTopics(message, screen, limit = 3) {
  const text = (message || '').toLowerCase();
  const screenKey = (screen || '').toLowerCase();

  const scored = HELP_TOPICS.map((topic) => {
    let score = 0;
    for (const keyword of topic.keywords) {
      if (text.includes(keyword)) score += 3;
    }
    if (screenKey && topic.screens.includes(screenKey)) score += 1;
    return { topic, score };
  }).filter((entry) => entry.score > 0);

  scored.sort((a, b) => b.score - a.score);
  return scored.slice(0, limit).map((entry) => entry.topic);
}
