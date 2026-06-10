-- Bu script, container ilk kez başlatıldığında otomatik çalışır.
-- telco_user şemasında tabloları ve index'leri oluşturur.
-- --------------------------------------------------------

ALTER SESSION SET CURRENT_SCHEMA = telco_user;

-- TARIFFS
CREATE TABLE TARIFFS (
    TARIFF_ID       NUMBER          GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    TARIFF_NAME     VARCHAR2(100)   NOT NULL,
    MONTHLY_FEE     NUMBER(8,2)     NOT NULL,
    DATA_LIMIT_GB   NUMBER(6,2)     NOT NULL,
    MINUTES_LIMIT   NUMBER(6)       NOT NULL,
    SMS_LIMIT       NUMBER(6)       NOT NULL,
    CONSTRAINT chk_tariff_fee  CHECK (MONTHLY_FEE   > 0),
    CONSTRAINT chk_tariff_data CHECK (DATA_LIMIT_GB >= 0),
    CONSTRAINT chk_tariff_min  CHECK (MINUTES_LIMIT >= 0),
    CONSTRAINT chk_tariff_sms  CHECK (SMS_LIMIT     >= 0)
);

-- CUSTOMERS
CREATE TABLE CUSTOMERS (
    CUSTOMER_ID     NUMBER          PRIMARY KEY,
    FIRST_NAME      VARCHAR2(100)   NOT NULL,
    LAST_NAME       VARCHAR2(100)   NOT NULL,
    PHONE_NUMBER    VARCHAR2(20)    NOT NULL,
    EMAIL           VARCHAR2(150),
    CITY            VARCHAR2(100)   NOT NULL,
    SIGNUP_DATE     DATE            NOT NULL,
    TARIFF_ID       NUMBER          NOT NULL,
    PAYMENT_STATUS  VARCHAR2(20)    NOT NULL,
    CONSTRAINT fk_customer_tariff  FOREIGN KEY (TARIFF_ID) REFERENCES TARIFFS(TARIFF_ID),
    CONSTRAINT chk_payment_status  CHECK (PAYMENT_STATUS IN ('PAID','UNPAID','PENDING')),
    CONSTRAINT uq_phone            UNIQUE (PHONE_NUMBER)
);

CREATE INDEX idx_customers_tariff   ON CUSTOMERS(TARIFF_ID);
CREATE INDEX idx_customers_city     ON CUSTOMERS(CITY);
CREATE INDEX idx_customers_signup   ON CUSTOMERS(SIGNUP_DATE);
CREATE INDEX idx_customers_payment  ON CUSTOMERS(PAYMENT_STATUS);

-- MONTHLY_STATS
CREATE TABLE MONTHLY_STATS (
    STAT_ID         NUMBER          GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    CUSTOMER_ID     NUMBER          NOT NULL,
    STAT_MONTH      DATE            NOT NULL,
    DATA_USED_GB    NUMBER(6,3)     NOT NULL,
    MINUTES_USED    NUMBER(6)       NOT NULL,
    SMS_USED        NUMBER(6)       NOT NULL,
    CONSTRAINT fk_stats_customer  FOREIGN KEY (CUSTOMER_ID) REFERENCES CUSTOMERS(CUSTOMER_ID),
    CONSTRAINT uq_customer_month  UNIQUE (CUSTOMER_ID, STAT_MONTH),
    CONSTRAINT chk_data_used      CHECK (DATA_USED_GB  >= 0),
    CONSTRAINT chk_minutes_used   CHECK (MINUTES_USED  >= 0),
    CONSTRAINT chk_sms_used       CHECK (SMS_USED      >= 0)
);

CREATE INDEX idx_stats_customer ON MONTHLY_STATS(CUSTOMER_ID);
CREATE INDEX idx_stats_month    ON MONTHLY_STATS(STAT_MONTH);

COMMIT;
