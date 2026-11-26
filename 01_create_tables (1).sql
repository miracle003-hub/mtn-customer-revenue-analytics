-- ============================================
-- MTN Customer & Revenue Analytics (SAMPLE DATA)
-- Step 1: Create database and tables (SQL Server)
-- ============================================

CREATE DATABASE MTN_Analytics;
GO

USE MTN_Analytics;
GO

CREATE TABLE Customers (
    customer_id       INT PRIMARY KEY,
    full_name         VARCHAR(100),
    gender            VARCHAR(10),
    age_group         VARCHAR(10),
    state             VARCHAR(50),
    registration_date DATE,
    customer_type     VARCHAR(10),   -- Prepaid / Postpaid
    status            VARCHAR(10)    -- Active / Inactive
);

CREATE TABLE Plans (
    plan_id       INT PRIMARY KEY,
    plan_name     VARCHAR(100),
    category      VARCHAR(20),       -- Data / Voice / Combo / SMS
    price         DECIMAL(10,2),
    data_mb       INT,
    validity_days INT
);

CREATE TABLE Recharges (
    recharge_id   INT PRIMARY KEY,
    customer_id   INT FOREIGN KEY REFERENCES Customers(customer_id),
    plan_id       INT FOREIGN KEY REFERENCES Plans(plan_id),
    amount        DECIMAL(10,2),
    channel       VARCHAR(20),       -- USSD / MyMTN App / Agent / Bank / MoMo
    recharge_date DATE
);

CREATE TABLE Usage (
    usage_id       INT IDENTITY(1,1) PRIMARY KEY,
    customer_id    INT FOREIGN KEY REFERENCES Customers(customer_id),
    usage_month    DATE,
    data_used_mb   INT,
    call_minutes   INT,
    sms_count      INT
);

CREATE TABLE Complaints (
    complaint_id INT PRIMARY KEY,
    customer_id  INT FOREIGN KEY REFERENCES Customers(customer_id),
    category     VARCHAR(20),        -- Network / Billing / Data / SIM
    status       VARCHAR(10),        -- Open / Resolved
    date_opened  DATE,
    date_closed  DATE NULL
);
GO
