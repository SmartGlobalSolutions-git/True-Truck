# TrueTruck — Product & Project Overview Document

**Product / Project Name:** TrueTruck  
**Company Name:** True Platforms  
**Document Title:** Product & Project Overview Document  
**Prepared Date:** December 24, 2026  
**Classification:** Confidential — Client Presentation  

---

### 1. Cover Page
- **Product / Project Name:** TrueTruck (Digital Freight & Commercial Vehicle Marketplace)
- **Company Name:** True Platforms
- **Document Title:** Product & Project Overview Document
- **Prepared Date:** December 24, 2026
- **Confidentiality Statement:** This document contains proprietary product specifications, architectural summaries, and strategic recommendations prepared exclusively for client presentation, management review, and business discussions. It must not be copied or disclosed beyond the intended recipients without prior written authorization.

---

### 2. Executive Summary
- **Brief Introduction:** **TrueTruck**, a True Platforms application, is a mobile-first digital marketplace for commercial freight and transport vehicles built with Flutter for Android and iOS. It brings **Truck Owners** (fleet operators and independent vehicle owners) and **Customers** (businesses and individuals moving goods) together on one unified platform.
- **Purpose of the Product:** TrueTruck replaces informal, phone- and broker-dependent truck hiring with a structured digital experience. Truck Owners register verified business profiles and list their commercial vehicles with specifications, photos, and compliance documents. Listed trucks appear directly in the Customer Module's **Truck List**, where Customers browse available vehicles, save favorites to their **Wishlist**, book the vehicle they need, and track bookings across both parties' **My Bookings** screens.
- **Business Idea:** Commercial road transport depends on matching cargo requirements (weight, body type, load category, and route) with the right truck capacity across mini trucks, tempos, 6-wheelers, 10-wheelers, container trucks, open-body trucks, and trailers for local and outstation trips.
- **Problem Solved:** Eliminates scattered broker-led truck discovery, limited visibility of vehicle and business documents, idle fleet capacity, empty return trips, and disorganized trip enquiries.
- **Overall Business Vision:** Establish TrueTruck as a trusted regional and national logistics platform featuring verified vehicle discovery, direct booking and Wishlist convenience, multi-language support (`English`, `Hindi`, `Tamil`), automated dispatch workflows, and scalable revenue growth.

---

### 3. Product Overview
- **Product Description:** TrueTruck operates under `truetruck.in` and is structured around two connected core modules—the **Truck Owner Module** and the **Customer Module**—supported by a shared onboarding and OTP login foundation. Every truck listed by a Truck Owner becomes visible in the Customer **Truck List**, enabling Customers to browse, save trucks in their **Wishlist**, book vehicles, and track all bookings in **My Bookings**, while incoming bookings appear in the Truck Owner's **My Bookings** screen.
- **Product Objectives:**
  - Deliver fast, passwordless mobile OTP sign-in for both Customers and Truck Owners.
  - Build marketplace trust through structured business/GST profiles and vehicle RC & Permit verification.
  - Give Customers an intuitive **Truck List**, **Wishlist**, **Vehicle Booking**, and **My Bookings** experience.
  - Empower Truck Owners with guided fleet listing, **My Trucks** management, and **My Bookings** enquiry handling.
- **Key Functionalities:**

| Area | Capabilities |
| :--- | :--- |
| **Shared Onboarding & Login** | Branded splash, 3-slide product intro, Customer vs. Truck Owner role choice, mobile OTP login (WhatsApp/SMS choice), referral code option, and SMS auto-fill |
| **Truck Owner Module** | 2-step personal & business/GST profile, Home Dashboard, 3-step Add Truck listing (specs, photos, RC & Permit docs, availability & routes), **My Trucks**, **My Bookings** (search & `All`/`New`/`Responded` filters), and Settings |
| **Customer Module** | Customer profile, **Truck List** (showing owner-listed vehicles), **Wishlist** (save preferred trucks), **Vehicle Booking**, **My Bookings** (track bookings & responses), and Settings |
| **Admin Portal (Proposed)** | Central moderation for owner business verification, RC/Permit document approval, and marketplace oversight |

- **Target Audience & Industry Category:** Logistics, freight aggregation, and commercial road transport (B2B and B2C goods movement) serving independent truck owners, fleet operators, SME manufacturers, wholesalers, traders, and individual shippers.
- **Unique Selling Proposition (USP):**
  - Seamless two-sided loop connecting Owner fleet listings directly to Customer Truck Lists, Wishlists, and shared My Bookings.
  - Built-in RC, Permit, and GST capture for verified marketplace trust.
  - Passwordless mobile OTP login with SMS auto-fill and regional language support (`English`, `Hindi`, `Tamil`).

---

### 4. Problem Statement & Proposed Solution

| Market / Stakeholder Challenge | How TrueTruck Solves It |
| :--- | :--- |
| **Broker-dependent truck discovery** | Owner-listed vehicles appear directly in a searchable Customer **Truck List** |
| **Difficulty verifying businesses and vehicles** | Mobile OTP login, GST business profiles, and RC & Permit document uploads |
| **Time spent matching load weight & body type** | Standardized fields for truck type, payload capacity, body type, and load categories |
| **Idle capacity & empty return trips** | Availability dates, one-way/round-trip tags, and route preferences |
| **No quick way to shortlist repeat trucks** | Customer **Wishlist** saves preferred vehicles for one-tap future booking |
| **Missed leads & unclear booking status** | Synchronized **My Bookings** screens for both Truck Owners and Customers |

- **Expected Business Benefits:** Faster load-to-truck matching, higher fleet utilization, reduced intermediary friction, and stronger trust between shippers and fleet owners.

---

### 5. Product Modules & Features

#### Module 1: Shared Onboarding, Role Selection & OTP Login
- **Description:** Unified entry flow introducing TrueTruck, separating Customers and Truck Owners, and authenticating users via mobile OTP.
- **Key Features:** Animated splash & 3-slide onboarding; Customer vs. Truck Owner role selection; mobile number login with WhatsApp/SMS choice and optional referral code; 6-digit OTP verification with resend timer and SMS auto-fill; persistent user session.
- **Workflow, Roles & Outcome:** Guest selects role → verifies mobile OTP → enters Customer or Truck Owner workspace with secure, password-free sign-in.

#### Module 2: Truck Owner Module
- **Description:** Complete fleet-management workspace enabling Truck Owners to build a verified business profile, list trucks, manage their fleet, and respond to customer bookings.
- **Key Features:**
  - **Personal & Business Profile:** Owner details plus Company Name, Business Type, and GST Number.
  - **Home Dashboard:** Welcome summary, fleet & booking metrics, quick "Add Your Truck" action, recent bookings, and truck previews.
  - **3-Step Add Truck & Listing Summary:** (1) Truck Name/Model, Type (`Mini Truck`, `Tempo`, `6 Wheeler`, `10 Wheeler`, `Container Truck`, `Open Body Truck`, `Trailer`), Load Capacity (`Ton`/`Kg`), Body Type (`Closed Container`, `Open Body`, `Half Body`, `Flatbed`, `Tipper`), RC Number, Service Locations, Description; (2) Multi-angle Photos (Camera/Gallery) & RC/Permit documents (`PDF`/`JPG`/`PNG`); (3) Availability, Trip Type, Preferred Load Types (`General`, `Bulk`, `Refrigerated`, `Hazardous`), Route Preference, and Summary confirmation.
  - **My Trucks & My Bookings:** Manage listed trucks; view, search, and filter incoming customer bookings (`All`, `New`, `Responded`); edit profile & language (`English`, `Hindi`, `Tamil`).
- **Workflow, Roles & Outcome:** Truck Owner completes profile → adds truck → listing appears in Customer Truck List → receives bookings in **My Bookings** and responds.

#### Module 3: Customer Module
- **Description:** Shipper workspace enabling Customers to discover trucks listed by Truck Owners, save preferred vehicles to a Wishlist, book vehicles, and monitor bookings.
- **Key Features:**
  - **Customer Profile:** Name, mobile, email, optional company name, address, PIN code, district, and photo.
  - **Truck List:** Displays available trucks listed by Truck Owners with photos, vehicle type, payload capacity, body type, service areas, availability, and route preferences.
  - **Wishlist:** Save option allowing Customers to bookmark favorite trucks for quick reference and repeat booking.
  - **Vehicle Booking & My Bookings:** Book any chosen truck directly from the Truck List or Wishlist and track all bookings and owner responses in **My Bookings**.
- **Workflow, Roles & Outcome:** Customer completes profile → browses **Truck List** → saves favorites to **Wishlist** → books vehicle → tracks status in **My Bookings**.

#### Module 4: Administration & Verification Portal *(Proposed)*
- **Description:** Central operations portal for verifying owner business/GST records, approving RC & Permit documents, assigning Verified badges, and monitoring bookings and support.

---

### 6. Product Workflow
- **End-to-End Marketplace Flow:**
  1. **Truck Owner Onboarding & Listing:** Owner signs in via OTP, completes Personal & Business profile, and lists a truck via the Add Truck wizard.
  2. **Truck Visibility:** Published trucks automatically populate the Customer Module's **Truck List** and appear in the Owner's **My Trucks** list.
  3. **Customer Discovery & Wishlist:** Customer signs in via OTP, completes profile, browses the **Truck List**, and saves preferred trucks to their **Wishlist**.
  4. **Booking & Shared Sync:** Customer books a chosen vehicle → booking appears immediately in both the **Customer's My Bookings** and the **Truck Owner's My Bookings**.
  5. **Response & Coordination:** Truck Owner filters `New` vs. `Responded` bookings in **My Bookings** and responds to coordinate the trip.
- **Admin Workflow (Proposed):** Review submitted GST, RC, and Permit documents → approve Verified badges → monitor platform activity.
- **System Integrations:** Connected cloud services for OTP verification, profile sync, fleet/booking data exchange, device location, SMS auto-fill, camera/gallery capture, and PDF/image document handling.

---

### 7. Project Scope
- **In-Scope Functionalities:** Dual-role onboarding and mobile OTP login; Customer & Truck Owner profile management; Truck Owner Module (Dashboard, 3-Step Add Truck + Summary, My Trucks, My Bookings, Profile/Settings); Customer Module (Truck List, Wishlist, Vehicle Booking, My Bookings, Profile); and Admin Verification Portal (Proposed).
- **Out-of-Scope (Current Release):** Online freight payment escrow, hardware GPS/ELD telematics, FASTag/e-Way Bill government integrations, and automated AI pricing engines.
- **Dependencies & Assumptions:** Relies on cloud backend services for OTP delivery, data sync, and media storage, plus standard app store distribution (Google Play / Apple App Store). Assumes primary initial operations in India (`+91` mobile numbers, 6-digit PIN codes, 15-character GSTIN).

---

### 8. Technology & Architecture
- **Frontend:** Flutter (cross-platform mobile framework for Android and iOS) with responsive scaling and Material Design UI.
- **Backend & API Layer:** Secure HTTPS cloud API services powering authentication, profiles, truck listings, Wishlists, and bookings *(server framework TBD)*.
- **Database & Storage:** Central cloud database and media storage for profiles, vehicle photos, RC/Permit files, Wishlists, and bookings *(engine TBD)*, paired with secure on-device session caching.
- **Hosting / Cloud Infrastructure:** Cloud hosting under `truetruck.in` *(provider details TBD)*.
- **Security & Performance:** Encrypted HTTPS communication, passwordless OTP authentication, role-scoped access, 85% image compression on uploads, and responsive tab-cached mobile navigation.

---

### 9. Target Market & Business Opportunities
- **Target Customers & Segments:** Owner-drivers (1–5 trucks), regional transport agencies, container/tipper/flatbed/trailer operators on the supply side; SME manufacturers, wholesalers, agricultural/textile traders, construction suppliers, and cold-chain shippers on the demand side.
- **Target Industries:** Manufacturing & machinery, FMCG & retail distribution, construction & bulk materials, cold-chain perishables, and industrial/regulated goods.
- **Market Expansion:** Build dense corridor liquidity across South India (`Coimbatore`, `Chennai - Bangalore`, `Tamil Nadu`, `South India`) before expanding to `All India` interstate routes.
- **Competitor Positioning:** Positioned around lightweight, document-verified direct owner-to-shipper discovery and Wishlist-enabled repeat booking rather than broker-heavy dispatch *(formal competitor benchmark: Requires Confirmation)*.

---

### 10. Revenue Model & Monetization Strategy
- **Existing Revenue Model:** Pre-revenue launch model (no active subscription or transaction fees charged to early users).
- **Proposed Future Revenue Opportunities (Pricing TBD):**
  - **Monthly / Annual Subscriptions:** Tiered Truck Owner plans by fleet size or priority listing.
  - **Commission-Based Revenue:** Percentage fee on confirmed bookings once digital payments are enabled.
  - **Lead / Booking Credits:** Credit packs for unlocking direct shipper contact details.
  - **Transaction & Service Charges:** Convenience fees on digital freight settlements or cancellation protection.
  - **Premium Features:** Featured Truck List placement, Verified badge fast-track, and return-load alerts.
  - **Enterprise Packages & Partner Streams:** Annual B2B shipper contracts plus affiliate revenue from cargo insurance, fuel cards, and GPS hardware.

---

### 11. Future Roadmap & Product Vision
- **Phase 1 – Core Platform:** Dual-role onboarding, OTP login, profiles, Truck Owner & Customer marketplace core (Add Truck, Truck List, Wishlist, My Bookings).
- **Phase 2 – Feature Enhancements *(Proposed: Months 1–2)*:** Multi-language translations (`Hindi`, `Tamil`), Admin Verification Portal, enhanced search filters, and booking notifications.
- **Phase 3 – Automation & Integrations *(Proposed: Months 3–4)*:** Push notifications, WhatsApp trip updates, Maps route & distance tools, and subscription/payment gateway integration.
- **Phase 4 – Advanced Features & AI *(Proposed: Months 5–7)*:** AI load-to-truck matching, automated document reading (OCR), fare guidance ranges, and backhaul recommendations.
- **Phase 5 – Business Expansion & Scale *(Proposed: Months 8–12+)*:** Pan-India corridors, Enterprise Shipper Web Portal, multi-branch fleet management, and partner ecosystem integrations.

---

### 12. Future Business Opportunities
- **New Features & Automation:** In-app quote negotiation, one-tap re-booking from Customer Wishlist, automated RC/Permit/Insurance expiry alerts, and digital Proof of Delivery (e-POD).
- **Segments, Geography & Partnerships:** B2B web dispatch portal, pan-India freight corridors, specialized cold-chain/hazardous verticals, and strategic partnerships with insurers, fuel-card networks, FASTag aggregators, and GPS providers.

---

### 13. Security, Compliance & Risk Management
- **Security Controls:** HTTPS encrypted data transport, passwordless mobile OTP authentication, role-based access separation between Truck Owners and Customers, and clean session clearing on logout.
- **Data Protection, Backup & Compliance:** Scheduled server backups and disaster recovery policies (*TBD*); alignment with India's DPDP Act and published Privacy Policy & Terms of Service prior to public store launch (no unverified certifications claimed).
- **Key Risks & Mitigations:** Enforce Admin RC/Permit checks before Verified badges; seed Truck Owner supply in dense regional corridors alongside referral incentives; complete store signing and encrypted token storage prior to public release.

---

### 14. Business Benefits & Expected Outcomes
- **For Customers:** Instant visibility into owner-listed trucks via **Truck List**, quick shortlisting with **Wishlist**, direct booking, and transparent tracking in **My Bookings**.
- **For Truck Owners & Administrators:** Digital fleet storefront, centralized **My Bookings** lead management, reduced idle time, and standardized KYC/document records for Admin oversight.
- **Proposed KPIs (Targets TBD):** Onboarding completion rate, active verified trucks, Wishlist saves per customer, bookings per truck, owner response time, and ≥99% crash-free app sessions.

---

### 15. Implementation & Deployment Plan
- **Development & Testing:** End-to-end functional validation across Android and iOS covering Owner listing, Customer Truck List, Wishlist, and synced My Bookings workflows.
- **Deployment & Rollout:** Staged release via Google Play Testing and Apple TestFlight, followed by a regional pilot onboarding Truck Owners first and opening Customer access.
- **Training & Support:** Short visual guides (`English`, `Hindi`, `Tamil`), dedicated support via `support@truetruck.in`, crash monitoring, and regular maintenance updates.

---

### 16. Conclusion & Strategic Vision
**TrueTruck** unites the **Truck Owner Module** and **Customer Module** into a seamless digital freight marketplace—making it effortless for owners to showcase verified trucks and manage enquiries, and for customers to discover trucks, save favorites to a **Wishlist**, book vehicles, and track **My Bookings**. With a clear roadmap toward automation, AI matching, and pan-India scale, TrueTruck is positioned to become a trusted commercial transport network for True Platforms.

---

### 17. Appendix
- **Glossary:** **Truck List** (Customer catalog of owner-listed trucks) • **Wishlist** (Customer saved trucks) • **My Bookings** (Shared booking tracker for Customer & Owner) • **RC** (Vehicle Registration Certificate) • **GSTIN** (15-digit Tax ID) • **OTP** (One-Time Password) • **TBD** (To Be Determined).
- **Technical Summary:** Flutter mobile application for Android & iOS (`truetruck.in`, support: `support@truetruck.in`).
- **Items for Client Confirmation:** Final legal entity terms/privacy URLs, cloud hosting & backup SLA preferences, and preferred commercial pricing model for Phase 3 monetization.
