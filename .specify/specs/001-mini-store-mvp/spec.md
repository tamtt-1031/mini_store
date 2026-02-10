# Feature Specification: Mini Store MVP - E-Commerce Platform

**Feature Branch**: `001-mini-store-mvp`  
**Created**: 2026-02-10  
**Status**: Draft  
**Input**: User description: "Ứng dụng web bán hàng online đơn giản: danh mục, giỏ hàng, thanh toán giả lập. Hiển thị Product, Category, người dùng thêm vào Cart và Checkout (giả lập thanh toán). Admin quản lý tồn kho, giá, publish/unpublish."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Browse Products by Category (Priority: P1)

As a customer, I want to browse products organized by categories so that I can easily find items I'm interested in purchasing.

**Why this priority**: This is the foundation of the e-commerce experience. Without the ability to view products, no other functionality matters. This delivers immediate value by allowing users to see what's available for purchase.

**Independent Test**: Can be fully tested by navigating to the homepage, viewing the category list, clicking a category, and seeing filtered products. Delivers value as a product catalog even without cart/checkout functionality.

**Acceptance Scenarios**:

1. **Given** I am on the homepage, **When** I view the page, **Then** I should see a list of all available product categories
2. **Given** I click on a category, **When** the category page loads, **Then** I should see all published products in that category with their images, names, and prices
3. **Given** I am viewing products in a category, **When** a product is unpublished by admin, **Then** it should not appear in the category listing
4. **Given** I am viewing a product list, **When** I click on a product, **Then** I should see detailed product information (description, price, stock availability)
5. **Given** I am viewing products, **When** a product is out of stock, **Then** I should see "Out of Stock" indicator and cannot add to cart

---

### User Story 2 - Shopping Cart Management (Priority: P1)

As a customer, I want to add products to a shopping cart and manage quantities so that I can purchase multiple items in a single transaction.

**Why this priority**: Cart functionality is essential for e-commerce. It allows users to collect items before checkout and is required for the complete purchase flow.

**Independent Test**: Can be tested by adding products to cart, updating quantities, removing items, and viewing cart total. Delivers value by allowing users to prepare their purchase even without payment functionality.

**Acceptance Scenarios**:

1. **Given** I am viewing a product with available stock, **When** I click "Add to Cart", **Then** the product should be added to my cart and cart count should increase
2. **Given** I have items in my cart, **When** I view the cart page, **Then** I should see all items with their names, quantities, unit prices, and subtotals
3. **Given** I am on the cart page, **When** I increase/decrease quantity, **Then** the subtotal and total should update in real-time
4. **Given** I am on the cart page, **When** I remove an item, **Then** it should be removed from the cart and totals should recalculate
5. **Given** I try to add more items than available stock, **When** I update quantity, **Then** I should see an error message and quantity should be limited to available stock
6. **Given** I am a guest user, **When** I add items to cart and refresh the page, **Then** my cart items should persist (via local storage/cookies)
7. **Given** I have an empty cart, **When** I view the cart page, **Then** I should see "Your cart is empty" message with a link to continue shopping

---

### User Story 3 - Simulated Checkout Process (Priority: P1)

As a customer, I want to complete a checkout process so that I can finalize my purchase.

**Why this priority**: Checkout completes the customer purchase journey. While payment is simulated, the flow demonstrates the complete e-commerce cycle.

**Independent Test**: Can be tested by going through the entire checkout flow from cart to order confirmation. Delivers value by demonstrating a complete purchase experience.

**Acceptance Scenarios**:

1. **Given** I have items in my cart, **When** I click "Proceed to Checkout", **Then** I should be taken to the checkout page
2. **Given** I am on the checkout page, **When** the page loads, **Then** I should see order summary (items, quantities, prices, total)
3. **Given** I am on the checkout page, **When** I fill in shipping information (name, address, phone), **Then** all required fields should be validated
4. **Given** I have completed shipping information, **When** I select "Simulated Payment" and click "Place Order", **Then** the order should be created with status "Pending"
5. **Given** I have placed an order, **When** the order is confirmed, **Then** I should see an order confirmation page with order number and details
6. **Given** I have completed checkout, **When** I return to the cart, **Then** my cart should be empty
7. **Given** I am checking out, **When** a product in my cart becomes out of stock, **Then** I should receive an error message and be unable to complete checkout

---

### User Story 4 - Admin Dashboard & Navigation (Priority: P2)

As an admin, I want to access a centralized dashboard after login so that I can quickly view store status and navigate to management features.

**Why this priority**: Dashboard is the entry point to all admin features. It provides overview and quick access to critical functions.

**Independent Test**: Can be tested by logging in as admin and viewing dashboard with statistics and navigation. Delivers value as a unified admin interface.

**Acceptance Scenarios**:

1. **Given** I am not logged in, **When** I visit `/admin`, **Then** I should be redirected to the admin login page
2. **Given** I am on the admin login page, **When** I enter valid credentials and submit, **Then** I should be taken to the admin dashboard
3. **Given** I am on the admin dashboard, **When** the page loads, **Then** I should see summary statistics (total products, total orders, low stock count, recent orders)
4. **Given** I am on the admin dashboard, **When** I view the page, **Then** I should see navigation menu with links to Products, Categories, Inventory, Orders, and Logout
5. **Given** I am logged in as admin, **When** I navigate to any admin page, **Then** I should see consistent navigation sidebar/header
6. **Given** I am on any admin page, **When** I click "Logout", **Then** I should be logged out and redirected to the login page
7. **Given** I am not logged in, **When** I try to access any admin URL directly, **Then** I should be redirected to the login page

---

### User Story 5 - Admin Product Management (Priority: P2)

As an admin, I want to manage products (create, edit, publish/unpublish, delete) so that I can control what customers see in the store.

**Why this priority**: Product management is essential for store operation but can be done initially through database seeding. This is P2 because the store can function with pre-loaded products while this UI is being built.

**Independent Test**: Can be tested by logging in as admin, creating/editing products, and verifying changes appear on the customer-facing site. Delivers value as a self-service product management tool.

**Acceptance Scenarios**:

1. **Given** I am logged in as admin, **When** I navigate to admin products page, **Then** I should see a table of all products (published and unpublished) with columns: image, name, category, price, stock, status, actions
2. **Given** I am viewing the products table, **When** I look at the status column, **Then** I should clearly see which products are published vs unpublished
3. **Given** I am in the admin products page, **When** I click "Add New Product", **Then** I should see a form to create a new product
4. **Given** I am creating a product, **When** I fill in required fields (name, description, price, category, stock quantity) and save, **Then** the product should be created as "unpublished" by default
5. **Given** I am creating a product, **When** I leave required fields empty and submit, **Then** I should see validation error messages
6. **Given** I am viewing a product in admin table, **When** I click the "Edit" action, **Then** I should see the edit form pre-filled with current product data
7. **Given** I am editing a product, **When** I update any field and save, **Then** the changes should be saved and I should see a success message
8. **Given** I am editing a product, **When** I update the price or stock quantity and save, **Then** the changes should be immediately reflected on the customer-facing site
9. **Given** I am viewing an unpublished product, **When** I click "Publish", **Then** the product should become visible to customers immediately
10. **Given** I am viewing a published product, **When** I click "Unpublish", **Then** the product should be hidden from customers but remain in the database
11. **Given** I am managing products, **When** I upload a product image, **Then** the image should be stored and displayed on the product page
12. **Given** I am editing a product with an existing image, **When** I upload a new image, **Then** the old image should be replaced
13. **Given** I am viewing a product in admin table, **When** I click "Delete", **Then** I should see a confirmation dialog
14. **Given** I confirm product deletion, **When** the product has no associated orders, **Then** the product should be deleted successfully
15. **Given** I try to delete a product, **When** the product exists in past orders, **Then** I should see an error message preventing deletion
16. **Given** I am on the products page, **When** I use the search/filter function, **Then** I should see filtered results matching my criteria
17. **Given** I have many products, **When** viewing the products table, **Then** I should see pagination controls

---

### User Story 6 - Admin Inventory Management (Priority: P2)

As an admin, I want to manage product inventory (stock levels, prices) with dedicated inventory tools so that I can keep the store up-to-date and prevent overselling efficiently.

**Why this priority**: Inventory management is crucial for operational accuracy. While it can be handled through product editing, dedicated inventory tools with bulk operations and low-stock filtering improve efficiency significantly.

**Independent Test**: Can be tested by updating stock levels and prices in admin inventory page, using filters, and verifying changes reflect correctly in customer views. Delivers value as an inventory control system.

**Acceptance Scenarios**:

1. **Given** I am in the admin panel, **When** I navigate to the inventory page, **Then** I should see all products in a table with columns: name, category, current stock, current price, last updated, actions
2. **Given** I am viewing the inventory page, **When** I look at the stock levels, **Then** products with stock < 10 should be highlighted or marked with a warning indicator
3. **Given** I am viewing inventory, **When** I click the "Low Stock" filter, **Then** I should see only products with stock quantity below 10 items
4. **Given** I am viewing inventory, **When** I can filter by category, **Then** I should see only products in that category
5. **Given** I am viewing a product's inventory row, **When** I click to edit stock quantity, **Then** I should be able to update the quantity inline or in a modal
6. **Given** I am updating stock quantity, **When** I enter a new value and save, **Then** the new quantity should be saved and reflected immediately
7. **Given** I am updating stock quantity, **When** I enter a negative value, **Then** I should see a validation error
8. **Given** I update stock to 0, **When** customers view the product, **Then** they should see "Out of Stock" and cannot add to cart
9. **Given** I am viewing a product's inventory row, **When** I click to edit price, **Then** I should be able to update the price inline or in a modal
10. **Given** I am updating prices, **When** I change a product's price and save, **Then** the new price should be reflected on the customer site immediately
11. **Given** I am updating prices, **When** I enter a negative or zero value, **Then** I should see a validation error requiring positive price
12. **Given** a customer is viewing a cart, **When** I change a product's price, **Then** the cart should reflect the new price on next page load
13. **Given** I am on the inventory page, **When** I select multiple products for bulk update, **Then** I should be able to update stock or price for all selected items at once
14. **Given** I update inventory (stock or price), **When** the change is saved, **Then** an audit log entry should be created recording the change, timestamp, and admin who made it
15. **Given** I am viewing inventory, **When** I click "View Audit Log" for a product, **Then** I should see a history of all inventory changes for that product
16. **Given** a customer is checking out, **When** I reduce stock below their cart quantity, **Then** they should receive an error at checkout preventing order completion

---

### User Story 7 - Admin Category Management (Priority: P3)

As an admin, I want to create and manage product categories so that I can organize the product catalog effectively.

**Why this priority**: Category management improves organization but can initially work with predefined categories. This is P3 because basic categories can be seeded in the database.

**Independent Test**: Can be tested by creating new categories, editing categories, assigning products to them, and viewing the updated category navigation. Delivers value as a catalog organization tool.

**Acceptance Scenarios**:

1. **Given** I am in the admin panel, **When** I navigate to categories page, **Then** I should see a list of all categories with columns: name, description, product count, actions
2. **Given** I am viewing categories, **When** I click "Add Category", **Then** I should see a form with fields for name and description
3. **Given** I am creating a category, **When** I fill in the name and submit, **Then** the category should be created and slug should be auto-generated
4. **Given** I am creating a category, **When** I leave the name empty and submit, **Then** I should see a validation error
5. **Given** I am viewing a category in the list, **When** I click "Edit", **Then** I should see the edit form pre-filled with current category data
6. **Given** I am editing a category, **When** I update its name and save, **Then** the change should reflect in customer-facing navigation
7. **Given** I am editing a category, **When** I update its description, **Then** the updated description should appear on the category page
8. **Given** I am managing categories, **When** I try to delete a category, **Then** I should see a confirmation dialog
9. **Given** I am deleting a category, **When** the category has no products, **Then** it should be deleted successfully
10. **Given** I am deleting a category, **When** the category has products, **Then** I should be prompted to either: (a) reassign products to another category, or (b) cancel deletion
11. **Given** I choose to reassign products, **When** I select a target category and confirm, **Then** all products should be moved to the target category and the original category should be deleted
12. **Given** I am viewing the categories list, **When** I look at the product count column, **Then** I should see the accurate count of products in each category

---

### User Story 8 - Admin Order Management (Priority: P3)

As an admin, I want to view and manage customer orders so that I can track sales and handle order fulfillment.

**Why this priority**: Order viewing is important for business operations but is P3 because orders are created automatically through customer checkout. This interface adds convenience for admin monitoring.

**Independent Test**: Can be tested by placing customer orders and then viewing/managing them in admin panel. Delivers value as an order tracking and management system.

**Acceptance Scenarios**:

1. **Given** I am in the admin panel, **When** I navigate to orders page, **Then** I should see a list of all orders with columns: order number, customer name, date, total amount, status, actions
2. **Given** I am viewing the orders list, **When** I look at the table, **Then** orders should be sorted by date (newest first) by default
3. **Given** I am viewing orders, **When** I use the status filter, **Then** I should see only orders with the selected status (e.g., Pending, Processing, Completed, Cancelled)
4. **Given** I am viewing orders, **When** I use the search function, **Then** I should be able to search by order number, customer name, or email
5. **Given** I am viewing orders, **When** I use the date range filter, **Then** I should see only orders placed within the selected date range
6. **Given** I am viewing an order in the list, **When** I click on the order number or "View" action, **Then** I should see the full order details page
7. **Given** I am viewing order details, **When** the page loads, **Then** I should see: customer information (name, email, phone, shipping address), order items (product names, quantities, prices, subtotals), order summary (subtotal, tax, total), order status, payment status, order number, and order date
8. **Given** I am viewing order details, **When** I look at the order items, **Then** I should see the product details as they were at the time of order (snapshot)
9. **Given** I am viewing order details, **When** I click on a product name, **Then** I should be taken to that product's admin edit page (if product still exists)
10. **Given** I am viewing order details, **When** I click "Update Status", **Then** I should be able to change the order status (Pending → Processing → Shipped → Delivered, or Cancelled)
11. **Given** I am viewing order details, **When** I update the order status and save, **Then** the status should be updated and an audit log entry should be created
12. **Given** I am viewing order details, **When** I click "Print Order" or similar, **Then** I should get a printer-friendly version of the order
13. **Given** I am on the orders page, **When** I view summary statistics, **Then** I should see: total orders today, total revenue today, pending orders count, recent orders (last 5)
14. **Given** orders exist in the system, **When** I access the admin dashboard, **Then** I should see a summary of recent orders and order statistics

---

### Edge Cases

- **What happens when** a customer tries to checkout with an empty cart?
  - System should prevent checkout and display "Your cart is empty" message
  
- **What happens when** two customers try to purchase the last item simultaneously?
  - First successful checkout should decrement stock; second should receive "Out of stock" error
  
- **What happens when** an admin sets negative stock or price?
  - System should validate and reject negative values with error message
  
- **What happens when** a product image fails to upload?
  - System should show error message and allow retry; product should be saveable without image (placeholder used)
  
- **What happens when** a customer's cart contains a product that gets deleted?
  - Cart should gracefully handle deleted products, show warning, and allow removal
  
- **What happens when** the simulated payment fails?
  - Customer should see error message and remain on checkout page with order not created
  
- **What happens when** a customer tries to add more than available stock to cart?
  - System should limit quantity to available stock and show notification
  
- **What happens when** an admin tries to unpublish a product that's in active carts?
  - Product should be unpublished; customers can still checkout with items already in cart but new customers cannot add it

- **What happens when** an admin tries to access admin panel without logging in?
  - System should redirect to admin login page

- **What happens when** an admin's session expires?
  - System should redirect to login page and preserve the URL they were trying to access

- **What happens when** multiple admins edit the same product simultaneously?
  - Last save wins; consider implementing optimistic locking or conflict detection in future

- **What happens when** an admin updates product price while customers have it in cart?
  - Cart shows new price on next page load; order uses price at time of order placement

- **What happens when** an admin views an order for a deleted product?
  - Order should show product snapshot (name, price at time of order) even if product is deleted

- **What happens when** admin dashboard API is slow to load statistics?
  - Show loading indicators; implement caching for dashboard statistics

- **What happens when** an admin tries to delete a category with 100+ products?
  - Show warning about number of products; require explicit reassignment before deletion

## Requirements *(mandatory)*

### Functional Requirements

#### Customer-Facing Features

- **FR-001**: System MUST display all published products organized by categories
- **FR-002**: System MUST show product details including name, description, price, image, and stock availability
- **FR-003**: System MUST allow customers to add published, in-stock products to shopping cart
- **FR-004**: System MUST persist cart data for guest users using browser storage (localStorage/cookies)
- **FR-005**: System MUST allow customers to update product quantities in cart
- **FR-006**: System MUST allow customers to remove items from cart
- **FR-007**: System MUST calculate cart totals (subtotal, tax if applicable, total) in real-time
- **FR-008**: System MUST prevent customers from adding out-of-stock products to cart
- **FR-009**: System MUST validate stock availability during checkout process
- **FR-010**: System MUST collect shipping information (name, address, phone, email) during checkout
- **FR-011**: System MUST validate all checkout form inputs (required fields, email format, phone format)
- **FR-012**: System MUST support simulated payment processing (no real payment gateway integration)
- **FR-013**: System MUST create order records with unique order numbers upon successful checkout
- **FR-014**: System MUST display order confirmation page with order details after successful checkout
- **FR-015**: System MUST clear cart after successful order completion
- **FR-016**: System MUST prevent checkout when cart contains out-of-stock items

#### Admin Features - Authentication & Navigation

- **FR-017**: System MUST provide admin authentication using Devise with email and password
- **FR-018**: System MUST redirect unauthenticated users to login page when accessing admin URLs
- **FR-019**: System MUST provide admin dashboard as landing page after login
- **FR-020**: System MUST display navigation menu in admin panel with links to: Dashboard, Products, Categories, Inventory, Orders, Logout
- **FR-021**: System MUST show admin user info (email) in admin header/navigation
- **FR-022**: System MUST implement session timeout for admin users (configurable, default 30 minutes)
- **FR-023**: System MUST allow admin logout from any admin page

#### Admin Features - Dashboard

- **FR-024**: System MUST display summary statistics on admin dashboard: total products count, published products count, total orders count, total revenue, low stock products count (stock < 10)
- **FR-025**: System MUST display recent orders list on dashboard (last 5-10 orders)
- **FR-026**: System MUST display low stock alerts on dashboard
- **FR-027**: System MUST provide quick action links on dashboard to common tasks (Add Product, View Orders, etc.)

#### Admin Features - Product Management

- **FR-028**: System MUST allow admins to view all products in a paginated table
- **FR-029**: System MUST display product information in admin table: thumbnail, name, category, price, stock, published status, action buttons
- **FR-030**: System MUST allow admins to create new products with fields: name, description, price, category, stock quantity, image
- **FR-031**: System MUST set new products as "unpublished" by default
- **FR-032**: System MUST allow admins to edit all product fields
- **FR-033**: System MUST allow admins to publish/unpublish products with single click toggle
- **FR-034**: System MUST allow admins to delete products that have no associated orders
- **FR-035**: System MUST prevent deletion of products that exist in order history
- **FR-036**: System MUST allow admins to upload and replace product images
- **FR-037**: System MUST validate product inputs: name required, price > 0, stock >= 0
- **FR-038**: System MUST support product search and filtering in admin product list
- **FR-039**: System MUST show validation errors inline in product forms

#### Admin Features - Inventory Management

- **FR-040**: System MUST provide dedicated inventory management page
- **FR-041**: System MUST display all products with current stock and price in inventory view
- **FR-042**: System MUST highlight low stock products (stock < 10) in inventory view
- **FR-043**: System MUST allow filtering inventory by: low stock, category, published status
- **FR-044**: System MUST allow inline editing of stock quantity and price
- **FR-045**: System MUST validate inventory updates: stock >= 0, price > 0
- **FR-046**: System MUST support bulk inventory updates for multiple products
- **FR-047**: System MUST create audit log entries for all inventory changes (stock and price updates)
- **FR-048**: System MUST display inventory change history/audit log for each product
- **FR-049**: System MUST show last updated timestamp for inventory changes

#### Admin Features - Category Management

- **FR-050**: System MUST allow admins to view all categories with product counts
- **FR-051**: System MUST allow admins to create new categories with name and description
- **FR-052**: System MUST auto-generate URL-friendly slugs for categories
- **FR-053**: System MUST allow admins to edit category name and description
- **FR-054**: System MUST allow admins to delete categories without products
- **FR-055**: System MUST require product reassignment before deleting categories with products
- **FR-056**: System MUST validate category inputs: name required, slug unique

#### Admin Features - Order Management

- **FR-057**: System MUST allow admins to view all orders in paginated list
- **FR-058**: System MUST display order information in list: order number, customer name, date, total, status
- **FR-059**: System MUST allow filtering orders by: status, date range
- **FR-060**: System MUST allow searching orders by: order number, customer name, email
- **FR-061**: System MUST allow admins to view full order details including: customer info, shipping address, order items with snapshots, totals, status history
- **FR-062**: System MUST allow admins to update order status (Pending → Processing → Shipped → Delivered, or Cancelled)
- **FR-063**: System MUST create audit log entries for order status changes
- **FR-064**: System MUST provide printable order view for fulfillment
- **FR-065**: System MUST preserve order item details (product name, price) even if product is modified or deleted

#### Data Integrity

- **FR-066**: System MUST use pessimistic locking for inventory updates to prevent overselling
- **FR-067**: System MUST ensure all database transactions are ACID-compliant
- **FR-068**: System MUST validate all inputs on both client and server side
- **FR-069**: System MUST enforce data constraints at database level (foreign keys, not null, check constraints)
- **FR-070**: System MUST create audit logs for critical operations (orders, inventory changes, price changes, order status updates)

#### Security

- **FR-071**: System MUST hash admin passwords using bcrypt with appropriate cost factor
- **FR-072**: System MUST validate and sanitize all user inputs to prevent injection attacks
- **FR-073**: System MUST implement session management for admin authentication with secure cookies
- **FR-074**: System MUST implement rate limiting on authentication endpoints (max 5 login attempts per minute per IP)
- **FR-075**: System MUST enforce HTTPS in production environment
- **FR-076**: System MUST implement CSRF protection for all state-changing operations
- **FR-077**: System MUST sanitize file uploads (images) to prevent malicious content
- **FR-078**: System MUST implement authorization checks on all admin actions using Pundit or similar

### Key Entities

- **Product**: Represents items for sale
  - Attributes: ID, name, description, price, stock_quantity, category_id, image_url, published_status, created_at, updated_at
  - Relationships: Belongs to one Category, can be in many CartItems, can be in many OrderItems

- **Category**: Organizes products into groups
  - Attributes: ID, name, description, slug, created_at, updated_at
  - Relationships: Has many Products

- **Cart**: Temporary shopping container for customers
  - Attributes: ID, session_id/user_id, created_at, updated_at
  - Relationships: Has many CartItems
  - Note: For guest users, stored in browser localStorage; for future logged-in users, in database

- **CartItem**: Individual product in a cart
  - Attributes: ID, cart_id, product_id, quantity, added_at
  - Relationships: Belongs to one Cart, references one Product

- **Order**: Completed purchase record
  - Attributes: ID, order_number, customer_name, customer_email, customer_phone, shipping_address, total_amount, payment_status, order_status, created_at, updated_at
  - Relationships: Has many OrderItems

- **OrderItem**: Product snapshot in an order
  - Attributes: ID, order_id, product_id, product_name (snapshot), quantity, unit_price (snapshot), subtotal
  - Relationships: Belongs to one Order, references one Product
  - Note: Stores product details as snapshot to preserve order history even if product changes

- **Admin**: Administrative user
  - Attributes: ID, email, encrypted_password, reset_password_token, reset_password_sent_at, remember_created_at, created_at, updated_at
  - Relationships: None for MVP (no direct associations to products/orders)
  - Note: Uses Devise for authentication; only admin authentication needed for MVP; customer accounts in future phase
  - Audit: All admin actions on inventory and orders should be tracked

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Customers can browse and view products within 3 seconds of page load
- **SC-002**: Customers can complete the entire purchase flow (browse → add to cart → checkout → confirmation) in under 5 minutes
- **SC-003**: System successfully prevents overselling - no orders accepted when stock is 0
- **SC-004**: Cart persistence works for guest users - cart items survive page refresh 100% of the time
- **SC-005**: Admins can publish/unpublish products and changes are reflected on customer site within 1 second (on refresh)
- **SC-006**: Admins can update inventory and prices in under 30 seconds per product
- **SC-007**: System handles at least 50 concurrent users browsing products without performance degradation (page load < 3 seconds)
- **SC-008**: 95% of valid checkout attempts complete successfully without errors
- **SC-009**: All critical operations (order creation, inventory updates, order status changes) are logged in audit trail
- **SC-010**: Admin panel is accessible only to authenticated admin users (unauthorized access blocked 100% of the time)
- **SC-011**: Mobile users can complete purchase flow with same success rate as desktop users
- **SC-012**: System validation catches and rejects 100% of invalid inputs (negative prices, negative stock, missing required fields)
- **SC-013**: Admin dashboard loads within 2 seconds showing accurate statistics
- **SC-014**: Admin can navigate between all admin pages without re-authentication (within session timeout)

### Business Metrics

- **SC-015**: System provides complete audit trail for inventory reconciliation
- **SC-016**: Low-stock alerts help admins prevent stockouts (visible when stock < 10)
- **SC-017**: Order confirmation provides clear order number for customer service reference
- **SC-018**: Admin dashboard provides at-a-glance business metrics (orders, revenue, inventory alerts)
- **SC-019**: Admin can find any order within 30 seconds using search/filters

### Technical Metrics

- **SC-020**: Test coverage: 80% minimum for business logic, 90% for checkout/inventory flows, 85% for admin features
- **SC-021**: API response time: < 200ms for 95th percentile
- **SC-022**: Database queries optimized - no N+1 queries in product listing or admin tables
- **SC-023**: Zero SQL injection vulnerabilities (all queries use parameterized statements)
- **SC-024**: All API endpoints and admin actions have integration tests
- **SC-025**: Admin panel UI is responsive and works on tablet devices (768px+)

## Implementation Notes

### Phase 1: Foundation (Week 1-2)
- Database schema and migrations
- Product and Category models with validations
- Basic API endpoints (GET products, categories)
- Product listing page (customer view)
- Admin model and Devise authentication setup
- Admin base controller with authentication

### Phase 2: Shopping Cart (Week 2-3)
- Cart functionality (add, update, remove)
- Cart persistence (localStorage for guests)
- Cart service objects for business logic
- Cart UI with real-time updates
- Stock validation in cart operations

### Phase 3: Checkout & Orders (Week 3-4)
- Checkout flow and validation
- Order creation with inventory locking
- Simulated payment processing
- Order confirmation page
- Cart clearing after successful order
- Email notifications (optional)
- Order snapshot pattern

### Phase 4: Admin Panel - Core Features (Week 4-5)
- Admin dashboard with statistics
- Admin layout and navigation
- Product management UI (CRUD operations)
- Publish/unpublish functionality
- Image upload with ActiveStorage
- Product search and filtering

### Phase 5: Admin Panel - Advanced Features (Week 5-6)
- Inventory management interface
- Low-stock filtering and alerts
- Bulk inventory updates
- Category management UI
- Category-product reassignment
- Order viewing and status updates
- Audit logging for critical operations

### Phase 6: Testing & Polish (Week 6-7)
- Comprehensive testing (unit, integration, E2E)
- Admin feature testing (request specs, system specs)
- Security audit
- Performance optimization
- Mobile responsiveness
- Accessibility compliance
- Code coverage verification

## Out of Scope (Future Phases)

- Customer user accounts and authentication
- Real payment gateway integration (Stripe, PayPal)
- Product reviews and ratings
- Advanced product search functionality (full-text search, filters)
- Product variants (size, color, etc.)
- Wishlists/favorites
- Order tracking for customers (tracking numbers, shipment status)
- Automated email notifications (order confirmation, shipping updates)
- Promotional discounts and coupon codes
- Advanced inventory features (reorder points, suppliers, purchase orders)
- Analytics and reporting dashboard (sales reports, charts, trends)
- Multi-language support (i18n)
- Multi-currency support
- Customer reviews and ratings
- Admin roles and permissions (multiple admin levels)
- Bulk product import/export (CSV)
- Advanced admin search across all entities
- Admin activity log viewer UI
- Product recommendation engine

## Dependencies

- **Database**: MySQL (as currently implemented)
- **Backend Framework**: Ruby on Rails 7.1+
- **Authentication**: Devise gem for admin authentication
- **Authorization**: Pundit gem for admin authorization
- **Image Storage**: ActiveStorage with local storage (production: consider S3/Cloudinary)
- **Styling**: Tailwind CSS for responsive UI
- **JavaScript**: Stimulus for interactive components
- **Testing**: RSpec, FactoryBot, Capybara for comprehensive testing
- **Pagination**: Pagy gem for efficient pagination
- **Audit Logging**: PaperTrail gem for tracking changes
- **Rate Limiting**: Rack::Attack for security

## Risks & Mitigations

| Risk | Impact | Mitigation |
|------|--------|------------|
| Race condition in inventory | High - overselling | Implement pessimistic locking with database transactions; comprehensive concurrent checkout tests |
| Cart data loss for guests | Medium - poor UX | Implement robust localStorage with error handling; regular sync with server validation |
| Large product images slow page load | Medium - poor UX | Implement image optimization, lazy loading, and ActiveStorage variants (thumbnails) |
| Simulated payment too simplistic | Low - testing limitation | Document payment simulation clearly; design for easy real integration in Phase 2 |
| Admin panel security breach | High - data compromise | Implement strong authentication (Devise), session management, HTTPS, CSRF protection, rate limiting |
| Concurrent admin edits | Medium - data conflicts | Implement optimistic locking or last-write-wins with clear timestamps |
| Admin session timeout during work | Medium - productivity loss | Implement reasonable session timeout (30 min), auto-save drafts, preserve form data |
| Low admin performance with many products | Medium - poor UX | Implement efficient pagination, database indexing, query optimization, caching for dashboard stats |
| Audit log storage growth | Low - database size | Plan for audit log archival strategy; index audit tables properly |

## Compliance with Constitution

This specification adheres to the Mini Store Constitution:

- ✅ **Security-First**: Authentication, input validation, SQL injection prevention, password hashing
- ✅ **Data Integrity**: ACID transactions, pessimistic locking, database constraints, audit logs
- ✅ **Test-First Development**: TDD approach, 80%+ coverage requirement, comprehensive test scenarios
- ✅ **API-First Architecture**: RESTful API design with versioning
- ✅ **User Experience**: Mobile-responsive, < 3s page load, accessibility
- ✅ **Observability**: Structured logging, audit trails, performance monitoring
- ✅ **Modular Code**: Clean separation of concerns, reusable components

---

**Next Steps**:
1. Review and approve this specification
2. Create test scenarios based on acceptance criteria
3. Set up development environment
4. Begin Phase 1 implementation following TDD approach
