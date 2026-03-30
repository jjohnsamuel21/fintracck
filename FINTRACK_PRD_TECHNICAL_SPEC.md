# FinTrack — Personal & Family Finance Intelligence Platform
## Product Requirements Document + Full Technical Specification
### Version 1.0 | Product Manager: Sam | Stack: Flutter + FastAPI + Python

---

## TABLE OF CONTENTS

1. [Executive Summary & Vision](#1-executive-summary--vision)
2. [Product Philosophy & Differentiators](#2-product-philosophy--differentiators)
3. [Technology Stack Architecture](#3-technology-stack-architecture)
4. [System Architecture Overview](#4-system-architecture-overview)
5. [Database Design](#5-database-design)
6. [API Design (FastAPI)](#6-api-design-fastapi)
7. [Flutter App Architecture](#7-flutter-app-architecture)
8. [Screen-by-Screen UI/UX Specification](#8-screen-by-screen-uiux-specification)
9. [Feature Specification (Deep Dive)](#9-feature-specification-deep-dive)
10. [Dashboard Design System](#10-dashboard-design-system)
11. [AI/LLM Intelligence Layer](#11-aillm-intelligence-layer)
12. [Notification Engine Design](#12-notification-engine-design)
13. [Account Aggregator (AA) Integration](#13-account-aggregator-aa-integration)
14. [Development Phases & Roadmap](#14-development-phases--roadmap)
15. [Testing Strategy & Sign-off Protocol](#15-testing-strategy--sign-off-protocol)
16. [File Structure & Codebase Map](#16-file-structure--codebase-map)
17. [Deployment & Production Release Plan](#17-deployment--production-release-plan)
18. [Security & Compliance](#18-security--compliance)

---

## 1. Executive Summary & Vision

### Product Name
**FinTrack** — *"Your Money. Understood."*

### Vision Statement
FinTrack is an intelligent, India-first personal and family finance intelligence platform that unifies all bank accounts, categorizes every rupee spent, provides actionable AI-driven insights, and enables shared financial transparency for families — built with an elegance that makes complex financial data feel approachable to anyone.

### Core Problem Solved
Indians today manage money across 3–7 bank accounts, receive cryptic SMS alerts, drown in PDF statements, and have zero unified view of their cash flow. Existing apps (Walnut, ET Money, Money View) are fragmented and lack:
- True multi-account unified intelligence
- Family/collaborative finance dashboards
- LLM-powered personalized recommendations
- India-specific AA framework integration with SMS parsing fallback
- Elegant, modern UX that doesn't feel like a banking app

### Target Users
- Primary: Urban Indian professionals (25–45), Chennai/Bangalore/Mumbai tier
- Secondary: Dual-income families needing shared financial visibility
- Tertiary: Finance-aware individuals managing loan, savings, and investment accounts

---

## 2. Product Philosophy & Differentiators

### Design Philosophy
- **Clarity over complexity**: Every screen should answer one question well
- **Progressive disclosure**: Show summaries, let users drill down
- **Proactive > reactive**: Don't wait for users to ask — surface what matters
- **Warm intelligence**: AI that feels like a smart friend, not an audit tool

### Key Differentiators vs. Competition

| Feature | FinTrack | Walnut | ET Money | Money View |
|---|---|---|---|---|
| Account Aggregator (AA) | ✅ Full | ❌ | ⚠️ Partial | ❌ |
| SMS + Manual + Statement | ✅ All 3 | ✅ SMS only | ❌ | ✅ SMS |
| Family Collaboration | ✅ Full | ❌ | ❌ | ❌ |
| LLM Insights Engine | ✅ | ❌ | ❌ | ❌ |
| Custom Dashboard Builder | ✅ | ❌ | ⚠️ Limited | ❌ |
| Budget vs Actual Tracking | ✅ Granular | ⚠️ | ✅ | ⚠️ |
| Self-Transfer Detection | ✅ | ❌ | ❌ | ❌ |
| Loan Account Tracking | ✅ | ❌ | ⚠️ | ⚠️ |
| Natural Language Query | ✅ | ❌ | ❌ | ❌ |
| Threshold Alerts (Multi-level) | ✅ 3-level | ❌ | ❌ | ⚠️ |

---

## 3. Technology Stack Architecture

### 3.1 Mobile — Flutter

```
Flutter SDK: 3.22+ (Dart 3.4+)
State Management: Riverpod 2.x (with code generation)
Navigation: Go Router 14.x (declarative, deep-link ready)
HTTP Client: Dio 5.x (with interceptors for auth + retry)
Local Storage: Hive 2.x (encrypted, for cached data)
Secure Storage: flutter_secure_storage (tokens, PINs)
Charts: fl_chart 0.68+ (custom rendering)
Push Notifications: Firebase Cloud Messaging (FCM)
Background Tasks: workmanager (for SMS sync, scheduled jobs)
File Handling: file_picker + path_provider
Image/Doc AI Parse: Camera + image_picker → OCR via backend
Biometrics: local_auth (fingerprint/face unlock)
Connectivity: connectivity_plus
Analytics: Firebase Analytics + Crashlytics
Deep Links: app_links
Internationalization: intl (en, ta, hi at minimum)
Animations: flutter_animate + Lottie
Design System: Custom FinTrack Design System (no Material 3 defaults)
```

### 3.2 Backend — FastAPI (Python)

```
Python: 3.12+
Framework: FastAPI 0.115+
ASGI Server: Uvicorn + Gunicorn (multi-worker production)
Database ORM: SQLAlchemy 2.0 (async) + Alembic (migrations)
Primary DB: PostgreSQL 16 (RDS in production)
Cache: Redis 7.x (Elasticache in production)
Task Queue: Celery 5.x + Redis broker
Search: PostgreSQL full-text search (phase 1), Elasticsearch (phase 3+)
Auth: Firebase Admin SDK (Google SSO) + custom JWT (refresh tokens)
File Storage: AWS S3 (statement PDFs, profile images)
SMS Parsing: Custom NLP pipeline (regex + spaCy + LLM fallback)
PDF Parsing: pdfplumber + PyMuPDF + LLM-assisted extraction
OCR: AWS Textract (for statement images)
AI/LLM: AWS Bedrock (Claude Sonnet / Haiku) via boto3
Notifications: FCM Admin SDK + AWS SNS (fallback)
AA Integration: Setu AA API (primary) + Sahamati (fallback)
Monitoring: Prometheus + Grafana / AWS CloudWatch
Logging: Structlog → CloudWatch Logs
API Docs: Auto-generated via FastAPI OpenAPI
Testing: pytest + pytest-asyncio + httpx
```

### 3.3 Infrastructure

```
Cloud: AWS (Mumbai region — ap-south-1)
Container: Docker + Docker Compose (dev) → AWS ECS Fargate (prod)
CI/CD: GitHub Actions → ECR → ECS Blue/Green Deploy
CDN: CloudFront (for S3 assets)
Secrets: AWS Secrets Manager
SSL: AWS Certificate Manager
DNS: Route 53
Email: AWS SES (transactional)
Environment: dev → staging → production (3 environments)
```

### 3.4 Development Tools

```
Version Control: Git + GitHub (feature branch strategy)
API Testing: Postman + automated pytest
Flutter Testing: flutter_test + integration_test
Code Quality: pre-commit hooks (Black, isort, flake8 for Python; dart analyze, dart format)
Project Management: Linear (or Notion for solo)
Docs: This specification + Swagger UI (auto)
Emulator: Android Emulator (already in place)
```

---

## 4. System Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                        FLUTTER APP                              │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌───────────────────┐  │
│  │  Auth    │ │Dashboard │ │Accounts  │ │  Intelligence     │  │
│  │  Module  │ │  Module  │ │  Module  │ │  (Insights/Query) │  │
│  └────┬─────┘ └────┬─────┘ └────┬─────┘ └────────┬──────────┘  │
│       └─────────────┴─────────────┴─────────────────┘           │
│                         Dio HTTP + Interceptors                  │
└───────────────────────────┬─────────────────────────────────────┘
                            │ HTTPS/REST + WebSocket
┌───────────────────────────▼─────────────────────────────────────┐
│                      AWS API GATEWAY / ALB                       │
└───────────────────────────┬─────────────────────────────────────┘
                            │
┌───────────────────────────▼─────────────────────────────────────┐
│                    FASTAPI BACKEND (ECS Fargate)                 │
│                                                                  │
│  ┌────────────┐  ┌──────────────┐  ┌────────────────────────┐   │
│  │ Auth       │  │ Transactions │  │  AI Intelligence       │   │
│  │ Service    │  │ Service      │  │  Service (Bedrock)     │   │
│  └────────────┘  └──────────────┘  └────────────────────────┘   │
│  ┌────────────┐  ┌──────────────┐  ┌────────────────────────┐   │
│  │ Accounts   │  │ Notification │  │  Report/Export         │   │
│  │ Service    │  │ Service      │  │  Service               │   │
│  └────────────┘  └──────────────┘  └────────────────────────┘   │
│  ┌────────────┐  ┌──────────────┐  ┌────────────────────────┐   │
│  │ Budget     │  │ Collab       │  │  AA Connector          │   │
│  │ Service    │  │ Service      │  │  Service               │   │
│  └────────────┘  └──────────────┘  └────────────────────────┘   │
│                                                                  │
│               Celery Task Queue (Background Jobs)                │
└──────────┬────────────────┬──────────────┬──────────────────────┘
           │                │              │
    ┌──────▼─────┐  ┌───────▼────┐  ┌─────▼──────────┐
    │ PostgreSQL │  │   Redis    │  │   AWS S3       │
    │  (RDS)     │  │  (Cache)   │  │  (Files/Docs)  │
    └────────────┘  └────────────┘  └────────────────┘
           │
    ┌──────▼──────────────────────────────────────────┐
    │           EXTERNAL INTEGRATIONS                  │
    │  ┌──────────┐  ┌──────────┐  ┌────────────────┐ │
    │  │ Setu AA  │  │ Firebase │  │  AWS Textract  │ │
    │  │ API      │  │ (Auth)   │  │  (OCR)         │ │
    │  └──────────┘  └──────────┘  └────────────────┘ │
    │  ┌──────────┐  ┌──────────┐  ┌────────────────┐ │
    │  │ AWS FCM  │  │ Bedrock  │  │  AWS SES       │ │
    │  │ (Push)   │  │ (Claude) │  │  (Email)       │ │
    │  └──────────┘  └──────────┘  └────────────────┘ │
    └─────────────────────────────────────────────────┘
```

---

## 5. Database Design

### 5.1 Core Tables (PostgreSQL)

#### users
```sql
CREATE TABLE users (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    firebase_uid        VARCHAR(128) UNIQUE NOT NULL,
    email               VARCHAR(255) UNIQUE,
    phone               VARCHAR(20) UNIQUE,
    full_name           VARCHAR(255),
    avatar_url          TEXT,
    auth_provider       VARCHAR(20) NOT NULL,  -- 'google' | 'phone' | 'email'
    preferred_currency  VARCHAR(10) DEFAULT 'INR',
    timezone            VARCHAR(50) DEFAULT 'Asia/Kolkata',
    onboarding_complete BOOLEAN DEFAULT FALSE,
    app_pin_hash        VARCHAR(255),           -- Optional app lock PIN
    biometric_enabled   BOOLEAN DEFAULT FALSE,
    sms_parsing_enabled BOOLEAN DEFAULT TRUE,
    notification_prefs  JSONB DEFAULT '{}',
    family_group_id     UUID REFERENCES family_groups(id),
    created_at          TIMESTAMPTZ DEFAULT NOW(),
    updated_at          TIMESTAMPTZ DEFAULT NOW(),
    deleted_at          TIMESTAMPTZ           -- soft delete
);
```

#### accounts
```sql
CREATE TABLE accounts (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    bank_name           VARCHAR(100) NOT NULL,
    account_number_last4 VARCHAR(4),          -- masked, last 4 digits only
    account_number_hash  VARCHAR(255),        -- SHA-256 of full account number
    ifsc_code           VARCHAR(20),
    account_holder_name VARCHAR(255),
    account_type        VARCHAR(50) NOT NULL, -- See AccountType enum below
    category            VARCHAR(50) NOT NULL, -- See AccountCategory enum below
    connection_method   VARCHAR(30) NOT NULL, -- 'aa' | 'sms' | 'manual' | 'statement'
    aa_consent_id       VARCHAR(255),         -- from Setu AA
    aa_consent_expiry   TIMESTAMPTZ,
    balance             DECIMAL(15,2),
    balance_updated_at  TIMESTAMPTZ,
    currency            VARCHAR(10) DEFAULT 'INR',
    is_active           BOOLEAN DEFAULT TRUE,
    is_primary          BOOLEAN DEFAULT FALSE,
    color_tag           VARCHAR(7),           -- hex color for UI
    custom_nickname     VARCHAR(100),
    logo_url            TEXT,                 -- bank logo
    loan_details        JSONB,               -- if category=LOAN: {principal, emi, tenure, outstanding}
    credit_details      JSONB,               -- if type=CREDIT: {limit, billing_date, due_date}
    metadata            JSONB DEFAULT '{}',
    created_at          TIMESTAMPTZ DEFAULT NOW(),
    updated_at          TIMESTAMPTZ DEFAULT NOW(),
    deleted_at          TIMESTAMPTZ
);

-- AccountType: SAVINGS | CURRENT | SALARY | CREDIT | LOAN_PERSONAL | LOAN_HOME | LOAN_VEHICLE | FIXED_DEPOSIT | RD | WALLET | INVESTMENT
-- AccountCategory: INCOME | EXPENDITURE | SAVINGS | INVESTMENT | LOAN

CREATE INDEX idx_accounts_user_id ON accounts(user_id);
CREATE INDEX idx_accounts_active ON accounts(is_active, deleted_at);
```

#### transactions
```sql
CREATE TABLE transactions (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    account_id          UUID NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
    user_id             UUID NOT NULL REFERENCES users(id),
    
    -- Core transaction data
    transaction_ref     VARCHAR(255),         -- bank reference number
    amount              DECIMAL(15,2) NOT NULL,
    type                VARCHAR(10) NOT NULL, -- 'debit' | 'credit'
    balance_after       DECIMAL(15,2),
    transaction_date    TIMESTAMPTZ NOT NULL,
    value_date          TIMESTAMPTZ,
    
    -- Categorization
    category            VARCHAR(100),         -- e.g. 'food.restaurant', 'transport.fuel'
    subcategory         VARCHAR(100),
    merchant_name       VARCHAR(255),
    merchant_category   VARCHAR(100),
    is_self_transfer    BOOLEAN DEFAULT FALSE,
    counterpart_account_id UUID REFERENCES accounts(id), -- for self-transfers
    
    -- Source & raw data
    source              VARCHAR(30) NOT NULL, -- 'aa' | 'sms' | 'manual' | 'statement'
    raw_sms_text        TEXT,
    raw_description     TEXT,
    
    -- AI/ML enrichment
    enrichment_status   VARCHAR(20) DEFAULT 'pending', -- 'pending'|'done'|'failed'|'skipped'
    ai_category         VARCHAR(100),
    ai_confidence       DECIMAL(5,4),
    ai_merchant         VARCHAR(255),
    ai_notes            TEXT,
    
    -- User overrides
    user_category       VARCHAR(100),
    user_notes          TEXT,
    user_tags           TEXT[],
    
    -- Flags
    is_recurring        BOOLEAN DEFAULT FALSE,
    recurring_pattern_id UUID REFERENCES recurring_patterns(id),
    is_excluded         BOOLEAN DEFAULT FALSE,  -- exclude from analytics
    needs_review        BOOLEAN DEFAULT FALSE,  -- for unknown/misc items
    
    metadata            JSONB DEFAULT '{}',
    created_at          TIMESTAMPTZ DEFAULT NOW(),
    updated_at          TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_txn_account_id ON transactions(account_id);
CREATE INDEX idx_txn_user_id ON transactions(user_id);
CREATE INDEX idx_txn_date ON transactions(transaction_date DESC);
CREATE INDEX idx_txn_category ON transactions(category);
CREATE INDEX idx_txn_needs_review ON transactions(needs_review) WHERE needs_review = TRUE;
CREATE INDEX idx_txn_date_user ON transactions(user_id, transaction_date DESC);
```

#### categories (Master Category Reference)
```sql
CREATE TABLE categories (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code        VARCHAR(100) UNIQUE NOT NULL,  -- e.g. 'food.restaurant'
    parent_code VARCHAR(100),                  -- e.g. 'food'
    label       VARCHAR(100) NOT NULL,         -- e.g. 'Restaurant'
    icon        VARCHAR(50),                   -- emoji or icon name
    color       VARCHAR(7),                    -- hex
    is_system   BOOLEAN DEFAULT TRUE,          -- system vs user-created
    is_income   BOOLEAN DEFAULT FALSE,
    keywords    TEXT[],                        -- for auto-categorization matching
    created_at  TIMESTAMPTZ DEFAULT NOW()
);
-- Pre-seeded with ~120 categories (see seed data section)
```

#### budgets
```sql
CREATE TABLE budgets (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES users(id),
    family_group_id UUID REFERENCES family_groups(id),
    name            VARCHAR(100) NOT NULL,
    period_type     VARCHAR(20) NOT NULL,  -- 'monthly' | 'weekly' | 'custom'
    period_start    DATE NOT NULL,
    period_end      DATE NOT NULL,
    is_recurring    BOOLEAN DEFAULT TRUE,
    currency        VARCHAR(10) DEFAULT 'INR',
    created_at      TIMESTAMPTZ DEFAULT NOW(),
    updated_at      TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE budget_items (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    budget_id       UUID NOT NULL REFERENCES budgets(id) ON DELETE CASCADE,
    category_code   VARCHAR(100) NOT NULL,
    account_id      UUID REFERENCES accounts(id),  -- null = all accounts
    allocated_amount DECIMAL(15,2) NOT NULL,
    alert_at_percent INTEGER DEFAULT 80,           -- warn at 80% of budget
    notes           TEXT,
    created_at      TIMESTAMPTZ DEFAULT NOW()
);
```

#### notification_thresholds
```sql
CREATE TABLE notification_thresholds (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES users(id),
    account_id      UUID REFERENCES accounts(id),   -- null = all accounts
    category_code   VARCHAR(100),                   -- null = any
    threshold_type  VARCHAR(30) NOT NULL,  -- 'daily_spend'|'monthly_spend'|'balance_low'|'single_txn'
    level_warn      DECIMAL(15,2),         -- first warning threshold
    level_alert     DECIMAL(15,2),         -- critical threshold
    is_active       BOOLEAN DEFAULT TRUE,
    created_at      TIMESTAMPTZ DEFAULT NOW()
);
```

#### family_groups
```sql
CREATE TABLE family_groups (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name        VARCHAR(100) NOT NULL,
    created_by  UUID NOT NULL REFERENCES users(id),
    invite_code VARCHAR(20) UNIQUE,
    settings    JSONB DEFAULT '{}',
    created_at  TIMESTAMPTZ DEFAULT NOW(),
    updated_at  TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE family_group_members (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    family_group_id UUID NOT NULL REFERENCES family_groups(id),
    user_id         UUID NOT NULL REFERENCES users(id),
    role            VARCHAR(20) NOT NULL,  -- 'owner' | 'member' | 'viewer'
    display_name    VARCHAR(100),
    share_level     VARCHAR(20) DEFAULT 'summary', -- 'full'|'summary'|'masked'
    account_visibility JSONB DEFAULT '{}',         -- per-account share settings
    joined_at       TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(family_group_id, user_id)
);
```

#### insights (AI-generated)
```sql
CREATE TABLE insights (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES users(id),
    family_group_id UUID REFERENCES family_groups(id),
    insight_type    VARCHAR(50) NOT NULL,  -- 'anomaly'|'saving_tip'|'risk'|'goal'|'trend'
    title           VARCHAR(255) NOT NULL,
    body            TEXT NOT NULL,
    action_label    VARCHAR(100),
    action_data     JSONB,
    period_start    DATE,
    period_end      DATE,
    severity        VARCHAR(20) DEFAULT 'info', -- 'info'|'warning'|'critical'
    is_read         BOOLEAN DEFAULT FALSE,
    is_dismissed    BOOLEAN DEFAULT FALSE,
    generated_at    TIMESTAMPTZ DEFAULT NOW(),
    expires_at      TIMESTAMPTZ,
    metadata        JSONB DEFAULT '{}'
);
```

#### recurring_patterns
```sql
CREATE TABLE recurring_patterns (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES users(id),
    account_id      UUID REFERENCES accounts(id),
    name            VARCHAR(255) NOT NULL,
    category_code   VARCHAR(100),
    merchant_name   VARCHAR(255),
    expected_amount DECIMAL(15,2),
    frequency       VARCHAR(20) NOT NULL, -- 'monthly'|'weekly'|'yearly'|'bimonthly'
    expected_day    INTEGER,              -- day of month/week
    tolerance_days  INTEGER DEFAULT 3,
    tolerance_amt   DECIMAL(15,2),        -- ±variance allowed
    is_active       BOOLEAN DEFAULT TRUE,
    last_detected   TIMESTAMPTZ,
    created_at      TIMESTAMPTZ DEFAULT NOW()
);
```

#### query_history (Natural Language Queries)
```sql
CREATE TABLE query_history (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     UUID NOT NULL REFERENCES users(id),
    query_text  TEXT NOT NULL,
    parsed_filters JSONB,              -- what filters the LLM extracted
    result_count INTEGER,
    response_summary TEXT,
    created_at  TIMESTAMPTZ DEFAULT NOW()
);
```

#### sms_raw (Raw SMS Store)
```sql
CREATE TABLE sms_raw (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES users(id),
    sender          VARCHAR(50),
    body            TEXT NOT NULL,
    received_at     TIMESTAMPTZ NOT NULL,
    processed       BOOLEAN DEFAULT FALSE,
    transaction_id  UUID REFERENCES transactions(id),
    parse_error     TEXT,
    created_at      TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_sms_unprocessed ON sms_raw(processed) WHERE processed = FALSE;
```

#### statement_uploads
```sql
CREATE TABLE statement_uploads (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES users(id),
    account_id      UUID REFERENCES accounts(id),
    file_name       VARCHAR(255),
    file_url        TEXT NOT NULL,              -- S3 URL
    file_type       VARCHAR(20),               -- 'pdf'|'csv'|'xlsx'|'image'
    bank_name       VARCHAR(100),
    period_start    DATE,
    period_end      DATE,
    parse_status    VARCHAR(20) DEFAULT 'pending', -- 'pending'|'processing'|'done'|'failed'
    transactions_extracted INTEGER DEFAULT 0,
    error_message   TEXT,
    created_at      TIMESTAMPTZ DEFAULT NOW(),
    processed_at    TIMESTAMPTZ
);
```

---

## 6. API Design (FastAPI)

### 6.1 API Structure Overview

```
/api/v1/
├── /auth/
│   ├── POST /google          → Exchange Firebase token → JWT
│   ├── POST /phone           → Phone OTP initiation
│   ├── POST /phone/verify    → Verify OTP → JWT
│   ├── POST /refresh         → Refresh JWT
│   └── DELETE /logout        → Invalidate token
│
├── /users/
│   ├── GET /me               → Current user profile
│   ├── PATCH /me             → Update profile
│   ├── PATCH /me/preferences → Notification/UI prefs
│   └── DELETE /me            → Account deletion (GDPR)
│
├── /accounts/
│   ├── GET /                 → List user accounts
│   ├── POST /                → Create account (manual)
│   ├── GET /{id}             → Account detail
│   ├── PATCH /{id}           → Update account
│   ├── DELETE /{id}          → Delink account (soft delete)
│   ├── GET /{id}/balance     → Latest balance
│   ├── POST /{id}/refresh    → Trigger data refresh
│   └── GET /summary          → Aggregate balance summary
│
├── /transactions/
│   ├── GET /                 → List (paginated, filterable)
│   ├── POST /                → Manual entry
│   ├── GET /{id}             → Transaction detail
│   ├── PATCH /{id}           → Update category/notes
│   ├── POST /bulk            → Bulk import from statement
│   ├── GET /summary          → Aggregated summary by category/period
│   ├── GET /spending-trend   → Month-over-month trend data
│   ├── GET /self-transfers   → List self-transfers
│   └── GET /needs-review     → Transactions needing categorization
│
├── /categories/
│   ├── GET /                 → Full category tree
│   ├── POST /                → Create custom category
│   └── PATCH /{id}           → Update custom category
│
├── /budgets/
│   ├── GET /                 → List budgets
│   ├── POST /                → Create budget
│   ├── GET /{id}             → Budget detail with actuals
│   ├── PATCH /{id}           → Update budget
│   ├── DELETE /{id}          → Delete budget
│   └── GET /{id}/progress    → Real-time budget vs actual
│
├── /dashboards/
│   ├── GET /overview         → Main overview KPIs
│   ├── GET /cashflow         → Cash flow dashboard data
│   ├── GET /spending         → Spending analysis data
│   ├── GET /savings          → Savings & net worth data
│   ├── GET /loans            → Loan tracking data
│   ├── GET /family           → Family combined view data
│   └── GET /custom           → User-configured custom widgets
│
├── /insights/
│   ├── GET /                 → All insights (paginated)
│   ├── GET /active           → Non-dismissed, non-expired
│   ├── POST /{id}/dismiss    → Dismiss insight
│   └── POST /generate        → Trigger manual regeneration
│
├── /query/
│   ├── POST /natural         → Natural language query → structured result
│   └── GET /history          → Query history
│
├── /notifications/
│   ├── GET /thresholds       → List alert thresholds
│   ├── POST /thresholds      → Create threshold
│   ├── PATCH /thresholds/{id}→ Update threshold
│   ├── DELETE /thresholds/{id}→ Delete threshold
│   ├── GET /history          → Notification history
│   └── POST /test            → Send test notification
│
├── /family/
│   ├── POST /group           → Create family group
│   ├── GET /group            → My family group
│   ├── POST /group/invite    → Generate invite link
│   ├── POST /group/join      → Join via invite code
│   ├── PATCH /group/members/{id}→ Update member settings
│   ├── DELETE /group/members/{id}→ Remove member
│   └── GET /group/dashboard  → Family combined dashboard
│
├── /uploads/
│   ├── POST /statement       → Upload bank statement (PDF/CSV/Image)
│   ├── GET /statement/{id}   → Upload status + parsed transactions
│   └── POST /sms             → Bulk SMS submission from mobile
│
└── /aa/                      ← Account Aggregator (Setu)
    ├── POST /consent/initiate → Start AA consent flow
    ├── POST /consent/confirm  → Handle consent callback
    ├── GET /consent/{id}      → Consent status
    ├── DELETE /consent/{id}   → Revoke consent
    └── POST /fetch/{account_id}→ Fetch latest transactions via AA
```

### 6.2 Request/Response Examples

#### GET /api/v1/dashboards/overview
```json
{
  "period": { "from": "2025-03-01", "to": "2025-03-31", "label": "March 2025" },
  "net_worth": {
    "total": 485000.00,
    "assets": 620000.00,
    "liabilities": 135000.00,
    "change_pct": 3.2,
    "change_amount": 15200.00
  },
  "cash_flow": {
    "total_income": 125000.00,
    "total_expense": 78300.00,
    "net": 46700.00,
    "savings_rate": 37.4
  },
  "accounts": [
    {
      "id": "uuid",
      "nickname": "HDFC Salary",
      "bank": "HDFC Bank",
      "category": "INCOME",
      "balance": 45200.00,
      "type": "SAVINGS",
      "last_updated": "2025-03-28T18:30:00Z"
    }
  ],
  "top_spending_categories": [
    { "category": "food.restaurant", "label": "Restaurants", "amount": 8400.00, "pct_of_expense": 10.7 }
  ],
  "insights_count": 3,
  "thresholds_triggered": 1,
  "needs_review_count": 5
}
```

---

## 7. Flutter App Architecture

### 7.1 Project Structure

```
lib/
├── main.dart                         # App entry + DI setup
├── app.dart                          # MaterialApp with GoRouter
│
├── core/
│   ├── constants/
│   │   ├── app_colors.dart           # FinTrack color palette
│   │   ├── app_typography.dart       # Text styles
│   │   ├── app_spacing.dart          # Spacing constants
│   │   ├── api_endpoints.dart        # All API URL constants
│   │   └── category_constants.dart   # All 120+ transaction categories
│   ├── errors/
│   │   ├── app_error.dart
│   │   └── error_handler.dart
│   ├── extensions/
│   │   ├── currency_extension.dart   # formatINR, formatCompact
│   │   ├── date_extension.dart
│   │   └── string_extension.dart
│   ├── network/
│   │   ├── dio_client.dart           # Configured Dio instance
│   │   ├── auth_interceptor.dart     # JWT attach + refresh
│   │   └── api_response.dart         # Generic response wrapper
│   ├── storage/
│   │   ├── secure_storage.dart       # flutter_secure_storage wrapper
│   │   └── hive_service.dart         # Local cache
│   ├── theme/
│   │   ├── app_theme.dart            # Light + Dark ThemeData
│   │   └── fintrack_design_system.dart # Design tokens
│   └── utils/
│       ├── validators.dart
│       ├── formatters.dart
│       └── analytics.dart
│
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── auth_repository.dart
│   │   │   └── auth_api.dart
│   │   ├── domain/
│   │   │   ├── user_model.dart
│   │   │   └── auth_state.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── splash_screen.dart
│   │       │   ├── onboarding_screen.dart
│   │       │   ├── login_screen.dart
│   │       │   ├── phone_auth_screen.dart
│   │       │   ├── otp_screen.dart
│   │       │   └── pin_setup_screen.dart
│   │       ├── providers/
│   │       │   └── auth_provider.dart
│   │       └── widgets/
│   │           ├── google_sign_in_button.dart
│   │           └── biometric_prompt.dart
│   │
│   ├── dashboard/
│   │   ├── data/
│   │   │   └── dashboard_repository.dart
│   │   ├── domain/
│   │   │   └── dashboard_models.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── home_dashboard_screen.dart
│   │       │   ├── cashflow_dashboard_screen.dart
│   │       │   ├── spending_dashboard_screen.dart
│   │       │   ├── savings_dashboard_screen.dart
│   │       │   ├── loan_dashboard_screen.dart
│   │       │   ├── family_dashboard_screen.dart
│   │       │   └── custom_dashboard_screen.dart
│   │       ├── providers/
│   │       │   └── dashboard_provider.dart
│   │       └── widgets/
│   │           ├── kpi_card.dart
│   │           ├── trend_chart.dart
│   │           ├── donut_chart.dart
│   │           ├── cash_flow_bar.dart
│   │           ├── account_balance_card.dart
│   │           ├── insight_banner.dart
│   │           └── period_selector.dart
│   │
│   ├── accounts/
│   │   ├── data/
│   │   │   └── accounts_repository.dart
│   │   ├── domain/
│   │   │   └── account_model.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── accounts_list_screen.dart
│   │       │   ├── account_detail_screen.dart
│   │       │   ├── add_account_screen.dart
│   │       │   ├── aa_consent_flow_screen.dart
│   │       │   └── statement_upload_screen.dart
│   │       ├── providers/
│   │       │   └── accounts_provider.dart
│   │       └── widgets/
│   │           ├── account_card.dart
│   │           ├── bank_selector.dart
│   │           └── connection_method_picker.dart
│   │
│   ├── transactions/
│   │   ├── data/
│   │   │   └── transactions_repository.dart
│   │   ├── domain/
│   │   │   └── transaction_model.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── transactions_list_screen.dart
│   │       │   ├── transaction_detail_screen.dart
│   │       │   ├── add_transaction_screen.dart
│   │       │   └── needs_review_screen.dart
│   │       ├── providers/
│   │       │   └── transactions_provider.dart
│   │       └── widgets/
│   │           ├── transaction_tile.dart
│   │           ├── category_picker.dart
│   │           ├── transaction_filter_sheet.dart
│   │           └── date_group_header.dart
│   │
│   ├── budgets/
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── budgets_screen.dart
│   │       │   ├── create_budget_screen.dart
│   │       │   └── budget_detail_screen.dart
│   │       └── widgets/
│   │           ├── budget_progress_bar.dart
│   │           └── budget_item_tile.dart
│   │
│   ├── insights/
│   │   └── presentation/
│   │       ├── screens/
│   │       │   └── insights_screen.dart
│   │       └── widgets/
│   │           ├── insight_card.dart
│   │           └── risk_meter.dart
│   │
│   ├── query/
│   │   └── presentation/
│   │       ├── screens/
│   │       │   └── natural_query_screen.dart
│   │       └── widgets/
│   │           ├── query_chip.dart
│   │           └── query_result_view.dart
│   │
│   ├── family/
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── family_setup_screen.dart
│   │       │   ├── family_invite_screen.dart
│   │       │   └── family_settings_screen.dart
│   │       └── widgets/
│   │           ├── member_card.dart
│   │           └── shared_account_toggle.dart
│   │
│   ├── notifications/
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── notifications_screen.dart
│   │       │   └── threshold_settings_screen.dart
│   │       └── widgets/
│   │           └── notification_tile.dart
│   │
│   └── settings/
│       └── presentation/
│           ├── screens/
│           │   ├── settings_screen.dart
│           │   ├── profile_screen.dart
│           │   ├── security_screen.dart
│           │   └── data_export_screen.dart
│           └── widgets/
│               └── settings_section.dart
│
├── shared/
│   ├── widgets/
│   │   ├── ft_button.dart            # FinTrack primary button
│   │   ├── ft_text_field.dart
│   │   ├── ft_bottom_sheet.dart
│   │   ├── ft_chip.dart
│   │   ├── ft_empty_state.dart
│   │   ├── ft_error_view.dart
│   │   ├── ft_loading_shimmer.dart
│   │   ├── ft_snackbar.dart
│   │   ├── ft_app_bar.dart
│   │   ├── amount_display.dart       # Formatted currency widget
│   │   └── category_icon.dart        # Category icon + color chip
│   └── animations/
│       ├── count_up_animation.dart
│       └── shimmer_widget.dart
│
└── navigation/
    ├── app_router.dart               # GoRouter config
    └── bottom_nav.dart               # Main tab navigation
```

### 7.2 Design System (FinTrack)

```dart
// core/theme/app_colors.dart
class FinTrackColors {
  // Brand
  static const primary       = Color(0xFF1A3C5E);   // Deep Navy
  static const primaryLight  = Color(0xFF2D6A9F);   // Medium Blue
  static const accent        = Color(0xFF00D4AA);   // Teal Mint (unique differentiator)
  static const accentDark    = Color(0xFF00A882);
  
  // Semantic
  static const income        = Color(0xFF2ECC71);   // Green
  static const expense       = Color(0xFFE74C3C);   // Red
  static const savings       = Color(0xFF3498DB);   // Blue
  static const loan          = Color(0xFFF39C12);   // Orange
  static const investment    = Color(0xFF9B59B6);   // Purple
  static const warning       = Color(0xFFF1C40F);   // Yellow
  static const critical      = Color(0xFFE74C3C);
  
  // Neutrals
  static const background    = Color(0xFFF8FAFC);
  static const surfaceLight  = Color(0xFFFFFFFF);
  static const surface       = Color(0xFFF1F5F9);
  static const borderLight   = Color(0xFFE2E8F0);
  static const textPrimary   = Color(0xFF1E293B);
  static const textSecondary = Color(0xFF64748B);
  static const textMuted     = Color(0xFF94A3B8);
  
  // Dark Mode equivalents
  static const backgroundDark   = Color(0xFF0F172A);
  static const surfaceDark      = Color(0xFF1E293B);
  static const surfaceDarkCard  = Color(0xFF334155);
  static const textPrimaryDark  = Color(0xFFF1F5F9);
  static const textSecondaryDark= Color(0xFF94A3B8);
}
```

---

## 8. Screen-by-Screen UI/UX Specification

### SCREEN 01 — Splash Screen

**File**: `splash_screen.dart`
**Route**: `/` (initial)

**Layout**:
```
┌─────────────────────────┐
│                         │
│                         │
│    [FinTrack Logo]      │  ← Animated SVG, navy + teal mint
│    FinTrack             │  ← Animated text reveal
│    Your Money.          │
│    Understood.          │
│                         │
│    [Animated Ring/      │
│     Loading Indicator]  │  ← Teal mint ring, thin
│                         │
└─────────────────────────┘
```

**Logic**: Check auth state → route to Login or Home
**Animation**: Logo fades in with scale (0.8→1.0), tagline slides up with delay
**Duration**: 2.0 seconds max

---

### SCREEN 02 — Onboarding (3 slides)

**File**: `onboarding_screen.dart`
**Route**: `/onboarding`

**Slide 1 — "Unify Your Money"**
```
┌─────────────────────────┐
│  Skip                   │
│                         │
│  [Illustration:         │
│   Multiple bank cards   │
│   converging into 1]    │
│                         │
│  Unify Your Money       │
│  See all accounts,      │
│  all banks, one view.   │
│                         │
│  ○●○○                   │  ← Dot indicators
│         [Next →]        │
└─────────────────────────┘
```

**Slide 2 — "Insights That Matter"**
```
┌─────────────────────────┐
│  Skip                   │
│  [Chart illustration    │
│   with AI spark icon]   │
│                         │
│  Insights That Matter   │
│  AI-powered analysis    │
│  personalized for you.  │
│                         │
│  ●○○○ → ○●○○            │
│         [Next →]        │
└─────────────────────────┘
```

**Slide 3 — "Finance as a Family"**
```
┌─────────────────────────┐
│  Skip                   │
│  [Two people, shared    │
│   dashboard illustration]│
│                         │
│  Finance as a Family    │
│  Share visibility,      │
│  not passwords.         │
│                         │
│  ○○●○ → ○○○●            │
│      [Get Started]      │
└─────────────────────────┘
```

**Components**: PageView, animated dot indicators, Lottie illustrations per slide

---

### SCREEN 03 — Login Screen

**File**: `login_screen.dart`
**Route**: `/login`

```
┌─────────────────────────┐
│                         │
│  [Back to top visual    │
│   with gradient mesh]   │
│                         │
│  Welcome to FinTrack    │
│  Sign in to continue    │
│                         │
│  ┌─────────────────────┐│
│  │  [G] Continue with  ││  ← Google Sign In
│  │      Google         ││
│  └─────────────────────┘│
│                         │
│         ─── or ───      │
│                         │
│  ┌─────────────────────┐│
│  │  +91 │ Phone Number ││  ← Phone input with flag picker
│  └─────────────────────┘│
│                         │
│       [Send OTP]        │
│                         │
│  By continuing, you     │
│  agree to our Terms &   │
│  Privacy Policy.        │
│                         │
└─────────────────────────┘
```

**States**: Default, Loading (button shimmer), Error
**Validation**: Indian phone number regex, real-time formatting

---

### SCREEN 04 — OTP Verification

**File**: `otp_screen.dart`

```
┌─────────────────────────┐
│  ← Back                 │
│                         │
│  Enter the code sent to │
│  +91 98765 43210        │
│                         │
│  ┌──┐ ┌──┐ ┌──┐ ┌──┐   │  ← 4-box OTP input, auto-focus
│  │  │ │  │ │  │ │  │   │
│  └──┘ └──┘ └──┘ └──┘   │
│                         │
│  Resend in 0:45         │  ← Countdown timer
│                         │
│  [Verify & Continue]    │
│                         │
└─────────────────────────┘
```

---

### SCREEN 05 — App PIN Setup

**File**: `pin_setup_screen.dart`

```
┌─────────────────────────┐
│                         │
│  🔐 Set Your App PIN    │
│  This protects your     │
│  financial data locally │
│                         │
│  ● ● ○ ○ ○ ○           │  ← Dot fill as user types
│                         │
│  [1] [2] [3]            │
│  [4] [5] [6]            │
│  [7] [8] [9]            │
│     [0] [⌫]             │
│                         │
│  Or use Biometrics →    │
│                         │
└─────────────────────────┘
```

---

### SCREEN 06 — Account Setup (First Launch)

**File**: `add_account_screen.dart`
**Route**: `/accounts/add`

**Step 1 — Choose Connection Method**
```
┌─────────────────────────────────────┐
│  ← Connect Your Account            │
│                                     │
│  How would you like to connect?     │
│                                     │
│  ┌─────────────────────────────────┐│
│  │  🔗  Account Aggregator (AA)    ││  ← Recommended badge
│  │      Instant, RBI-regulated     ││
│  │      Zero data storage at AA    ││
│  └─────────────────────────────────┘│
│                                     │
│  ┌─────────────────────────────────┐│
│  │  📱  SMS Auto-Detection         ││
│  │      Auto-reads bank SMSes      ││
│  │      Requires SMS permission    ││
│  └─────────────────────────────────┘│
│                                     │
│  ┌─────────────────────────────────┐│
│  │  📄  Upload Statement           ││
│  │      PDF, CSV, or photo         ││
│  │      AI parses your statements  ││
│  └─────────────────────────────────┘│
│                                     │
│  ┌─────────────────────────────────┐│
│  │  ✏️   Manual Entry              ││
│  │      Enter transactions yourself││
│  └─────────────────────────────────┘│
└─────────────────────────────────────┘
```

**Step 2 — Bank & Account Details**
```
┌────────────────────────────┐
│  ← Account Details         │
│                            │
│  Bank Name                 │
│  [🔍 Search or select...]  │  ← Searchable bank list (all Indian banks)
│                            │
│  Account Nickname          │
│  [e.g., HDFC Salary]       │
│                            │
│  Account Type              │
│  [Savings ▾]               │
│                            │
│  Account Category          │
│  ┌────────┐ ┌───────────┐  │
│  │ Income │ │Expenditure│  │  ← Toggle chips
│  └────────┘ └───────────┘  │
│  ┌────────┐ ┌───────────┐  │
│  │Savings │ │ Investment│  │
│  └────────┘ └───────────┘  │
│  ┌──────┐                  │
│  │ Loan │                  │
│  └──────┘                  │
│                            │
│  Color Tag   [■ ■ ■ ■ ■]  │  ← Color picker for card
│                            │
│      [Connect Account]     │
└────────────────────────────┘
```

---

### SCREEN 07 — AA Consent Flow

**File**: `aa_consent_flow_screen.dart`

```
┌─────────────────────────────┐
│  ← Account Aggregator       │
│                             │
│  🔐 Secure Data Access      │
│                             │
│  We're requesting consent   │
│  to access your bank data   │
│  via the RBI-regulated AA   │
│  framework (via Setu)       │
│                             │
│  What we'll access:         │
│  ✅ Account balance         │
│  ✅ Transaction history     │
│  ✅ Account statements      │
│  ❌ Credentials (never)     │
│                             │
│  Duration: 12 months        │
│  [Change ▾]                 │
│                             │
│  [Proceed to Bank App]      │  ← Opens Setu AA flow (WebView/deep link)
│                             │
│  [I prefer other methods]   │
└─────────────────────────────┘
```

---

### SCREEN 08 — Home Dashboard

**File**: `home_dashboard_screen.dart`
**Route**: `/home`
**Bottom Nav Tab**: 🏠 Home

```
┌─────────────────────────────────────┐
│  Good Morning, Sam 👋    [🔔] [👤]  │  ← Header with notification badge
│  March 2025                         │
│                                     │
│  ┌──────────────────────────────┐   │
│  │  Net Worth                   │   │  ← Hero KPI card (gradient background)
│  │  ₹4,85,000                   │   │
│  │  +₹15,200 (3.2%) ↑ this month│   │
│  └──────────────────────────────┘   │
│                                     │
│  Quick Stats   [Mar 2025 ▾]         │
│  ┌──────────┐  ┌──────────┐         │
│  │ Income   │  │ Expense  │         │  ← Two KPI cards side by side
│  │₹1,25,000 │  │₹78,300   │         │
│  │ ↑ 5.2%   │  │ ↓ 2.1%   │         │
│  └──────────┘  └──────────┘         │
│                                     │
│  💰 Savings Rate: 37.4%             │
│  ████████████████░░░░░░ 37.4%       │
│                                     │
│  My Accounts   [+ Add]              │
│  ┌──────────────────────────────┐   │
│  │ 🏦 HDFC Salary    ₹45,200    │   │  ← Horizontal scroll cards
│  │ 🏦 SBI Savings    ₹1,82,000  │   │
│  │ 💳 Axis Credit    ₹12,400 ↓  │   │
│  └──────────────────────────────┘   │
│                                     │
│  ⚡ Insights (3)                    │
│  ┌──────────────────────────────┐   │
│  │ 🍕 Food spend is 18% higher  │   │  ← Swipeable insight cards
│  │    than last month. Review?  │   │
│  │                     [→]      │   │
│  └──────────────────────────────┘   │
│                                     │
│  Recent Transactions                │
│  ┌──────────────────────────────┐   │
│  │ 🍕 Swiggy        -₹340  3h  │   │
│  │ 🏦 HDFC EMI    -₹8,500 1d   │   │
│  │ 💼 Salary    +₹1,25,000 2d  │   │
│  │ [View All →]                 │   │
│  └──────────────────────────────┘   │
│                                     │
│ [🏠Home] [📊Charts][💳Accounts][🧠AI][⚙️]│  ← Bottom Nav
└─────────────────────────────────────┘
```

---

### SCREEN 09 — Accounts List

**File**: `accounts_list_screen.dart`
**Route**: `/accounts`

```
┌─────────────────────────────────────┐
│  ← Accounts             [+ Add]    │
│                                     │
│  Total Balance   ₹6,20,000          │
│  5 accounts linked                  │
│                                     │
│  INCOME ACCOUNTS                    │
│  ┌──────────────────────────────┐   │
│  │ [HDFC Icon] HDFC Bank        │   │
│  │ Salary Account    ****4521   │   │
│  │ ₹45,200     🟢 SMS  Updated  │   │
│  │ [→ View]     [⚙️]  [🗑️]       │   │
│  └──────────────────────────────┘   │
│                                     │
│  SAVINGS ACCOUNTS                   │
│  ┌──────────────────────────────┐   │
│  │ [SBI Icon] SBI Bank          │   │
│  │ Savings Account   ****2891   │   │
│  │ ₹1,82,000  🔗 AA   Updated  │   │
│  └──────────────────────────────┘   │
│                                     │
│  LOAN ACCOUNTS                      │
│  ┌──────────────────────────────┐   │
│  │ [ICICI Icon] ICICI Bank      │   │
│  │ Home Loan         ****6634   │   │
│  │ Outstanding: ₹24,80,000      │   │
│  │ EMI: ₹18,500 | Due: 5th      │   │
│  └──────────────────────────────┘   │
│                                     │
│         [+ Link New Account]        │
└─────────────────────────────────────┘
```

---

### SCREEN 10 — Cash Flow Dashboard

**File**: `cashflow_dashboard_screen.dart`
**Route**: `/dashboard/cashflow`

```
┌─────────────────────────────────────┐
│  ← Cash Flow            [Mar 2025▾] │
│                                     │
│  ┌──────────────────────────────┐   │
│  │  Income vs Expense           │   │  ← Grouped bar chart (4 months)
│  │  ████  ██                    │   │
│  │  ████  ████                  │   │
│  │  ████  ████  ██              │   │
│  │  ████  ████  ████  ██        │   │
│  │  Dec   Jan   Feb   Mar       │   │
│  │  ■ Income  ■ Expense         │   │
│  └──────────────────────────────┘   │
│                                     │
│  This Month                         │
│  ┌──────────┐  ┌────────────────┐   │
│  │ Income   │  │ Expense        │   │
│  │₹1,25,000 │  │₹78,300         │   │
│  └──────────┘  └────────────────┘   │
│                                     │
│  Net Cash Flow:  +₹46,700           │
│  vs Last Month:  +₹2,100 (4.7% ↑)  │
│                                     │
│  Cash Flow by Account               │
│  ┌──────────────────────────────┐   │
│  │ HDFC Salary  In: ₹1,25,000  │   │
│  │              Out: ₹43,200   │   │
│  │              Net: +₹81,800  │   │
│  ├──────────────────────────────┤   │
│  │ Axis Credit  In: ₹0          │   │
│  │              Out: ₹35,100   │   │
│  │              Net: -₹35,100   │   │
│  └──────────────────────────────┘   │
│                                     │
│  📌 Insight: Your net cash flow     │
│  improved by 4.7% from Feb.         │
│  Reduced dining spend was key.      │
└─────────────────────────────────────┘
```

---

### SCREEN 11 — Spending Analysis Dashboard

**File**: `spending_dashboard_screen.dart`
**Route**: `/dashboard/spending`

```
┌─────────────────────────────────────┐
│  ← Spending             [Mar 2025▾] │
│                                     │
│  Total Spent:  ₹78,300              │
│  Budget:       ₹85,000              │
│  Remaining:    ₹6,700               │
│  ██████████████████░░░  92% used   │
│                                     │
│  By Category (Donut Chart)          │
│  ┌──────────────────────────────┐   │
│  │          🍕 28%              │   │
│  │      🚗  ●     💊           │   │
│  │         ●●                   │   │
│  │    🏠          🛍️            │   │
│  │      💡    🎬               │   │
│  └──────────────────────────────┘   │
│  🍕 Food ₹21,924  28%               │
│  🏠 Rent ₹18,000  23%               │
│  🚗 Transport ₹9,396  12%           │
│                                     │
│  Week-over-Week Heatmap             │
│  ┌──────────────────────────────┐   │
│  │  W1  W2  W3  W4              │   │  ← Color intensity = spend level
│  │  🟡  🟢  🔴  🟡              │   │
│  │ ₹18k ₹14k ₹28k ₹18k          │   │
│  └──────────────────────────────┘   │
│                                     │
│  [Week 3 was 40% higher — tap to   │
│   see what drove it]                │
│                                     │
│  Merchant Breakdown    [See All]    │
│  Swiggy      ₹4,200  (12 orders)   │
│  Petrol Bunk ₹3,800  (4 fills)     │
│  D-Mart      ₹6,400  (3 trips)     │
└─────────────────────────────────────┘
```

---

### SCREEN 12 — Savings & Net Worth Dashboard

**File**: `savings_dashboard_screen.dart`

```
┌─────────────────────────────────────┐
│  ← Savings & Net Worth  [Mar 2025▾] │
│                                     │
│  Net Worth Trend (12M line chart)   │
│  ┌──────────────────────────────┐   │
│  │    ╭────────────────────╮    │   │
│  │   ╱                      ╲   │   │
│  │  ╱                        ╰──│   │
│  │ Apr              Mar 25       │   │
│  └──────────────────────────────┘   │
│                                     │
│  ┌──────────┐  ┌──────────────────┐ │
│  │ Assets   │  │ Liabilities      │ │
│  │₹6,20,000 │  │₹1,35,000         │ │
│  └──────────┘  └──────────────────┘ │
│                                     │
│  Savings Rate History               │
│  Mar 37.4% ████████████████░░░░    │
│  Feb 34.1% ██████████████░░░░░░    │
│  Jan 29.8% ████████████░░░░░░░░    │
│                                     │
│  Savings Breakdown                  │
│  SBI Savings    ₹1,82,000  29.4%   │
│  FD - HDFC      ₹2,10,000  33.9%   │
│  Liquid Fund    ₹95,000    15.3%   │
│                                     │
│  📌 At current savings rate of     │
│  37.4%, you'll accumulate ₹5.6L    │
│  in 12 months. Maintain it!        │
└─────────────────────────────────────┘
```

---

### SCREEN 13 — Loan Tracking Dashboard

**File**: `loan_dashboard_screen.dart`

```
┌─────────────────────────────────────┐
│  ← Loan Tracker                     │
│                                     │
│  Total Outstanding:  ₹24,80,000     │
│  Total EMI/Month:    ₹18,500        │
│  EMI as % of Income: 14.8%          │
│  ████░░░░░░░░░░░░░░░ Healthy        │
│                                     │
│  ICICI Home Loan                    │
│  ┌──────────────────────────────┐   │
│  │ Outstanding: ₹24,80,000      │   │
│  │ EMI: ₹18,500 | Due: 5th Mar  │   │
│  │ Tenure: 108 months remaining │   │
│  │ Interest Rate: 8.65% p.a.    │   │
│  │                              │   │
│  │ Repayment Progress:          │   │
│  │ ████░░░░░░░░░░░░░░░ 17%      │   │  ← 17% paid off
│  │                              │   │
│  │ Principal vs Interest Split  │   │
│  │ (Donut: 42% principal / 58%) │   │
│  │                              │   │
│  │ [View Amortization Table]    │   │
│  └──────────────────────────────┘   │
│                                     │
│  📌 At current rate, home loan     │
│  paid off by Feb 2034. Prepaying   │
│  ₹10,000/month saves ₹4.2L in     │
│  interest.                          │
└─────────────────────────────────────┘
```

---

### SCREEN 14 — Family Dashboard

**File**: `family_dashboard_screen.dart`

```
┌─────────────────────────────────────┐
│  ← Family View          [Mar 2025▾] │
│                                     │
│  Aadhavan Family                    │
│  2 members contributing             │
│                                     │
│  Combined Overview                  │
│  ┌──────────┐  ┌────────────────┐   │
│  │ Combined │  │ Combined       │   │
│  │ Income   │  │ Expense        │   │
│  │₹2,50,000 │  │₹1,45,200       │   │
│  └──────────┘  └────────────────┘   │
│                                     │
│  Sam (You)                          │
│  ┌──────────────────────────────┐   │
│  │ 🏦 HDFC ****4521 [Salary]   │   │  ← Account row, masked
│  │ 🏦 SBI ****2891 [Savings]   │   │
│  │ Income: ₹1,25,000            │   │
│  │ Expense: ₹78,300             │   │
│  │ ████████████████░░░ 62.6%   │   │
│  └──────────────────────────────┘   │
│                                     │
│  Priya                              │
│  ┌──────────────────────────────┐   │
│  │ 🏦 Axis ****3318 [Salary]   │   │  ← Masked for privacy
│  │ 💳 HDFC ****7812 [Credit]   │   │
│  │ Income: ₹1,25,000            │   │
│  │ Expense: ₹66,900             │   │
│  │ ████████████░░░░░░ 53.5%   │   │
│  └──────────────────────────────┘   │
│                                     │
│  Combined Spending by Category      │
│  (Shared donut chart)               │
│  🏠 Rent: ₹35,000 (24.1%)          │
│  🍕 Food: ₹28,400 (19.6%)          │
└─────────────────────────────────────┘
```

---

### SCREEN 15 — Transaction List

**File**: `transactions_list_screen.dart`
**Route**: `/transactions`

```
┌─────────────────────────────────────┐
│  ← Transactions         [🔍] [⚗️]  │  ← Filter icon
│                                     │
│  Mar 2025 · 47 transactions         │
│  Net: +₹46,700                      │
│                                     │
│  [All] [Debit] [Credit] [Review ⚠️] │  ← Filter chips
│                                     │
│  Today, 28 Mar                      │
│  ┌──────────────────────────────┐   │
│  │ 🍕 Swiggy          -₹340    │   │
│  │  Food · Restaurant  10:23am  │   │
│  │  HDFC ****4521               │   │
│  └──────────────────────────────┘   │
│                                     │
│  Yesterday, 27 Mar                  │
│  ┌──────────────────────────────┐   │
│  │ ⚠️ UPI/93XXXXXXX   -₹2,500  │   │  ← Needs review (orange border)
│  │  Uncategorized    Yesterday  │   │
│  │  [Tap to categorize →]       │   │
│  └──────────────────────────────┘   │
│  ┌──────────────────────────────┐   │
│  │ 🔄 Self Transfer  -₹20,000   │   │  ← Self-transfer (grey + arrows)
│  │  HDFC → SBI      Yesterday   │   │
│  │  Not counted in expenses     │   │
│  └──────────────────────────────┘   │
│                                     │
│  25 Mar                             │
│  ┌──────────────────────────────┐   │
│  │ 💼 Salary       +₹1,25,000  │   │  ← Green credit
│  │  Income · Salary  25 Mar     │   │
│  └──────────────────────────────┘   │
│                                     │
└─────────────────────────────────────┘
```

---

### SCREEN 16 — Natural Language Query

**File**: `natural_query_screen.dart`
**Route**: `/query`
**Bottom Nav Tab**: 🧠 AI

```
┌─────────────────────────────────────┐
│  ← Ask FinTrack                     │
│                                     │
│  💬 What would you like to know?    │
│                                     │
│  Try asking:                        │
│  ┌──────────────────┐ ┌──────────┐  │
│  │ Week 3 spending  │ │ Top spend│  │  ← Suggested chips
│  │ in March         │ │ this month│  │
│  └──────────────────┘ └──────────┘  │
│  ┌──────────────────┐               │
│  │ Compare Feb vs   │               │
│  │ March food spend │               │
│  └──────────────────┘               │
│                                     │
│  ┌──────────────────────────────┐   │
│  │ 🔍 Ask anything about your   │   │
│  │    money...                  │   │  ← Text input
│  └──────────────────────────────┘   │
│                                     │
│  ─────── Recent queries ────────    │
│                                     │
│  Q: Week 3 in March spend?          │
│  ─────────────────────────────      │
│  Week 3 (Mar 15–21): ₹28,400        │
│  ⚡ 40% higher than other weeks    │
│  Top: Groceries ₹6,400, Dining ₹8.2k│
│  [See full breakdown →]             │
│                                     │
└─────────────────────────────────────┘
```

---

### SCREEN 17 — Budget Manager

**File**: `budgets_screen.dart`
**Route**: `/budgets`

```
┌─────────────────────────────────────┐
│  ← Budgets             [+ New]     │
│                                     │
│  March 2025 Budget                  │
│  ₹78,300 / ₹85,000 spent · 5 days left│
│  ████████████████████░░░  92%      │
│                                     │
│  By Category:                       │
│  ┌──────────────────────────────┐   │
│  │ 🍕 Food        ₹18k/₹20k    │   │
│  │ ████████████████████░░  90% │   │  ← Color: orange (>80%)
│  ├──────────────────────────────┤   │
│  │ 🏠 Rent        ₹18k/₹18k    │   │
│  │ ████████████████████████ 100%│   │  ← Color: red (100%)
│  ├──────────────────────────────┤   │
│  │ 🚗 Transport   ₹6.2k/₹10k   │   │
│  │ ████████████░░░░░░░░░░  62% │   │  ← Color: green (<80%)
│  ├──────────────────────────────┤   │
│  │ 💊 Health      ₹800/₹5k     │   │
│  │ ████░░░░░░░░░░░░░░░░░░  16% │   │
│  └──────────────────────────────┘   │
│                                     │
│  📌 You're at 92% of budget with   │
│  5 days left. Avoid discretionary  │
│  spend to stay under.              │
└─────────────────────────────────────┘
```

---

### SCREEN 18 — Insights Screen

**File**: `insights_screen.dart`
**Route**: `/insights`

```
┌─────────────────────────────────────┐
│  ← Insights                         │
│                                     │
│  [All] [⚠️ Risks] [💡 Tips] [📈 Trends]│
│                                     │
│  ┌──────────────────────────────┐   │
│  │ ⚠️ Risk                      │   │
│  │ Budget nearly exhausted      │   │
│  │ You've used 92% of your      │   │
│  │ March budget with 5 days     │   │
│  │ left. Remaining: ₹6,700      │   │
│  │                   [Review →] │   │
│  └──────────────────────────────┘   │
│                                     │
│  ┌──────────────────────────────┐   │
│  │ 💡 Saving Tip                │   │
│  │ Swiggy orders up 42%        │   │
│  │ You've ordered food delivery │   │
│  │ 12 times this month (₹4,200) │   │
│  │ vs 8 times last month.       │   │
│  │ Cooking 3 days/week saves    │   │
│  │ ~₹1,200/month.              │   │
│  │                   [Got it]   │   │
│  └──────────────────────────────┘   │
│                                     │
│  ┌──────────────────────────────┐   │
│  │ 📈 Trend                     │   │
│  │ Savings rate improving!      │   │
│  │ 29% → 34% → 37% over 3      │   │
│  │ months. You're on track for  │   │
│  │ 40%+ by May if you maintain. │   │
│  └──────────────────────────────┘   │
└─────────────────────────────────────┘
```

---

### SCREEN 19 — Notifications & Thresholds

**File**: `threshold_settings_screen.dart`

```
┌─────────────────────────────────────┐
│  ← Alert Settings       [+ Add]    │
│                                     │
│  ACTIVE ALERTS                      │
│  ┌──────────────────────────────┐   │
│  │ 💳 Daily Spend               │   │
│  │ All accounts combined        │   │
│  │ ⚠️ Warn at:    ₹3,000        │   │
│  │ 🔴 Alert at:   ₹5,000        │   │
│  │                  [Edit] [🗑️] │   │
│  └──────────────────────────────┘   │
│                                     │
│  ┌──────────────────────────────┐   │
│  │ 🏦 Balance Low               │   │
│  │ SBI Savings Account          │   │
│  │ ⚠️ Warn at:    ₹20,000       │   │
│  │ 🔴 Alert at:   ₹10,000       │   │
│  └──────────────────────────────┘   │
│                                     │
│  ┌──────────────────────────────┐   │
│  │ 🍕 Category Limit            │   │
│  │ Food & Dining (monthly)      │   │
│  │ ⚠️ Warn at:    ₹15,000       │   │
│  │ 🔴 Alert at:   ₹20,000       │   │
│  └──────────────────────────────┘   │
│                                     │
│  RECENT NOTIFICATIONS               │
│  🔴 Daily spend hit ₹5,000 limit   │
│      Today, 11:45 AM               │
│  ⚠️ Food budget at 90%             │
│      Yesterday, 7:30 PM            │
└─────────────────────────────────────┘
```

---

## 9. Feature Specification (Deep Dive)

### 9.1 SMS Parsing Engine

**Backend**: `services/sms_parser/`

**Supported SMS Formats**: All major Indian banks (HDFC, SBI, ICICI, Axis, Kotak, Yes, PNB, BOI, Canara, UCO, Federal, IDFC, AU, IndusInd, Standard Chartered)

**Parsing Pipeline**:
```
Raw SMS → Sender Filter (is bank SMS?) → Regex Pattern Match →
Field Extraction → Amount / Type / Balance / Merchant / Reference →
Category Inference (keyword matching) → Transaction Record →
LLM Enrichment (if confidence < 0.85) → Final Transaction
```

**Key Regex Patterns** (sample):
```python
# HDFC pattern
r"Rs\.?\s*([\d,]+\.?\d*)\s+(?:debited|credited).*?(?:at|to|from)\s+(.+?)(?:\s+on|\.|$)"

# UPI pattern  
r"(?:UPI|IMPS|NEFT|RTGS).*?(?:Rs|INR|₹)\.?\s*([\d,]+).*?(?:to|from)\s+(.+?)(?:\s|\.)"
```

**Unknown Merchant Handling**:
- Mark transaction as `needs_review: true`
- Trigger "Where was this spent?" push notification within 2 hours
- Show in "Needs Review" queue on home screen
- Allow user to tag and save new merchant for future recognition

### 9.2 Statement Parsing Pipeline

**File**: `services/statement_parser/`

**Supported Formats**:
1. **PDF** → pdfplumber → tabular extraction → regex fallback → LLM extraction
2. **CSV/XLSX** → pandas → column mapping → normalization
3. **Image** → AWS Textract (OCR) → text extraction → same as PDF

**Bank Template Detection**:
```python
BANK_TEMPLATES = {
    "HDFC": {"header_keywords": ["HDFC BANK", "Statement of Account"], "date_col": "Date", ...},
    "SBI": {...},
    "ICICI": {...},
    "AXIS": {...},
    # ... 30+ templates
    "UNKNOWN": "llm_extract"  # LLM fallback for unrecognized banks
}
```

**LLM Extraction Prompt** (for unknown formats):
```
Given the following bank statement text, extract all transactions 
as JSON with fields: date, description, amount, type (debit/credit), 
balance. Return only valid JSON array.
Text: {statement_text}
```

### 9.3 Transaction Auto-Categorization

**Category Taxonomy** (120+ categories):

```
Income/
  salary, freelance, rental, dividend, interest, refund, gift, other

Housing/
  rent, maintenance, utilities.electricity, utilities.water,
  utilities.gas, utilities.internet, utilities.cable, repairs

Food/
  grocery, restaurant, coffee_shop, fast_food, food_delivery,
  bakery, juice_shop, food_subscription

Transport/
  fuel, cab_ola, cab_uber, auto_rickshaw, bus, metro, train_ticket,
  flight, parking, vehicle_emi, vehicle_insurance, vehicle_service

Health/
  pharmacy, doctor_consultation, hospital, lab_test,
  health_insurance, gym, wellness

Education/
  school_fee, college_fee, online_course, books, stationery

Shopping/
  clothing, electronics, appliances, accessories, furniture,
  supermarket, online_amazon, online_flipkart, online_meesho

Entertainment/
  movies, ott_netflix, ott_amazon, ott_hotstar, concerts,
  games, sports, events

Finance/
  loan_emi, credit_card_payment, insurance_life, insurance_vehicle,
  insurance_health, mutual_fund, stock_purchase, fd_investment,
  sip, tax_payment

Travel/
  hotel, resort, travel_package, visa, forex

Personal/
  salon_haircut, spa, tailor, laundry, donation, religious,
  gifts_given, miscellaneous
```

**Categorization Algorithm**:
1. Merchant name exact match (from saved merchant DB)
2. Keyword matching (description vs category keywords)
3. ML model prediction (trained on anonymized Indian transaction data)
4. LLM fallback (Claude Haiku for ambiguous cases)
5. Mark as `miscellaneous` if all fail

### 9.4 Self-Transfer Detection

**Logic**:
```python
def detect_self_transfer(transaction: Transaction, user_accounts: List[Account]) -> bool:
    # Check if transaction amount + timing matches another account's credit/debit
    # within ±2 hours and ±0.5% amount tolerance
    for account in user_accounts:
        if account.id == transaction.account_id:
            continue
        counterpart = find_matching_counterpart(
            amount=transaction.amount,
            date=transaction.transaction_date,
            account=account,
            tolerance_hours=2,
            tolerance_pct=0.005
        )
        if counterpart:
            mark_as_self_transfer(transaction, counterpart)
            return True
    return False
```

Self-transfers are:
- Shown with a special ↔️ icon
- Tagged "Inter-account Transfer"
- **Excluded from income and expense totals** (to avoid double-counting)
- Shown in a separate "Self Transfers" section

---

## 10. Dashboard Design System

### 10.1 Six Core Dashboards

| Dashboard | Purpose | Key KPIs |
|---|---|---|
| **Home Overview** | Single-view financial health | Net Worth, Cash Flow, Savings Rate, Quick Account Balances |
| **Cash Flow** | Income vs Expense trends | Monthly I&E bars, Net Flow, Account-level breakdown |
| **Spending Analysis** | Where money goes | Category donut, Week heatmap, Merchant ranking, Budget vs Actual |
| **Savings & Net Worth** | Wealth building tracker | Net Worth trend, Savings rate history, Asset allocation |
| **Loan Tracker** | Debt management | Outstanding, EMI schedule, Amortization, Interest saved via prepayment |
| **Family View** | Shared family dashboard | Combined KPIs, per-member breakdown (masked), joint category spending |

### 10.2 KPI Reference (Complete)

#### Overview KPIs
- Net Worth (Total Assets - Liabilities)
- Monthly Cash Flow (Income - Expenses)
- Savings Rate %
- Spend vs Budget %
- Insights count (new, unread)
- Needs Review count
- Threshold alerts triggered

#### Cash Flow KPIs
- Total Income (current period)
- Total Expenses (current period)
- Net Flow
- Income MoM growth %
- Expense MoM change %
- Recurring vs One-time expense split
- Average daily spend
- Highest single-day spend
- Income source breakdown (salary vs other)

#### Spending KPIs
- Top 5 categories by amount
- Category vs Budget % utilization
- Week-over-week heatmap
- Top 10 merchants by spend
- Avg transaction size
- Number of transactions
- Discretionary vs Essential split
- Dining frequency + average ticket
- Subscriptions total (identified recurring)

#### Savings KPIs
- Net Worth (total, trend)
- Liquid savings (sum of savings accounts)
- FD / Investment value
- Savings rate (%) — last 12 months sparkline
- Projected corpus (at current rate, 1/3/5 years)
- Emergency fund coverage (months of expenses)

#### Loan KPIs
- Total outstanding
- Monthly EMI total
- EMI as % of monthly income (debt burden ratio)
- Loans by type (home, vehicle, personal)
- Per-loan: outstanding, EMI, tenure remaining, interest rate
- Interest paid YTD
- Prepayment savings calculator
- Amortization schedule

#### Family KPIs
- Combined income, expense, net
- Per-member income contribution %
- Per-member expense %
- Shared vs individual expenses
- Family savings rate
- Family budget utilization

### 10.3 Custom Widget Builder

Users can:
1. Pick widget type (KPI card, bar chart, line chart, donut, list)
2. Choose data source (category, account, period)
3. Set comparison period (vs last month, vs last year)
4. Arrange on a custom dashboard grid
5. Share custom dashboard with family members

---

## 11. AI/LLM Intelligence Layer

### 11.1 Architecture

```
Insight Generation Pipeline:
  Celery Scheduled Task (nightly 2 AM IST)
  → Load user's last 30 days transactions
  → Run algorithmic checks (anomaly detection, budget status, trends)
  → For complex patterns: call Claude Haiku (Bedrock) with structured prompt
  → Store insights in DB with expiry
  → Send push notification if severity = warning/critical
```

### 11.2 Algorithmic Insights (Fast, No LLM needed)
- Spending category > 20% above prior month average → Anomaly alert
- Budget category > 80% utilized → Warning
- Budget category = 100% → Critical
- Net cash flow negative for 2+ months → Risk alert
- Recurring payment missing (expected but not found) → Reminder
- Large single transaction (>2x average transaction amount) → Flagged
- Self-transfer detected → Informational
- EMI due in 3 days → Reminder
- Savings rate declining 3 consecutive months → Risk

### 11.3 LLM-Powered Insights (Claude Haiku via Bedrock)

**Personalized Suggestions Prompt**:
```
You are a personal finance advisor for an Indian user. 
Based on their transaction data summary below, generate 2-3 specific, 
actionable insights. Be concise, warm, and practical.

User summary:
- Monthly income: ₹{income}
- Monthly expense: ₹{expense}
- Savings rate: {savings_rate}%
- Top 3 spending categories: {categories}
- Budget status: {budget_status}
- Trend vs last month: {trend}

Generate insights as JSON array:
[{"type": "tip|risk|trend", "title": "...", "body": "...", "action_label": "..."}]
```

### 11.4 Natural Language Query Engine

**Flow**:
```
User Input: "What did I spend on food in week 3 of March?"
    ↓
Claude Haiku extracts: {
  "category": "food",
  "period": {"week": 3, "month": 3, "year": 2025}
}
    ↓
FastAPI executes SQL query with extracted filters
    ↓  
Returns results + algorithmically computes:
  - vs other weeks of same month
  - vs same week last month
    ↓
Claude Haiku generates 1-sentence insight for context
    ↓
Displayed in conversational UI with data table
```

---

## 12. Notification Engine Design

### 12.1 Notification Types & Triggers

| Type | Trigger | Level | Channel |
|---|---|---|---|
| Threshold Warning | Spend reaches 80% of set limit | Warning 🟡 | Push + In-app |
| Threshold Critical | Spend reaches 100% of limit | Critical 🔴 | Push + In-app + Summary |
| Unknown Transaction | Transaction with no category | Info ℹ️ | Push (2hr delay) |
| Low Balance | Account balance below threshold | Warning 🟡 | Push + In-app |
| EMI Due | 3 days before loan EMI | Reminder 🔔 | Push |
| Budget Exhausted | Monthly budget 100% used | Critical 🔴 | Push |
| Insight Ready | New AI insight generated | Info ℹ️ | In-app badge |
| Recurring Missed | Expected recurring txn not found | Warning 🟡 | Push |
| Large Transaction | Single txn > 2x average | Info ℹ️ | Push |
| Weekly Summary | Every Sunday 9 AM | Summary 📊 | Push |
| Monthly Report | 1st of every month | Report 📅 | Push + Email |

### 12.2 Notification Message Format

**Threshold Warning (80%)**:
```
🟡 Spending Alert - Food & Dining
You've used ₹16,000 of your ₹20,000 food budget this month (80%).
₹4,000 remaining for 8 more days.
[View Breakdown]
```

**Threshold Critical (100%)**:
```
🔴 Budget Limit Reached - Food & Dining
You've hit your ₹20,000 food budget for March.
Any additional food spending goes over budget.
This month so far: ₹20,400 (102%)
[Adjust Budget] [View Transactions]
```

**Unknown Transaction**:
```
❓ Unrecognized transaction
₹2,500 debit from HDFC ****4521 at 10:32 AM.
Merchant: "UPI/98XXXXXX2341"
Where was this spent? Tap to categorize.
[Categorize Now]
```

---

## 13. Account Aggregator (AA) Integration

### 13.1 AA Framework Overview

The AA (Account Aggregator) framework by RBI allows users to share financial data securely with consent. FinTrack integrates via **Setu AA API** (primary) with **Sahamati** as backup.

**Key Entities**:
- **FIP** (Financial Information Provider) = Banks (HDFC, SBI, etc.)
- **FIU** (Financial Information User) = FinTrack
- **AA** (Account Aggregator) = Setu / OneMoney / FinVu

### 13.2 Integration Flow

```
1. User selects "Connect via Account Aggregator"
2. FinTrack backend calls: POST /setu/aa/consent/create
   Body: { purpose, frequency, fetchType, dateRange, fiTypes }
3. Setu returns: { consentId, consentUrl }
4. Flutter opens consentUrl in WebView / redirects to AA app
5. User selects their bank, authenticates, approves consent
6. Setu sends webhook to FinTrack backend: consent_approved
7. Backend creates AA-linked account record with consent_id
8. Background job triggers: POST /setu/aa/data/fetch
9. Setu returns encrypted financial data (FI data)
10. Backend decrypts, parses transactions, stores in DB
11. User sees populated account with full transaction history
```

### 13.3 Consent Parameters

```python
CONSENT_PARAMS = {
    "consentTypes": ["ACCOUNT_DETAILS", "TRANSACTIONS"],
    "fetchType": "PERIODIC",
    "frequency": {"unit": "DAY", "value": 1},
    "dataFilter": [{"type": "TRANSACTIONTYPE", "operator": ">=", "value": "CREDIT"}],
    "fiTypes": ["DEPOSIT", "TERM_DEPOSIT", "RECURRING_DEPOSIT", "MUTUAL_FUNDS"],
    "purpose": {
        "code": "13",  // Wealth management
        "text": "Personal Finance Management via FinTrack"
    },
    "dataLife": {"unit": "MONTH", "value": 12},
    "consentExpiry": "+12 months"
}
```

### 13.4 Consent Revocation Handling

When a user removes an AA-linked account:
1. Backend calls: `DELETE /setu/aa/consent/{consentId}`
2. Account marked `is_active: false`, `deleted_at: now()`
3. Historical transactions retained (user data, not AA data)
4. User notified with option to re-link
5. Dashboard recalculates excluding this account

---

## 14. Development Phases & Roadmap

### Phase 0 — Foundation (Week 1–2)
**Goal**: Project setup, CI/CD, design system, auth

**Backend Tasks**:
- [ ] FastAPI project scaffold with folder structure
- [ ] PostgreSQL setup (local Docker + Alembic migrations)
- [ ] Redis setup (local Docker)
- [ ] Firebase Admin SDK integration
- [ ] JWT auth middleware (Google SSO + phone)
- [ ] `/api/v1/auth/*` endpoints
- [ ] `/api/v1/users/me` endpoint
- [ ] Logging, error handling middleware
- [ ] Docker Compose for full local dev environment
- [ ] GitHub Actions CI (lint + test)

**Flutter Tasks**:
- [ ] Flutter project scaffold (`fintrack_app`)
- [ ] GoRouter setup with auth guards
- [ ] Riverpod dependency injection
- [ ] FinTrack Design System (colors, typography, spacing)
- [ ] Shared widgets: FTButton, FTTextField, FTBottomSheet
- [ ] Firebase SDK integration (Auth + Analytics + FCM)
- [ ] Dio HTTP client with auth interceptor
- [ ] Secure storage service
- [ ] Hive local cache setup

**Screens Implemented**:
- Splash Screen (SCREEN 01)
- Onboarding (SCREEN 02)
- Login Screen (SCREEN 03)
- OTP Screen (SCREEN 04)
- PIN Setup (SCREEN 05)

**Testing**:
- [ ] Unit test: JWT generation/validation
- [ ] Unit test: Phone OTP flow
- [ ] Integration test: Google SSO → JWT → /users/me
- [ ] Widget test: Login screen renders correctly
- [ ] End-to-end: Full auth flow on emulator

**Sign-off Criteria**:
- User can log in via Google and Phone OTP
- JWT refresh works correctly
- App PIN protects app
- All auth tests pass

---

### Phase 1 — Account Management (Week 3–4)
**Goal**: Account CRUD, connection methods, manual entry

**Backend Tasks**:
- [ ] `/api/v1/accounts/*` CRUD endpoints
- [ ] Account model + Alembic migration
- [ ] Bank list seed data (all Indian banks + logos)
- [ ] Statement upload endpoint (S3 integration)
- [ ] Basic SMS submission endpoint
- [ ] Account balance aggregation endpoint

**Flutter Tasks**:
- [ ] Bottom navigation bar (5 tabs)
- [ ] Accounts List Screen (SCREEN 09)
- [ ] Add Account Screen (SCREEN 06) — full stepper UI
- [ ] Account Detail Screen
- [ ] Statement Upload Screen (camera + file picker)
- [ ] Account card widget with color tags

**Testing**:
- [ ] Unit test: Account CRUD API
- [ ] Unit test: Account category validation
- [ ] Widget test: Account card renders correctly
- [ ] Integration test: Create account → appears in list
- [ ] End-to-end: Add HDFC savings account manually on emulator

**Sign-off Criteria**:
- User can add, edit, categorize, and remove accounts
- Account list shows correct balance + category grouping
- Statement upload API accepts PDF + image

---

### Phase 2 — Transaction Core (Week 5–6)
**Goal**: SMS parsing, manual transactions, categorization

**Backend Tasks**:
- [ ] SMS parsing service (all major Indian banks)
- [ ] Transaction CRUD endpoints
- [ ] Auto-categorization engine (keyword + rule-based)
- [ ] Self-transfer detection algorithm
- [ ] Category seed data (120+ categories)
- [ ] Statement PDF parser (pdfplumber)
- [ ] Needs-review transaction queue

**Flutter Tasks**:
- [ ] Transaction List Screen (SCREEN 15)
- [ ] Transaction Detail Screen
- [ ] Add Transaction Screen (manual)
- [ ] Category Picker widget (searchable, grouped)
- [ ] Needs Review Screen (with categorize flow)
- [ ] SMS permission request flow
- [ ] Background SMS reader (workmanager)
- [ ] Transaction filter + search

**Testing**:
- [ ] Unit test: SMS parser — 50 SMS samples from 10 banks
- [ ] Unit test: Auto-categorization accuracy (>85% target)
- [ ] Unit test: Self-transfer detection
- [ ] Integration test: SMS → parsed transaction in DB
- [ ] Widget test: Transaction tile renders all states
- [ ] End-to-end: Submit SMS → see parsed transaction on emulator

**Sign-off Criteria**:
- SMS from HDFC, SBI, ICICI, Axis, Kotak correctly parsed
- Self-transfers detected and excluded from totals
- Needs-review items appear with notification
- Categorization accuracy >85% on test dataset

---

### Phase 3 — Home Dashboard (Week 7–8)
**Goal**: Core dashboard, KPI cards, charts

**Backend Tasks**:
- [ ] Dashboard overview endpoint
- [ ] Cash flow endpoint (period-based aggregation)
- [ ] Spending by category endpoint
- [ ] Spending trend endpoint (MoM)
- [ ] Net worth calculation endpoint
- [ ] Dashboard caching layer (Redis, 15-min TTL)

**Flutter Tasks**:
- [ ] Home Dashboard Screen (SCREEN 08) — full implementation
- [ ] KPI Card widget (with count-up animation)
- [ ] Trend bar chart widget (fl_chart)
- [ ] Donut chart widget (fl_chart)
- [ ] Account balance horizontal scroll
- [ ] Period selector widget (day/week/month/year/custom)
- [ ] Insight banner widget (swipeable)
- [ ] Shimmer loading states for all dashboard components

**Testing**:
- [ ] Unit test: KPI calculation accuracy (income, expense, net worth)
- [ ] Unit test: Period filtering (week 3 of March)
- [ ] Performance test: Dashboard endpoint < 500ms with 1000 transactions
- [ ] Widget test: KPI card count-up animation
- [ ] End-to-end: Complete dashboard renders on emulator with test data

**Sign-off Criteria**:
- All 7 KPIs visible on home dashboard
- Charts render correctly with real transaction data
- Period selector works (switch to last month, see correct data)
- Loading skeleton shown during fetch, no layout shift after load

---

### Phase 4 — Full Dashboard Suite (Week 9–10)
**Goal**: All 6 dashboards implemented

**Backend Tasks**:
- [ ] Spending analysis endpoint (category breakdown, week heatmap)
- [ ] Savings/net worth endpoint (12-month trend)
- [ ] Loan tracking endpoint (amortization, EMI schedule)
- [ ] Family dashboard endpoint (combined KPIs)

**Flutter Tasks**:
- [ ] Cash Flow Dashboard (SCREEN 10)
- [ ] Spending Analysis Dashboard (SCREEN 11)
- [ ] Savings Dashboard (SCREEN 12)
- [ ] Loan Tracker Dashboard (SCREEN 13)
- [ ] Dashboard tab navigation (horizontal scroll tabs)

**Testing**:
- [ ] Unit test: Loan amortization calculation
- [ ] Unit test: Savings rate calculation
- [ ] Integration test: All dashboard endpoints return valid data
- [ ] End-to-end: Navigate all 6 dashboards on emulator

**Sign-off Criteria**:
- All 6 dashboards render correctly
- Loan amortization table is mathematically accurate
- Net worth trend chart shows 12-month history

---

### Phase 5 — Budget & Notifications (Week 11–12)
**Goal**: Budget management, 3-level threshold alerts, push notifications

**Backend Tasks**:
- [ ] Budget CRUD endpoints
- [ ] Budget vs actual calculation
- [ ] Notification threshold CRUD
- [ ] Push notification service (FCM)
- [ ] Celery task: real-time threshold monitoring
- [ ] Notification history endpoint
- [ ] Unknown transaction notification (2hr delay Celery task)

**Flutter Tasks**:
- [ ] Budget Screen (SCREEN 17)
- [ ] Create Budget Screen (multi-item budget builder)
- [ ] Budget Detail Screen (progress bars, actuals vs planned)
- [ ] Threshold Settings Screen (SCREEN 19)
- [ ] Notifications Screen
- [ ] FCM push notification handler + deep link routing
- [ ] In-app notification bell with badge count

**Testing**:
- [ ] Unit test: Budget vs actual calculation
- [ ] Unit test: Threshold trigger logic (warn/alert)
- [ ] Integration test: Spend > threshold → notification sent
- [ ] End-to-end: Create budget → add transactions → see budget deplete on emulator
- [ ] Push notification delivery test (FCM sandbox)

**Sign-off Criteria**:
- Budget progress bars update after each new transaction
- 80% warning and 100% critical notifications trigger correctly
- Unknown transaction prompt arrives within 2 hours
- Notification deep links navigate to correct screen

---

### Phase 6 — Account Aggregator Integration (Week 13–14)
**Goal**: Full AA flow with Setu, consent management

**Backend Tasks**:
- [ ] Setu AA API integration (sandbox environment)
- [ ] Consent creation, callback, revocation endpoints
- [ ] FI data decrypt + parse pipeline
- [ ] AA data refresh scheduler (daily Celery job)
- [ ] Consent expiry tracking + renewal reminders

**Flutter Tasks**:
- [ ] AA Consent Flow Screen (SCREEN 07)
- [ ] WebView for Setu consent UI
- [ ] AA account status indicators
- [ ] Consent management UI (view, revoke)
- [ ] AA refresh status + last-synced display

**Testing**:
- [ ] Integration test: Full AA consent flow (sandbox)
- [ ] Integration test: FI data fetch + parsing
- [ ] Integration test: Consent revocation + account deactivation
- [ ] End-to-end: Link bank via AA on emulator (sandbox)

**Sign-off Criteria**:
- AA consent flow completes end-to-end in sandbox
- Transactions sync from bank via AA correctly
- Revocation immediately deactivates account
- Consent expiry triggers renewal notification 30 days before

---

### Phase 7 — AI & Insights (Week 15–16)
**Goal**: LLM insights, natural language query

**Backend Tasks**:
- [ ] AWS Bedrock integration (Claude Haiku)
- [ ] Insight generation Celery task (nightly)
- [ ] Natural language query endpoint (LLM + SQL)
- [ ] Algorithmic insight rules (12 rules)
- [ ] Query history endpoint
- [ ] Insight CRUD endpoints

**Flutter Tasks**:
- [ ] Insights Screen (SCREEN 18)
- [ ] Insight Card widget (type-coded, dismissible)
- [ ] Natural Language Query Screen (SCREEN 16)
- [ ] Query suggestion chips
- [ ] Query result view (table + insight text)
- [ ] Risk meter widget (for monthly risk overview)

**Testing**:
- [ ] Unit test: Each of 12 algorithmic insight rules
- [ ] Integration test: LLM insight generation (mock Bedrock)
- [ ] Integration test: NL query → correct SQL filters
- [ ] End-to-end: Ask "food spend in week 3 of March" → correct result on emulator

**Sign-off Criteria**:
- AI generates at least 2 relevant insights per user per week
- NL query correctly handles: period filters, category filters, account filters
- Insights screen shows correct type/severity coding
- No hallucinated financial figures in LLM responses

---

### Phase 8 — Family Collaboration (Week 17–18)
**Goal**: Family groups, shared dashboards, privacy controls

**Backend Tasks**:
- [ ] Family group CRUD endpoints
- [ ] Invite code generation + joining
- [ ] Per-member sharing settings (full/summary/masked)
- [ ] Family dashboard combined data endpoint
- [ ] Family insight generation

**Flutter Tasks**:
- [ ] Family Setup Screen
- [ ] Family Invite Screen (shareable link + QR)
- [ ] Family Settings Screen (member list, share levels)
- [ ] Family Dashboard Screen (SCREEN 14)
- [ ] Member Card widget
- [ ] Shared account toggle controls

**Testing**:
- [ ] Integration test: Create group → invite → join → view combined dashboard
- [ ] Privacy test: Masked member data doesn't expose account numbers
- [ ] End-to-end: Two test accounts in family group on emulator

**Sign-off Criteria**:
- Family group setup works end-to-end
- Combined KPIs mathematically correct
- Privacy settings respected (masked vs full views)
- One member's transactions don't appear in other's individual view

---

### Phase 9 — Statement Parsing + OCR (Week 19–20)
**Goal**: Full PDF + image statement parsing, AWS Textract

**Backend Tasks**:
- [ ] AWS Textract integration
- [ ] Bank-specific PDF parsing templates (30 banks)
- [ ] LLM fallback for unknown statement formats
- [ ] Bulk import review flow
- [ ] Duplicate detection for statement imports

**Flutter Tasks**:
- [ ] Statement Upload Screen — full UI (drag, camera, file)
- [ ] Upload progress screen (parsing status)
- [ ] Parsed transactions review screen (bulk confirm/edit)
- [ ] Bank selector for statement type

**Testing**:
- [ ] Parse accuracy test: 100 real statement pages from 15 banks (>90% accuracy target)
- [ ] Duplicate detection test: upload same statement twice
- [ ] Integration test: S3 upload → Textract → parsed transactions

**Sign-off Criteria**:
- PDF statements from top 10 Indian banks parse correctly
- Duplicate transactions not created on re-upload
- LLM fallback handles at least 80% of unknown formats

---

### Phase 10 — Polish, Performance, Production (Week 21–24)
**Goal**: Performance optimization, production infra, launch readiness

**Tasks**:
- [ ] App performance profiling (Flutter DevTools)
- [ ] API response time optimization (all endpoints <300ms p95)
- [ ] Database query optimization (EXPLAIN ANALYZE all slow queries)
- [ ] Redis caching for all dashboard endpoints
- [ ] ECS Fargate deployment setup
- [ ] RDS PostgreSQL production instance
- [ ] CloudFront CDN for S3 assets
- [ ] GitHub Actions → ECR → ECS Blue/Green pipeline
- [ ] AWS Secrets Manager for all credentials
- [ ] Monitoring: CloudWatch dashboards + alarms
- [ ] Crashlytics + Firebase Performance Monitoring
- [ ] Full security audit (OWASP mobile checklist)
- [ ] Penetration testing (API)
- [ ] Play Store listing (screenshots, description, privacy policy)
- [ ] Beta testing group (TestFlight / Google Play internal track)
- [ ] Staged rollout plan (5% → 25% → 100%)

---

## 15. Testing Strategy & Sign-off Protocol

### 15.1 Testing Pyramid

```
                    ┌──────┐
                   /  E2E   \    5% (critical paths only)
                  /──────────\
                 /  Integration \  25% (API + service layer)
                /────────────────\
               /   Unit Tests     \ 70% (all business logic)
              └────────────────────┘
```

### 15.2 Backend Test Structure

```
tests/
├── unit/
│   ├── test_sms_parser.py           # 50+ SMS samples, all banks
│   ├── test_auto_categorizer.py      # 200+ transaction descriptions
│   ├── test_self_transfer.py         # Edge cases
│   ├── test_budget_calculator.py     # Budget vs actual math
│   ├── test_insight_rules.py         # All 12 algorithmic rules
│   ├── test_loan_amortization.py     # Math verification
│   └── test_auth.py
├── integration/
│   ├── test_auth_flow.py             # Full login → JWT → /me
│   ├── test_account_crud.py
│   ├── test_transaction_flow.py      # SMS → parse → store → dashboard
│   ├── test_budget_flow.py
│   ├── test_notification_triggers.py
│   └── test_aa_flow.py               # Mocked Setu responses
└── e2e/
    ├── test_user_journey_onboard.py
    ├── test_user_journey_daily_spend.py
    └── test_user_journey_family.py
```

### 15.3 Flutter Test Structure

```
test/
├── unit/
│   ├── currency_extension_test.dart
│   ├── date_extension_test.dart
│   └── validators_test.dart
├── widget/
│   ├── kpi_card_test.dart
│   ├── transaction_tile_test.dart
│   ├── donut_chart_test.dart
│   └── ft_button_test.dart
└── integration/
    ├── auth_flow_test.dart
    ├── account_flow_test.dart
    └── dashboard_render_test.dart
```

### 15.4 Phase Sign-off Checklist Template

For every phase, before moving to the next:

```
Phase [N] Sign-off Checklist:

□ All planned screens implemented and reviewed
□ All API endpoints tested via Postman
□ Unit test coverage >80% for new code
□ Integration tests pass in CI
□ No P0/P1 bugs in feature area
□ Performance: API endpoints <500ms on local, <300ms target
□ Emulator: full screen flow walkthrough completed without crashes
□ Edge cases handled (empty state, error state, offline state)
□ Loading/skeleton states implemented for all async data
□ Design system adherence verified (colors, typography, spacing)
□ Analytics events tracked for key user actions
□ Product Manager (self) sign-off on UX and functionality

Signed off: _____________ Date: _____________
```

---

## 16. File Structure & Codebase Map

### 16.1 Backend File Responsibilities

```
backend/
├── main.py                        → FastAPI app entry, middleware, router mount
├── config.py                      → Settings from env (pydantic-settings)
├── database.py                    → SQLAlchemy async engine + session
├── dependencies.py                → FastAPI dependency injection (auth, db)
│
├── models/                        → SQLAlchemy ORM models (one file per table)
│   ├── user.py
│   ├── account.py
│   ├── transaction.py
│   ├── category.py
│   ├── budget.py
│   ├── insight.py
│   ├── family.py
│   ├── notification.py
│   └── sms_raw.py
│
├── schemas/                       → Pydantic request/response schemas
│   ├── user.py
│   ├── account.py
│   ├── transaction.py
│   ├── dashboard.py
│   ├── budget.py
│   ├── insight.py
│   └── family.py
│
├── routers/                       → FastAPI route handlers
│   ├── auth.py
│   ├── users.py
│   ├── accounts.py
│   ├── transactions.py
│   ├── dashboard.py
│   ├── budgets.py
│   ├── insights.py
│   ├── query.py
│   ├── notifications.py
│   ├── family.py
│   ├── uploads.py
│   └── aa.py
│
├── services/                      → Business logic layer
│   ├── auth_service.py            → Firebase verify, JWT generation
│   ├── account_service.py         → Account management + balance aggregation
│   ├── transaction_service.py     → CRUD, filtering, pagination
│   ├── dashboard_service.py       → KPI calculations, aggregations
│   ├── budget_service.py          → Budget vs actual, progress
│   ├── insight_service.py         → Insight generation + storage
│   ├── notification_service.py    → FCM push, threshold checking
│   ├── family_service.py          → Family group management
│   ├── aa_service.py              → Setu AA API calls
│   │
│   ├── sms_parser/
│   │   ├── __init__.py
│   │   ├── parser.py              → Main SMS parsing orchestrator
│   │   ├── bank_patterns.py       → Bank-specific regex patterns
│   │   ├── amount_extractor.py    → Amount + currency extraction
│   │   └── merchant_extractor.py  → Merchant name extraction
│   │
│   ├── statement_parser/
│   │   ├── __init__.py
│   │   ├── pdf_parser.py          → pdfplumber-based extraction
│   │   ├── csv_parser.py          → CSV/XLSX parsing
│   │   ├── ocr_parser.py          → AWS Textract integration
│   │   ├── bank_templates.py      → Bank-specific column mappings
│   │   └── llm_extractor.py       → Claude fallback for unknown banks
│   │
│   ├── categorizer/
│   │   ├── __init__.py
│   │   ├── keyword_matcher.py     → Keyword-based category matching
│   │   ├── merchant_mapper.py     → Known merchant → category DB
│   │   └── llm_categorizer.py     → Claude for ambiguous transactions
│   │
│   └── intelligence/
│       ├── __init__.py
│       ├── algorithmic_insights.py → 12 rule-based insight generators
│       ├── llm_insights.py         → Claude Haiku insight generation
│       └── nl_query.py             → Natural language → SQL filter
│
├── tasks/                         → Celery background tasks
│   ├── celery_app.py              → Celery app configuration
│   ├── sms_processing.py          → Async SMS batch processing
│   ├── insight_generation.py      → Nightly insight job
│   ├── threshold_monitor.py       → Real-time threshold checking
│   ├── aa_data_refresh.py         → Daily AA data sync
│   └── notification_tasks.py      → Unknown txn notification delay
│
├── migrations/                    → Alembic DB migrations
│   └── versions/
│       ├── 001_initial_schema.py
│       ├── 002_add_family_tables.py
│       └── ...
│
├── seed/
│   ├── categories.py              → Seed 120+ categories
│   ├── bank_list.py               → All Indian banks + logos
│   └── merchant_keywords.py       → Known merchant → category mapping
│
└── tests/                         → All tests (structured above)
```

### 16.2 Application Flow (Request Lifecycle)

```
Flutter App makes HTTP request
    ↓ Dio adds Authorization header (JWT)
    ↓
FastAPI receives request
    ↓ AuthMiddleware validates JWT (Firebase Admin SDK)
    ↓ DatabaseMiddleware injects async session
    ↓
Router handler receives validated request
    ↓ Pydantic validates request body
    ↓
Service layer executes business logic
    ↓ Queries PostgreSQL via SQLAlchemy
    ↓ Reads/writes Redis cache
    ↓ May dispatch Celery tasks
    ↓
Returns Pydantic response model
    ↓ FastAPI serializes to JSON
    ↓
Flutter Dio receives response
    ↓ Riverpod provider updates state
    ↓ Widget rebuilds with new data
```

---

## 17. Deployment & Production Release Plan

### 17.1 Environments

| Environment | Purpose | URL | DB | Infra |
|---|---|---|---|---|
| Local | Development | localhost:8000 | Local Docker PG | Docker Compose |
| Dev | PR testing | api-dev.fintrack.app | RDS dev instance | ECS (1 task) |
| Staging | Pre-release testing | api-staging.fintrack.app | RDS staging | ECS (2 tasks) |
| Production | Live | api.fintrack.app | RDS prod (Multi-AZ) | ECS (4+ tasks, auto-scale) |

### 17.2 Production Infrastructure

```
Route 53 (DNS)
    ↓
CloudFront (CDN + WAF)
    ↓
Application Load Balancer
    ↓
ECS Fargate (FastAPI containers, 4 tasks, auto-scale 4→20)
    ↓               ↓                ↓
PostgreSQL RDS   Redis Elasticache   S3 (statements, assets)
(Multi-AZ)       (cluster mode)
```

### 17.3 Release Strategy

**Play Store Rollout**:
- Internal Testing (5 testers) → Phase 0–2
- Closed Beta (50 users, friends/family) → Phase 3–7
- Open Beta (500 users) → Phase 8–9
- Production Release 5% → 25% → 100% → Phase 10

**Feature Flags**: Use Firebase Remote Config to gate:
- AA integration (roll out to 10% first)
- LLM insights (controlled rollout)
- Family features

### 17.4 Monitoring & Alerting

```
CloudWatch Alarms:
- API error rate > 1% → PagerDuty/Slack alert
- p95 latency > 1s → Slack warning
- ECS task failures → Auto-restart + alert
- RDS CPU > 80% → Alert + read replica check
- Redis memory > 70% → Alert

Firebase Crashlytics:
- Any crash → Slack notification immediately
- Crash rate > 0.5% → Priority alert

Business Metrics (custom dashboard):
- Daily active users
- Daily transactions processed
- AA consent success rate
- SMS parse success rate
- Insight generation completion
```

---

## 18. Security & Compliance

### 18.1 Data Security

- **At rest**: RDS encrypted (AES-256), S3 SSE-S3
- **In transit**: TLS 1.3 everywhere (HTTPS mandatory)
- **Tokens**: JWT in flutter_secure_storage (hardware-backed on Android)
- **Account numbers**: Only last 4 digits stored; full numbers hashed (SHA-256)
- **AA data**: End-to-end encrypted per DEPA framework; FinTrack only stores parsed transaction data, not raw AA payloads
- **SMS data**: Raw SMS stored encrypted, with 90-day auto-purge after processing

### 18.2 Authentication & Authorization

- Firebase as identity provider (no custom password storage)
- JWT expiry: 15 minutes (access) + 30 days (refresh)
- All endpoints require auth except `/auth/*`
- Row-level security: users can only access their own data
- Family group: strict member validation on all shared endpoints

### 18.3 Compliance

- **DPDPA 2023**: Explicit consent for data collection, right to delete, data minimization
- **RBI AA Framework**: Full compliance (consent-based, data-blind AA)
- **Google Play**: Financial app policy compliance (prominent disclosure of SMS permission usage)
- **Privacy Policy**: Must explicitly state: SMS data never leaves device except to our own encrypted backend

### 18.4 OWASP Mobile Top 10 Checklist

- [ ] M1: Improper Platform Usage — no WebViews with JS bridges to sensitive data
- [ ] M2: Insecure Data Storage — flutter_secure_storage for all sensitive data
- [ ] M3: Insecure Communication — certificate pinning on Dio
- [ ] M4: Insecure Authentication — biometric + PIN + server-side JWT validation
- [ ] M5: Insufficient Cryptography — AES-256 for local data
- [ ] M6: Insecure Authorization — all API calls user-scoped
- [ ] M7: Client Code Quality — no hardcoded secrets (dotenv + Secrets Manager)
- [ ] M8: Code Tampering — ProGuard/R8 obfuscation on release build
- [ ] M9: Reverse Engineering — obfuscation + root detection
- [ ] M10: Extraneous Functionality — no debug endpoints in production build

---

## Appendix A — Pre-seeded Category Keywords (Sample)

```python
CATEGORY_KEYWORDS = {
    "food.restaurant": ["swiggy", "zomato", "restaurant", "hotel", "dhaba", "biryani", "cafe"],
    "food.grocery": ["dmart", "bigbasket", "grofers", "supermarket", "vegetables", "grocery"],
    "transport.fuel": ["petrol", "diesel", "fuel", "hpcl", "iocl", "bpcl", "hp petrol"],
    "transport.cab": ["ola", "uber", "rapido", "meru", "taxi"],
    "transport.metro": ["dmrc", "metro rail", "cmrl", "bmrc"],
    "finance.loan_emi": ["emi", "loan installment", "home loan", "car loan", "personal loan"],
    "finance.credit_card": ["credit card payment", "bill payment cc"],
    "finance.insurance": ["lic", "max life", "hdfc life", "bajaj allianz", "star health"],
    "shopping.ecommerce": ["amazon", "flipkart", "myntra", "ajio", "nykaa", "meesho"],
    "utilities.electricity": ["bescom", "tneb", "msedcl", "electricity bill"],
    "utilities.mobile": ["airtel", "jio", "vi", "bsnl", "recharge"],
    "entertainment.ott": ["netflix", "hotstar", "amazon prime", "sony liv", "zee5"],
    "health.pharmacy": ["apollo pharmacy", "medplus", "netmeds", "1mg", "pharmeasy"],
}
```

---

## Appendix B — Bank SMS Pattern Coverage

| Bank | Debit Pattern | Credit Pattern | Balance Pattern | Tested |
|---|---|---|---|---|
| HDFC | ✅ | ✅ | ✅ | ✅ |
| SBI | ✅ | ✅ | ✅ | ✅ |
| ICICI | ✅ | ✅ | ✅ | ✅ |
| Axis | ✅ | ✅ | ✅ | ✅ |
| Kotak | ✅ | ✅ | ✅ | ✅ |
| Yes Bank | ✅ | ✅ | ✅ | |
| IndusInd | ✅ | ✅ | ✅ | |
| Federal | ✅ | ✅ | ⚠️ | |
| IDFC First | ✅ | ✅ | ✅ | |
| PNB | ✅ | ✅ | ⚠️ | |
| Canara | ✅ | ✅ | ⚠️ | |
| BOI | ✅ | ✅ | ⚠️ | |
| AU Small Finance | ✅ | ✅ | ✅ | |
| Standard Chartered | ✅ | ✅ | ✅ | |

---

*Document Version: 1.0*
*Last Updated: March 2025*
*Maintained by: Sam (Product Manager & Technical Lead)*
*Next Review: Post Phase 3 completion*
