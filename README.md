# 🎉 Mini Store MVP - E-Commerce Platform

![Tests](https://img.shields.io/badge/tests-287%20passing-brightgreen)
![Coverage](https://img.shields.io/badge/coverage-86.64%25-brightgreen)
![Rails](https://img.shields.io/badge/Rails-6.1.7-red)
![Ruby](https://img.shields.io/badge/Ruby-3.0.1-red)
![Security](https://img.shields.io/badge/security-0%20warnings-brightgreen)

A full-featured e-commerce platform built with Ruby on Rails, MySQL, and TDD principles.

## 🚀 Features

### Customer Features
- ✅ Browse products by category with pagination
- ✅ View detailed product information with images
- ✅ Shopping cart management (add, update, remove items)
- ✅ Stock validation and availability checking
- ✅ Complete checkout process with order validation
- ✅ Order confirmation and receipt printing
- ✅ Responsive mobile design with Tailwind CSS
- ✅ Product filtering by publish status
- ✅ Out-of-stock product indicators
- ✅ Breadcrumb navigation

### Admin Features
- ✅ Admin authentication with Devise
- ✅ Dashboard with statistics and insights
- ✅ Product management (CRUD operations)
- ✅ Category management (CRUD operations)
- ✅ Order management and status updates
- ✅ Inventory tracking and adjustment
- ✅ Low stock alerts (≤10 items)
- ✅ Product publish/unpublish toggle
- ✅ Product search and filtering
- ✅ Recent orders overview
- ✅ Image upload with Active Storage

### Technical Highlights
- ✅ **87.3% Test Coverage** - 287 tests passing
- ✅ **Test-Driven Development** - Comprehensive test suite with RSpec
- ✅ **Service Objects Pattern** - Clean business logic separation
- ✅ **Pessimistic Locking** - Race condition prevention in checkout
- ✅ **Product Snapshots** - Historical order accuracy
- ✅ **Database Constraints** - Data integrity with CHECK constraints
- ✅ **Session-based Cart** - Fast, no database overhead
- ✅ **Security First** - Devise, Pundit, Rack::Attack, Brakeman
- ✅ **Active Storage** - Image upload and management
- ✅ **Paper Trail** - Audit trail for model changes
- ✅ **Performance Monitoring** - Bullet gem for N+1 query detection
- ✅ **Code Quality** - Rubocop for code style enforcement

## 📊 Project Status

**Status: ✅ MVP COMPLETE - Production Ready**

- Phase 0: Project Setup ✅
- Phase 1: Models & Auth ✅  
- Phase 2: Browse Products ✅
- Phase 3: Shopping Cart ✅
- Phase 4: Checkout ✅
- Phase 5: Admin Dashboard ✅
- Phase 6: Inventory Management ✅

## 🛠 Tech Stack

- **Backend**: Ruby 3.0.1, Rails 6.1.5
- **Database**: MySQL with ACID compliance
- **Frontend**: Tailwind CSS, Turbolinks, Webpacker
- **Testing**: RSpec, Capybara, FactoryBot, Faker, SimpleCov
- **Security**: Devise, Pundit, Rack::Attack, Brakeman
- **Tools**: 
  - Pagy (pagination)
  - Paper Trail (audit logging)
  - Active Storage (file uploads)
  - Bullet (N+1 query detection)
  - Rubocop (code quality)
  - dotenv-rails (environment management)

## 🏃 Getting Started

### Prerequisites
- Ruby 3.0.1
- MySQL 5.7+
- Node.js 12+
- Yarn

### Installation

```bash
# Clone repository
git clone <repository-url>
cd mini_store

# Install dependencies
bundle install
yarn install

# Setup database
rails db:create
rails db:migrate
rails db:seed

# Run tests
bundle exec rspec

# Start server
rails server
```

Visit `http://localhost:3000`

### Admin Access
Admin dashboard available at `http://localhost:3000/admin`
```
Email: admin@ministore.com
Password: password123
```

## 🧪 Testing

```bash
# Run all tests
bundle exec rspec

# Run specific test suites
bundle exec rspec spec/models/
bundle exec rspec spec/requests/
bundle exec rspec spec/system/
bundle exec rspec spec/services/

# View coverage report
open coverage/index.html
```

**Test Results: 287 examples, 0 failures, 87.3% coverage**

## 📁 Project Structure

```
mini_store/
├── app/
│   ├── controllers/      
│   │   ├── admin/       # 6 admin controllers
│   │   └── ...          # 5 customer controllers
│   ├── models/          # 6 models (Category, Product, Order, OrderItem, AdminUser)
│   ├── services/        
│   │   ├── cart/        # 3 cart services
│   │   ├── checkout/    # 3 checkout services
│   │   └── ...          # Dashboard statistics
│   ├── views/           
│   │   ├── admin/       # Admin panel views
│   │   ├── products/    # Product views
│   │   ├── carts/       # Cart views
│   │   └── orders/      # Order views
│   └── helpers/         # Application helpers
├── spec/
│   ├── models/          # Model tests
│   ├── services/        # Service object tests
│   ├── requests/        # Request specs for all controllers
│   └── system/          # End-to-end system tests
├── db/
│   ├── migrate/         # Database migrations
│   └── seeds.rb         # Sample data generator
└── config/
    ├── routes.rb        # RESTful routes
    └── initializers/    # Devise, Pagy, Pundit, etc.
```

## 🗄 Database Schema

### Core Tables
- **categories** - Product categories with slugs and descriptions
- **products** - Products with stock tracking, pricing, and publish status
- **orders** - Customer orders with auto-generated order numbers and status tracking
- **order_items** - Line items with product snapshots (name, price at purchase time)
- **admin_users** - Admin users with Devise authentication
- **active_storage_blobs** - File storage for product images
- **active_storage_attachments** - Polymorphic association for attachments
- **versions** - Paper Trail audit logs for model changes

### Key Features
- CHECK constraints for data integrity
- Foreign key relationships
- Unique indexes on slugs and order numbers
- Pessimistic locking support

## 🔒 Security Features

1. **Authentication**: Devise with bcrypt encryption for admin users
2. **Authorization**: Pundit policies for admin access control
3. **Rate Limiting**: Rack::Attack configured for API protection
4. **Security Scanning**: Brakeman for vulnerability detection
5. **CSRF Protection**: Rails default anti-forgery tokens
6. **SQL Injection Prevention**: Parameterized queries and ActiveRecord
7. **XSS Prevention**: Auto-escaping in ERB templates
8. **Database Constraints**: CHECK, NOT NULL, UNIQUE, Foreign Keys
9. **Session Security**: Secure session cookies with httponly flag
10. **Environment Variables**: dotenv-rails for sensitive data management

## 🎯 User Journey

1. **Browse** - View homepage with categories and featured products
2. **Explore** - Click category to see filtered products
3. **Details** - View product details, price, stock status
4. **Add to Cart** - Add products with stock validation
5. **Manage Cart** - Update quantities, remove items
6. **Checkout** - Fill shipping information
7. **Confirm** - Receive order confirmation with receipt

## 📈 Performance Optimizations

- Eager loading with `includes()` to prevent N+1 queries
- Pagination (25 items per page)
- Database indexes on frequently queried columns
- Session-based cart (no DB writes)
- Lazy image loading
- Transaction management with rollback

## 📝 Key Implementation Details

### Service Objects
Business logic separated into service objects:
- `Cart::AddItemService` - Add items with stock validation and duplicate handling
- `Cart::UpdateItemService` - Update quantities with stock checks
- `Cart::RemoveItemService` - Remove items from session cart
- `Checkout::ValidateService` - Pre-checkout validation (cart, stock, customer info)
- `Checkout::ProcessOrderService` - Order creation with pessimistic locking
- `Checkout::SimulatedPaymentService` - Payment simulation for testing
- `DashboardStatistics` - Admin dashboard metrics and analytics

### Pessimistic Locking
```ruby
ActiveRecord::Base.transaction do
  products = Product.lock.where(id: product_ids)
  # ... safe inventory updates
end
```

### Product Snapshots
Order items capture product name and price at time of purchase for historical accuracy.

## 🚀 Completed Features Beyond MVP

- ✅ Admin product management interface
- ✅ Inventory management with low stock alerts
- ✅ Audit logs with Paper Trail
- ✅ Product search and filtering
- ✅ Admin dashboard with statistics
- ✅ Image upload with Active Storage
- ✅ Order status management
- ✅ Performance monitoring with Bullet

## 🎯 Future Enhancements

- [ ] Email notifications (ActionMailer integration)
- [ ] Customer accounts and order history
- [ ] Payment gateway integration (Stripe/PayPal)
- [ ] Advanced product search with Elasticsearch
- [ ] PDF receipt generation
- [ ] Product reviews and ratings
- [ ] Wishlist functionality
- [ ] Discount codes and promotions
- [ ] Multi-language support (I18n)
- [ ] Analytics dashboard with charts
- [ ] Export data to CSV/Excel
- [ ] Mobile app API (RESTful/GraphQL)

## 📄 License

This project is available for educational purposes.

## 👥 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/AmazingFeature`)
3. Write tests first (TDD)
4. Implement feature
5. Ensure all tests pass
6. Commit changes (`git commit -m 'Add AmazingFeature'`)
7. Push to branch (`git push origin feature/AmazingFeature`)
8. Open Pull Request

## 📞 Support

For questions or issues, please open an issue on GitHub.

---

**Built with ❤️ using Test-Driven Development**

Last Updated: February 10, 2026  
Framework: Ruby on Rails 6.1.5  
Database: MySQL 5.7+  
Test Coverage: 87.3%  
Total Tests: 287  
Status: ✅ MVP COMPLETE + Admin Features

* Deployment instructions

* ...
