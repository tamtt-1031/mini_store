# Implementation Plan: Mini Store MVP - E-Commerce Platform

**Branch**: `001-mini-store-mvp` | **Date**: 2026-02-10 | **Spec**: [001-mini-store-mvp.md](../001-mini-store-mvp.md)  
**Input**: Feature specification from `/specs/001-mini-store-mvp.md`

## Summary

Build a complete e-commerce web application with customer-facing product browsing, shopping cart, checkout (simulated payment), and admin panel for product/inventory management. The application follows a traditional server-side rendering architecture using Ruby on Rails with MySQL database, prioritizing security, data integrity, and maintainable code structure.

**Technical Approach**: Monolithic Rails application with Turbo/Stimulus for interactive components, session-based authentication for admin, localStorage for guest cart persistence, and pessimistic locking for inventory management.

## Technical Context

**Language/Version**: Ruby 3.2+ with Rails 7.1+  
**Primary Dependencies**: 
- Rails 7.1+ (framework)
- MySQL2 (database adapter)
- Turbo Rails (SPA-like interactions without full page reloads)
- Stimulus (JavaScript framework for progressive enhancement)
- Devise (authentication for admin)
- Pundit (authorization)
- Pagy (pagination)
- Image Processing + ActiveStorage (image uploads)
- RSpec + FactoryBot + Capybara (testing)

**Storage**: 
- Database: MySQL 8.0+
- File Storage: ActiveStorage with local disk (development) / S3-compatible (production)
- Session Storage: Rails session cookies (encrypted) for admin auth
- Cache: Rails cache with memory store (development) / Redis (production recommended)

**Testing**: 
- RSpec for unit and integration tests
- Capybara with Selenium for system/E2E tests
- FactoryBot for test data fixtures
- SimpleCov for coverage reporting (80% minimum, 90% for critical flows)

**Target Platform**: Web browsers (Chrome, Firefox, Safari, Edge - last 2 versions), mobile responsive  
**Project Type**: Monolithic web application with server-side rendering  

**Performance Goals**: 
- Page load: < 3 seconds on standard connection
- API-like endpoints: < 200ms p95 response time
- Support 50+ concurrent users without degradation
- Database query optimization (no N+1 queries)

**Constraints**: 
- Security-first: HTTPS only in production, CSRF protection, SQL injection prevention
- Mobile-responsive design (mobile-first approach)
- WCAG 2.1 AA accessibility compliance
- Test coverage: 80% overall, 90% for checkout/inventory flows
- Pessimistic locking for inventory to prevent race conditions

**Scale/Scope**: 
- MVP: 100-1000 products
- Expected: 50-500 concurrent users
- 8 user stories across 3 priority levels (P1: 3, P2: 3, P3: 2)
- 78 functional requirements (16 customer-facing, 49 admin, 5 data integrity, 8 security)
- 5 core database models (Product, Category, Order, OrderItem, Admin)
- Full admin panel with dashboard, product/inventory/category/order management

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

✅ **Security-First**
- Admin authentication via Devise with bcrypt password hashing
- Strong parameters for mass-assignment protection
- CSRF tokens on all forms
- SQL injection prevention via ActiveRecord parameterized queries
- XSS prevention via Rails HTML escaping by default
- Rate limiting via Rack::Attack gem

✅ **Data Integrity & Validation**
- Database transactions for all critical operations (orders, inventory)
- Pessimistic locking (`lock!`) for inventory updates
- Model validations + database constraints (foreign keys, NOT NULL, CHECK)
- Audit logging via PaperTrail gem for orders, inventory, price changes

✅ **Test-First Development**
- RSpec test suite with 80%+ coverage requirement
- System tests for critical user journeys using Capybara
- Request specs for all controller actions
- Model specs with edge case coverage
- CI/CD integration for automated testing

✅ **API-First Architecture** (Adapted for Rails)
- RESTful routing conventions
- JSON responses for AJAX endpoints (cart updates, stock checks)
- API versioning not required for MVP (single version)
- Turbo Streams for real-time updates without full page reloads

✅ **User Experience & Performance**
- Turbo Drive for SPA-like navigation speed
- Stimulus controllers for interactive components
- Image optimization via ImageMagick/Vips
- Lazy loading for product images
- Mobile-responsive with Tailwind CSS or Bootstrap
- Progressive enhancement (JavaScript optional for core functionality)

✅ **Observability & Monitoring**
- Rails logger with structured logging (Lograge)
- Request ID correlation for tracing
- Performance monitoring via Rack Mini Profiler (development)
- Error tracking via Sentry or similar (production)
- Database query monitoring via Bullet gem

✅ **Modular & Maintainable Code**
- Service objects for complex business logic
- Concerns for shared model/controller behavior
- Presenters/Decorators for view logic (Draper gem)
- Clear separation: Models (data), Controllers (requests), Views (presentation), Services (business logic)

## Project Structure

### Documentation (this feature)

```text
.specify/specs/001-mini-store-mvp/
├── plan.md              # This file
├── research.md          # Rails conventions, gems evaluation, security patterns
├── data-model.md        # Database schema, ER diagram, migrations
├── quickstart.md        # Setup instructions, seed data, local development
├── contracts/           # API contracts for AJAX endpoints
│   ├── cart-api.md
│   ├── admin-api.md
│   └── checkout-api.md
└── tasks.md             # Phase 2 output (created later)
```

### Source Code (Rails Application)

```text
mini_store/
├── app/
│   ├── controllers/
│   │   ├── application_controller.rb
│   │   ├── products_controller.rb
│   │   ├── categories_controller.rb
│   │   ├── carts_controller.rb
│   │   ├── orders_controller.rb
│   │   └── admin/
│   │       ├── base_controller.rb
│   │       ├── dashboard_controller.rb
│   │       ├── products_controller.rb
│   │       ├── categories_controller.rb
│   │       ├── inventory_controller.rb
│   │       └── orders_controller.rb
│   │
│   ├── models/
│   │   ├── product.rb
│   │   ├── category.rb
│   │   ├── cart.rb
│   │   ├── cart_item.rb
│   │   ├── order.rb
│   │   ├── order_item.rb
│   │   ├── admin.rb
│   │   └── concerns/
│   │       ├── publishable.rb
│   │       └── auditable.rb
│   │
│   ├── services/
│   │   ├── cart/
│   │   │   ├── add_item_service.rb
│   │   │   ├── update_item_service.rb
│   │   │   └── remove_item_service.rb
│   │   ├── checkout/
│   │   │   ├── validate_service.rb
│   │   │   ├── process_order_service.rb
│   │   │   └── simulated_payment_service.rb
│   │   └── inventory/
│   │       ├── update_stock_service.rb
│   │       └── check_availability_service.rb
│   │
│   ├── views/
│   │   ├── layouts/
│   │   │   ├── application.html.erb
│   │   │   └── admin.html.erb
│   │   ├── products/
│   │   │   ├── index.html.erb
│   │   │   └── show.html.erb
│   │   ├── categories/
│   │   │   └── show.html.erb
│   │   ├── carts/
│   │   │   └── show.html.erb
│   │   ├── orders/
│   │   │   ├── new.html.erb
│   │   │   └── confirmation.html.erb
│   │   └── admin/
│   │       ├── dashboard/
│   │       │   └── index.html.erb
│   │       ├── products/
│   │       │   ├── index.html.erb
│   │       │   ├── new.html.erb
│   │       │   ├── edit.html.erb
│   │       │   └── _form.html.erb
│   │       ├── categories/
│   │       │   ├── index.html.erb
│   │       │   ├── new.html.erb
│   │       │   ├── edit.html.erb
│   │       │   └── _form.html.erb
│   │       ├── inventory/
│   │       │   ├── index.html.erb
│   │       │   └── _audit_log.html.erb
│   │       └── orders/
│   │           ├── index.html.erb
│   │           └── show.html.erb
│   │
│   ├── javascript/
│   │   ├── controllers/
│   │   │   ├── cart_controller.js
│   │   │   ├── quantity_controller.js
│   │   │   └── image_upload_controller.js
│   │   └── application.js
│   │
│   ├── assets/
│   │   ├── stylesheets/
│   │   │   ├── application.css
│   │   │   ├── admin.css
│   │   │   └── components/
│   │   └── images/
│   │
│   └── helpers/
│       ├── application_helper.rb
│       ├── products_helper.rb
│       ├── cart_helper.rb
│       └── admin/
│           ├── dashboard_helper.rb
│           └── products_helper.rb
│
├── config/
│   ├── routes.rb
│   ├── database.yml
│   ├── environments/
│   ├── initializers/
│   │   ├── devise.rb
│   │   ├── rack_attack.rb
│   │   └── paper_trail.rb
│   └── locales/
│
├── db/
│   ├── migrate/
│   │   ├── 001_create_categories.rb
│   │   ├── 002_create_products.rb
│   │   ├── 003_create_orders.rb
│   │   ├── 004_create_order_items.rb
│   │   ├── 005_devise_create_admins.rb
│   │   └── 006_add_published_to_products.rb
│   ├── seeds.rb
│   └── schema.rb
│
├── spec/
│   ├── models/
│   │   ├── product_spec.rb
│   │   ├── category_spec.rb
│   │   ├── order_spec.rb
│   │   ├── order_item_spec.rb
│   │   └── admin_spec.rb
│   ├── requests/
│   │   ├── products_spec.rb
│   │   ├── categories_spec.rb
│   │   ├── carts_spec.rb
│   │   ├── orders_spec.rb
│   │   └── admin/
│   │       ├── dashboard_spec.rb
│   │       ├── products_spec.rb
│   │       ├── categories_spec.rb
│   │       ├── inventory_spec.rb
│   │       └── orders_spec.rb
│   ├── services/
│   │   ├── cart/
│   │   ├── checkout/
│   │   └── inventory/
│   ├── system/
│   │   ├── customer_shopping_spec.rb
│   │   ├── checkout_flow_spec.rb
│   │   └── admin/
│   │       ├── authentication_spec.rb
│   │       ├── dashboard_spec.rb
│   │       ├── product_management_spec.rb
│   │       ├── inventory_management_spec.rb
│   │       ├── category_management_spec.rb
│   │       └── order_management_spec.rb
│   ├── factories/
│   │   ├── products.rb
│   │   ├── categories.rb
│   │   ├── orders.rb
│   │   └── admins.rb
│   └── support/
│       ├── factory_bot.rb
│       ├── database_cleaner.rb
│       └── capybara.rb
│
├── lib/
│   └── tasks/
│       └── sample_data.rake
│
├── public/
│   └── uploads/ (for development file storage)
│
├── Gemfile
├── Gemfile.lock
├── Rakefile
├── config.ru
├── .rspec
├── .rubocop.yml
└── README.md
```

**Structure Decision**: Monolithic Rails application following convention-over-configuration. Admin functionality is namespaced under `Admin::` to separate concerns. Service objects handle complex business logic (cart operations, checkout, inventory) to keep controllers thin. Guest cart uses localStorage (managed via Stimulus JS) rather than database records to avoid session bloat.

## Complexity Tracking

> No constitutional violations - all complexity is justified by Rails conventions and requirements.

N/A - This implementation follows Rails best practices and constitution guidelines without requiring special justifications.

## Phase Breakdown

### Phase 0: Research & Setup (Days 1-2)

**Objective**: Set up development environment, evaluate gems, establish patterns.

**Research Areas**:
1. **Rails 7.1+ Features**:
   - Turbo (Hotwire) for SPA-like interactions
   - Stimulus for JavaScript controllers
   - Import maps vs. esbuild/webpack decision
   - ActiveStorage configuration for images

2. **Security Gems**:
   - Devise setup and customization
   - Pundit vs. CanCanCan for authorization
   - Rack::Attack configuration for rate limiting
   - brakeman for security scanning

3. **Testing Stack**:
   - RSpec configuration
   - FactoryBot patterns
   - Capybara with Selenium/headless Chrome
   - SimpleCov setup for coverage

4. **Inventory Locking Strategy**:
   - Pessimistic locking patterns in Rails
   - Transaction isolation levels
   - Deadlock prevention strategies

**Deliverables**:
- `research.md` documenting decisions
- Development environment setup script
- Gem selections with justifications

### Phase 1: Data Model & Contracts (Days 3-5)

**Objective**: Design database schema, define API contracts, create quickstart guide.

**Activities**:

1. **Database Schema Design** (`data-model.md`):
   ```ruby
   # Example migration structure
   class CreateProducts < ActiveRecord::Migration[7.1]
     def change
       create_table :products do |t|
         t.string :name, null: false
         t.text :description
         t.decimal :price, precision: 10, scale: 2, null: false
         t.integer :stock_quantity, null: false, default: 0
         t.references :category, null: false, foreign_key: true
         t.string :image_url
         t.boolean :published, default: false, null: false
         t.timestamps
         
         t.check_constraint 'price >= 0', name: 'price_positive'
         t.check_constraint 'stock_quantity >= 0', name: 'stock_non_negative'
       end
       
       add_index :products, :published
       add_index :products, [:category_id, :published]
     end
   end
   ```

2. **Model Relationships & Validations**:
   - Category has_many :products
   - Product belongs_to :category
   - Order has_many :order_items
   - OrderItem belongs_to :product (with snapshot data)
   - Validations for all required fields
   - Custom validators for business rules

3. **API Contracts** (`contracts/`):
   - Cart operations (JSON responses for AJAX)
   - Stock availability checks
   - Admin product management endpoints
   - Error response formats

4. **Quickstart Guide** (`quickstart.md`):
   - Local development setup
   - Database creation and seeding
   - Running test suite
   - Starting development server
   - Sample admin credentials

**Deliverables**:
- Complete database schema with migrations
- Model files with validations and relationships
- API contract documentation
- Quickstart guide for developers

### Phase 2: Task Breakdown (Day 6)

**Objective**: Break down implementation into discrete, testable tasks following TDD.

**Task Categories**:

1. **Foundation Tasks** (Week 1):
   - T001: Set up Rails application with required gems
   - T002: Configure database (MySQL)
   - T003: Create Category model with tests
   - T004: Create Product model with tests
   - T005: Set up ActiveStorage for images
   - T006: Create database seeds with sample data
   - T007: Set up Devise for admin authentication
   - T008: Configure Pundit for authorization

2. **Customer Features - Product Browsing** (Week 2):
   - T009: Products index page (all published products)
   - T010: Category show page (filtered products)
   - T011: Product show page (detailed view)
   - T012: Product image display with lazy loading
   - T013: Out-of-stock indicator
   - T014: Mobile-responsive product grid
   - T015: System tests for browsing flow

3. **Shopping Cart** (Week 2-3):
   - T016: Cart model and schema
   - T017: CartItem model with validations
   - T018: Add to cart functionality (controller + service)
   - T019: Cart show page with line items
   - T020: Update quantity with validation
   - T021: Remove item from cart
   - T022: Cart total calculation
   - T023: Stimulus controller for cart interactions
   - T024: LocalStorage persistence for guest carts
   - T025: Stock validation on cart update
   - T026: System tests for cart management

4. **Checkout & Orders** (Week 3-4):
   - T027: Order model with validations
   - T028: OrderItem model with snapshot pattern
   - T029: Checkout form with shipping details
   - T030: Form validation (client & server)
   - T031: Order processing service with transaction
   - T032: Pessimistic locking for inventory
   - T033: Simulated payment service
   - T034: Order confirmation page
   - T035: Cart clearing after successful order
   - T036: Stock validation during checkout
   - T037: Order number generation
   - T038: System tests for complete checkout flow

5. **Admin Panel - Dashboard & Navigation** (Week 4):
   - T039: Admin model with Devise
   - T040: Admin authentication flow (login/logout)
   - T041: Admin base controller with authentication
   - T042: Admin layout with navigation sidebar
   - T043: Authorization policies with Pundit
   - T044: Admin dashboard landing page
   - T045: Dashboard statistics (products, orders, revenue)
   - T046: Recent orders widget
   - T047: Low stock alerts widget
   - T048: Quick action links
   - T049: Admin session management and timeout
   - T050: Request and system tests for admin auth

6. **Admin Panel - Product Management** (Week 4-5):
   - T051: Admin products index with pagination
   - T052: Product create form with validation
   - T053: Product edit form
   - T054: Product form partial (DRY)
   - T055: Publish/unpublish toggle action
   - T056: Image upload with preview (Stimulus)
   - T057: Product deletion with order protection
   - T058: Product search functionality
   - T059: Product filtering (by category, status)
   - T060: Flash messages and notifications
   - T061: Request tests for all CRUD actions
   - T062: Policy specs for authorization
   - T063: System tests for product management flow

7. **Admin Panel - Inventory Management** (Week 5):
   - T064: Inventory index page
   - T065: Stock level display with highlighting
   - T066: Low-stock filter
   - T067: Category filter for inventory
   - T068: Inline stock editing (Stimulus)
   - T069: Inline price editing (Stimulus)
   - T070: Bulk update functionality
   - T071: Inventory update service
   - T072: Audit logging with PaperTrail
   - T073: Audit log display/viewer
   - T074: Last updated timestamp display
   - T075: Request tests for inventory operations
   - T076: System tests for inventory management

8. **Admin Panel - Category Management** (Week 5):
   - T077: Categories index page
   - T078: Category create form
   - T079: Category edit form
   - T080: Slug auto-generation
   - T081: Product count display per category
   - T082: Category deletion logic
   - T083: Product reassignment UI for deletion
   - T084: Category validation and error handling
   - T085: Request tests for category CRUD
   - T086: System tests for category management

9. **Admin Panel - Order Management** (Week 5-6):
   - T087: Orders index page with pagination
   - T088: Order status filter
   - T089: Date range filter
   - T090: Order search (by number, customer)
   - T091: Order show page with full details
   - T092: Order items display with snapshots
   - T093: Order status update action
   - T094: Status change audit logging
   - T095: Printable order view
   - T096: Order statistics for dashboard
   - T097: Request tests for order operations
   - T098: System tests for order management

10. **Testing & Quality Assurance** (Week 6-7):
    - T099: Review and achieve 80%+ overall test coverage
    - T100: Review and achieve 90%+ critical path coverage
    - T101: Security audit with Brakeman
    - T102: Performance optimization with Bullet (N+1 queries)
    - T103: Database indexing review and optimization
    - T104: Accessibility audit (WCAG 2.1 AA)
    - T105: Mobile responsiveness testing (all viewports)
    - T106: Cross-browser testing
    - T107: E2E testing for all 8 user stories
    - T108: Load testing (50+ concurrent users)
    - T109: Stress testing checkout flow
    - T110: Code review and refactoring
    - T111: Documentation updates (README, setup guide)
    - T112: API documentation
    - T113: Admin user guide
    - T114: Deployment preparation and checklist

**Deliverables**:
- Complete task list in `tasks.md` with ~114 tasks
- All 8 user stories covered with tasks
- Task sequencing and dependencies documented
- Time estimates per task and phase
- Testing requirements specified per task
- Integration points identified

## Technology Decisions

### Why Ruby on Rails?
- **Convention over Configuration**: Reduces boilerplate, faster development
- **Mature Ecosystem**: Rich gem ecosystem for all requirements
- **Security by Default**: CSRF protection, SQL injection prevention, XSS protection
- **ActiveRecord**: ORM with excellent transaction and locking support
- **Turbo/Stimulus**: Modern interactivity without complex JavaScript framework
- **Testing Culture**: Strong testing conventions and tools

### Why MySQL?
- **ACID Compliance**: Critical for e-commerce transactions
- **Pessimistic Locking**: Excellent support for inventory management
- **Reliability**: Battle-tested for e-commerce workloads
- **Performance**: Good performance for read-heavy product catalogs
- **Constraints**: Full support for CHECK constraints, foreign keys

### Key Architectural Decisions

1. **Server-Side Rendering**: 
   - Simpler deployment and caching
   - Better SEO for product pages
   - Progressive enhancement with Turbo/Stimulus
   - No complex state management needed

2. **Guest Cart in LocalStorage**:
   - Reduces database load
   - Faster cart operations
   - No session bloat
   - Seamless guest experience
   - Synced to database on checkout

3. **Service Objects for Business Logic**:
   - Keep controllers thin
   - Testable in isolation
   - Reusable across contexts
   - Clear separation of concerns

4. **Pessimistic Locking for Inventory**:
   - Prevents race conditions
   - Guarantees data consistency
   - Better than optimistic for high-contention scenarios
   - Trade-off: Slight performance impact for correctness

5. **Audit Logging with PaperTrail**:
   - Automatic versioning
   - Tracks all changes to critical models
   - Supports compliance requirements
   - Minimal code changes

## Risk Mitigation

| Risk | Probability | Impact | Mitigation Strategy |
|------|------------|--------|---------------------|
| Race conditions in inventory | High | Critical | Pessimistic locking + integration tests simulating concurrent purchases; proper transaction isolation |
| LocalStorage cart data loss | Medium | Medium | Graceful degradation, error handling, user notifications, periodic sync validation |
| Image upload performance | Medium | Medium | ActiveStorage with variants (thumbnails), CDN in production, lazy loading, image optimization |
| Admin security breach | Low | Critical | Devise authentication, strong password requirements, session timeout, rate limiting, 2FA in future |
| Database deadlocks | Medium | High | Proper transaction ordering, timeout configuration, retry logic, monitoring |
| Test suite performance | Medium | Low | Parallel test execution, database cleaner optimization, selective system tests, CI caching |
| Admin session timeout during work | Medium | Medium | Reasonable timeout (30min), auto-save drafts, preserve form data, session extension on activity |
| Concurrent admin edits | Medium | Medium | Optimistic locking or last-write-wins with timestamps, conflict detection UI in future |
| Admin dashboard performance with many products | Medium | Medium | Efficient pagination, database indexing, query optimization, caching for stats, background job for heavy calculations |
| Audit log storage growth | Low | Low | Plan for audit log archival strategy, proper indexing, retention policies |

## Success Metrics

### Development Velocity
- Phase 0-1 complete: Day 5
- Phase 2 tasks defined: Day 6
- User Story 1 (Browse Products) complete: Week 2
- User Story 2 (Cart) complete: Week 3
- User Story 3 (Checkout) complete: Week 4
- User Story 4 (Admin Dashboard) complete: Week 4
- User Story 5 (Product Management) complete: Week 5
- User Story 6 (Inventory) complete: Week 5
- User Story 7 (Categories) complete: Week 5
- User Story 8 (Orders) complete: Week 6
- MVP feature complete: Week 6
- Testing & polish complete: Week 7

### Quality Metrics
- Test coverage: 80%+ overall, 85%+ admin features, 90%+ critical paths (checkout, inventory)
- Security scan: 0 high/critical vulnerabilities (Brakeman)
- Page load: < 3s (95th percentile) for customer pages
- Admin page load: < 2s (95th percentile) for dashboard
- API response: < 200ms (95th percentile)
- Accessibility: WCAG 2.1 AA compliant
- Mobile responsive: All viewports 320px+
- Browser support: Chrome, Firefox, Safari, Edge (last 2 versions)

### Functional Metrics
- All 8 user stories implemented and tested
- All 78 functional requirements met (16 customer + 49 admin + 5 data integrity + 8 security)
- All edge cases handled and tested
- Mobile responsive across devices
- 50+ concurrent users supported without degradation
- Zero data loss in checkout/inventory operations
- Complete audit trail for critical operations

### Admin Feature Metrics
- Admin can login and access dashboard < 5 seconds
- Dashboard statistics load < 2 seconds
- Product CRUD operations < 30 seconds each
- Inventory updates reflected immediately
- Order search/filter < 1 second response time
- Low stock alerts visible and accurate
- Audit logs complete and queryable

## Next Steps

1. ✅ Specification approved (spec.md with 8 user stories complete)
2. ✅ Implementation plan created (plan.md updated)
3. → **Begin Phase 0**: Research & setup (Days 1-2)
   - Set up Rails 7.1+ application with required gems
   - Configure MySQL database
   - Install and configure: Devise, Pundit, Pagy, ActiveStorage, PaperTrail, Rack::Attack
   - Set up RSpec, FactoryBot, Capybara testing framework
   - Configure Tailwind CSS or Bootstrap for styling
   - Document research findings and gem selections
4. → **Phase 1**: Data model & contracts (Days 3-5)
   - Design complete database schema (5 core models + audit tables)
   - Create migrations with constraints and indexes
   - Define models with validations and relationships
   - Write API contracts for AJAX endpoints
   - Create quickstart guide for development setup
   - Set up database seeds with sample data
5. → **Phase 2**: Task breakdown (Day 6)
   - Create detailed task list (114 tasks across 10 categories)
   - Estimate and sequence all tasks
   - Identify dependencies and blocking tasks
   - Map tasks to user stories
   - Define testing requirements per task
6. → **Implementation**: Execute tasks following TDD (Weeks 2-7)
   - Week 2: User Stories 1-2 (Browse Products, Cart)
   - Week 3: User Story 3 (Checkout)
   - Week 4: User Story 4 (Admin Dashboard)
   - Week 5: User Stories 5-7 (Product/Inventory/Category Management)
   - Week 6: User Story 8 (Order Management)
   - Week 7: Testing, polish, deployment prep

---

**Document Version**: 2.0  
**Last Updated**: 2026-02-10  
**Status**: ✅ Updated with complete admin feature specification  
**Changes**: Added 4 new user stories (US4-8), expanded from 40 to 78 functional requirements, increased task count from ~70 to 114 tasks
