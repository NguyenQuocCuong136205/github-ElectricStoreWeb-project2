# Project Introduction: ElectricStore E-Commerce Platform

## 1. Project Overview
**ElectricStore** is a modern, enterprise-grade e-commerce web application specialized in retail consumer electronics, including smartphones, laptops, smart TVs, refrigerators, washing machines, and electronic accessories. The platform is designed to provide an end-to-end shopping experience for customers while equipping store administrators with robust tools for catalog administration, supply chain tracking, order processing, and real-time inventory management.

---

## 2. Technical Architecture & Tech Stack
The project is built on modern, secure, and high-performance technologies, adhering to clean architecture principles:

*   **Framework**: **ASP.NET Core MVC** (.NET 9) – Utilizing the Model-View-Controller design pattern to cleanly decouple application logic, user interface, and data models.
*   **Database**: **Microsoft SQL Server (MS SQL)** – A relational database management system securing transaction data, product info, and inventory state.
*   **Object-Relational Mapper (ORM)**: **Entity Framework Core (EF Core)** – Used for database communication, model mapping, and data seeding using a code/schema-first approach.
*   **Architecture Design Pattern**: **3-Tier / Clean Architecture Style** using:
    *   **Repository Pattern**: Standardizes database query actions and separates the data access layer from business logic.
    *   **Service Pattern**: Houses business logic, validators, and coordinates data transfer between controllers and repositories.
    *   **Dependency Injection (DI)**: Extensively used to register services and repositories, improving testability, scalability, and code maintainability.
*   **Security & Authentication**: **Cookie-based Authentication** – Implemented natively via ASP.NET Core Identity/Cookie middle-ware, securing access controls across user roles.
*   **Modular Routing**: Implemented using **ASP.NET Core Areas** to strictly partition public-facing e-commerce operations from administrative back-office management.

---

## 3. Database Design & Entity Relationships
The relational database schema is structured hierarchically in five dependency levels to ensure strong referential integrity:

*   **Level 0 (Independent Tables)**: Includes lookup tables such as `Country` (origin tracking), `Brand`, `Category`, `Role` (access permissions), `Supplier`, `Payment`, and `Order_Status`.
*   **Level 1 (Direct Dependencies)**: 
    *   `User` (linked to `Role`).
    *   `Specification_Attribute` (linked to `Category` to store dynamic, product-specific criteria).
    *   `Product` (linked to `Brand`, `Category`, `Country`, and `Supplier`).
*   **Level 2 (Product & User Intermediaries)**:
    *   `Product_Specification_Mapping` (associates products with their technical specifications).
    *   `Product_Image` (manages multi-image galleries per product).
    *   `Comment` (implements ratings and product reviews).
    *   `Cart` & `Address` (user-specific transactional components).
*   **Level 3 (Core Transactions)**:
    *   `Order` (manages payment methods, shipping addresses, statuses, and final pricing).
    *   `Import_Receipt` (records inventory restocking shipments).
*   **Level 4 & 5 (Fulfillment & Stock Logging)**:
    *   `Order_Detail` & `Export_Receipt_Detail` (records granular item details for shipments).
    *   `Stock_Log` (tracks real-time delta logs of inventory adjustments for auditing).

---

## 4. Key Functional Features

### A. Customer Portal (Public Facing)
*   **User Registration & Secure Login**: Allows customers to register accounts, manage personal profile addresses, and login securely using Cookie authentication.
*   **Dynamic Product Catalog**: Customers can browse devices categorized by types, filter them by specific brands, or search using keywords.
*   **Rich Product Detail Pages**: Includes comprehensive product descriptions, dynamic technical specifications (e.g., RAM, GPU, Screen Resolution), and promotional gift information.
*   **Interactive Review System**: Allows logged-in customers to leave star ratings (1 to 5) and write feedback reviews, updating average ratings dynamically.
*   **Shopping Cart & Order Placement**: Streamined workflow for managing cart items, calculating prices, applying discount promotion codes, choosing delivery addresses, and submitting orders.

### B. Administrator Portal (Admin Area)
*   **Business Dashboard**: Provides administrators with central metrics, sales reports, and general inventory status.
*   **Catalog & Master Data Management**: Full Create-Read-Update-Delete (CRUD) capabilities on products, categories, brands, suppliers, and countries.
*   **Dynamic Attribute Specification**: Empowers admins to define custom technical attributes per product category (e.g., creating screen-size attributes only for TVs, and CPU attributes only for Laptops).
*   **Inventory & Warehousing**: Supports stock tracking through import and export receipts, tracking every change in quantity via the `Stock_Log` audit trail.

---

## 5. Software Engineering Best Practices
1.  **Separation of Concerns (SoC)**: The presentation layer (Views & Controllers) interacts solely with Services, which in turn communicate with Repositories. Data objects are parsed via Data Transfer Objects (DTOs) for security.
2.  **Referential Integrity**: Robust database constraints prevent accidental deletions of active categories or brands that are linked to active products.
3.  **Extensibility**: The application is configured to easily transition from a local distributed memory cache to a distributed **Redis Cache** in production environments.
