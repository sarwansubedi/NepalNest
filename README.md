# 🇳🇵 NepalNest

**NepalNest** is a Flutter-based e-commerce mobile application designed to connect customers with authentic products from Nepali artisans and sellers. The platform provides a convenient way to discover, browse, purchase, and review products through a modern mobile shopping experience.

## ✨ Features

* 🛍️ Browse and search products
* 📂 Product categories with images
* 🔥 Trending and featured products
* ❤️ Wishlist functionality
* ⭐ Product ratings and reviews
* 🛒 Shopping cart management
* 💳 Secure online checkout and payment
* 🎁 Gift cards
* 🏷️ Discount and promotional codes
* 📍 Saved delivery addresses
* 📦 Order management and order history
* 🔄 Refund request and tracking
* 🔐 User registration, login, email verification, and password reset
* 🤖 NepalNest-focused AI customer support
* 🖼️ Cloud-based product and category images

## 🛠️ Technology Stack

### Mobile Application

* **Flutter**
* **Dart**

### Backend

* **Django**
* **Django REST Framework**
* **PostgreSQL**

### Services & Integrations

* **Stripe** – Online payments
* **Cloudinary** – Image storage and management
* **Render** – Backend and database hosting
* **Postman** – API testing

## 🏗️ System Architecture

NepalNest follows a client-server architecture:

```text
┌─────────────────────────┐
│     Flutter Mobile App  │
│        (Customer)       │
└────────────┬────────────┘
             │
             │ REST API
             ▼
┌─────────────────────────┐
│    Django REST API      │
│        Backend          │
└────────────┬────────────┘
             │
       ┌─────┴─────┐
       ▼           ▼
┌────────────┐ ┌────────────┐
│ PostgreSQL │ │ Cloudinary │
│  Database  │ │   Images   │
└────────────┘ └────────────┘
             │
             ▼
       ┌────────────┐
       │   Stripe   │
       │  Payments  │
       └────────────┘
```

## 📱 Main Modules

### Customer Application

The Flutter mobile application allows customers to:

* Create and manage their accounts
* Explore products and categories
* Search for products
* View detailed product information
* Add products to their wishlist
* Add products to their shopping cart
* Apply discount codes and gift cards
* Save delivery addresses
* Complete online payments
* Track orders
* Submit reviews and ratings
* Request refunds
* Get assistance through NepalNest AI support

### Admin Panel

NepalNest also includes a **centralized Flutter Web Admin Panel** for managing the platform.

The admin panel provides:

* 📊 Dashboard and sales analytics
* 📦 Product management
* 📂 Category management
* 🛒 Order management
* 👥 Customer-related management
* 🎁 Gift card management
* 🏷️ Discount code management
* 🔄 Refund request management
* 📈 Sales and revenue statistics

## 🔑 Authentication

NepalNest supports secure user authentication features including:

* User registration
* Login
* Email verification
* OTP verification
* Password reset
* Admin authentication

## 💳 Payment

NepalNest uses **Stripe** for online payment processing.

The checkout process includes:

```text
Cart
  ↓
Checkout
  ↓
Address & Order Details
  ↓
Discount / Gift Card
  ↓
Stripe Payment
  ↓
Payment Verification
  ↓
Order Confirmation
```

## 📂 Project Structure

A simplified Flutter project structure:

```text
lib/
├── models/
├── pages/
├── services/
├── widgets/
├── theme/
└── main.dart
```

The project separates models, UI pages, reusable widgets, API services, and application styling to keep the codebase organized and maintainable.

## 🚀 Getting Started

### Prerequisites

Make sure you have installed:

* Flutter SDK
* Dart SDK
* Android Studio or VS Code
* Git

### Clone the Repository

```bash
git clone https://github.com/sarwansubedi/NepalNest.git
cd NepalNest
```

### Install Dependencies

```bash
flutter pub get
```

### Run the Application

For a connected device or emulator:

```bash
flutter run
```

For Chrome:

```bash
flutter run -d chrome
```

## 🔗 Backend

The Flutter application communicates with the NepalNest Django REST API through HTTP requests.

The backend provides APIs for:

* Authentication
* Categories
* Products
* Cart
* Checkout
* Payments
* Orders
* Reviews
* Gift cards
* Discount codes
* Refunds

## 🎨 Design

NepalNest uses a consistent visual identity inspired by Nepalese culture and modern e-commerce design.

### Primary Colors

| Color        | Hex       |
| ------------ | --------- |
| Primary Red  | `#8B0000` |
| Background   | `#F8F8F0` |
| White        | `#FFFFFF` |
| Dark Text    | `#4A4A4A` |
| Gray Text    | `#9E9E9E` |
| Accent Green | `#6BAF45` |

## 🧪 Testing

The application and backend APIs can be tested using:

* Flutter testing tools
* Postman
* Android/iOS emulators
* Physical mobile devices
* Web browsers

Testing covers areas such as:

* Authentication
* Products and categories
* Cart
* Checkout
* Payments
* Orders
* Reviews
* Admin functionality
* Refunds

## 📌 Project Purpose

NepalNest aims to provide a centralized digital marketplace where customers can discover and purchase products from Nepali artisans and sellers while providing administrators with the tools required to manage products, orders, customers, payments, and other e-commerce operations.

## 📄 License

This project is developed as an academic/software development project. All rights reserved unless otherwise specified.

---

### 🇳🇵 NepalNest

**Discover Nepal. Support Local. Shop with NepalNest.**
