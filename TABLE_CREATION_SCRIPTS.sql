-- ============================================================
-- TELCO PROJECT - TABLE CREATION SCRIPTS
-- Oracle XE | i2i Systems Intern Project
-- ============================================================
-- Bu dosya; tüm tabloları, constraint'leri ve index'leri içerir.
-- Sırasıyla çalıştırın: önce TARIFFS, sonra CUSTOMERS, son olarak MONTHLY_STATS.
-- ============================================================


-- ------------------------------------------------------------
-- 1. TARIFFS TABLOSU
--    Mevcut tarifeleri (paket adı, fiyat, limitler) tutar.
--    CUSTOMERS tablosundan TARIFF_ID ile referans alınır.
-- ------------------------------------------------------------
CREATE TABLE TARIFFS (
    TARIFF_ID       NUMBER          GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    TARIFF_NAME     VARCHAR2(100)   NOT NULL,
    MONTHLY_FEE     NUMBER(8,2)     NOT NULL,
    DATA_LIMIT_GB   NUMBER(6,2)     NOT NULL,  -- GB cinsinden internet paketi
    MINUTES_LIMIT   NUMBER(6)       NOT NULL,  -- Dakika paketi
    SMS_LIMIT       NUMBER(6)       NOT NULL,  -- SMS paketi
    CONSTRAINT chk_tariff_fee     CHECK (MONTHLY_FEE   > 0),
    CONSTRAINT chk_tariff_data    CHECK (DATA_LIMIT_GB >= 0),
    CONSTRAINT chk_tariff_min     CHECK (MINUTES_LIMIT >= 0),
    CONSTRAINT chk_tariff_sms     CHECK (SMS_LIMIT     >= 0)
);

COMMENT ON TABLE  TARIFFS              IS 'Operatörün sunduğu tarife paketleri';
COMMENT ON COLUMN TARIFFS.TARIFF_ID   IS 'Birincil anahtar, otomatik artan';
COMMENT ON COLUMN TARIFFS.TARIFF_NAME IS 'Tarife paketi adı (ör: Kobiye Destek)';


-- ------------------------------------------------------------
-- 2. CUSTOMERS TABLOSU
--    10.000 abone kaydını tutar. TARIFF_ID ile TARIFFS'e bağlıdır.
-- ------------------------------------------------------------
CREATE TABLE CUSTOMERS (
    CUSTOMER_ID     NUMBER          PRIMARY KEY,
    FIRST_NAME      VARCHAR2(100)   NOT NULL,
    LAST_NAME       VARCHAR2(100)   NOT NULL,
    PHONE_NUMBER    VARCHAR2(20)    NOT NULL,
    EMAIL           VARCHAR2(150),
    CITY            VARCHAR2(100)   NOT NULL,
    SIGNUP_DATE     DATE            NOT NULL,
    TARIFF_ID       NUMBER          NOT NULL,
    PAYMENT_STATUS  VARCHAR2(20)    NOT NULL,  -- PAID / UNPAID / PENDING
    CONSTRAINT fk_customer_tariff
        FOREIGN KEY (TARIFF_ID) REFERENCES TARIFFS(TARIFF_ID),
    CONSTRAINT chk_payment_status
        CHECK (PAYMENT_STATUS IN ('PAID', 'UNPAID', 'PENDING')),
    CONSTRAINT uq_phone
        UNIQUE (PHONE_NUMBER)
);

COMMENT ON TABLE  CUSTOMERS                 IS 'Abone bilgileri tablosu';
COMMENT ON COLUMN CUSTOMERS.CUSTOMER_ID    IS 'Abone birincil anahtarı';
COMMENT ON COLUMN CUSTOMERS.SIGNUP_DATE    IS 'Abonelik başlangıç tarihi';
COMMENT ON COLUMN CUSTOMERS.PAYMENT_STATUS IS 'Ödeme durumu: PAID, UNPAID veya PENDING';

-- Sık kullanılacak arama/join kolonlarına index
CREATE INDEX idx_customers_tariff    ON CUSTOMERS(TARIFF_ID);
CREATE INDEX idx_customers_city      ON CUSTOMERS(CITY);
CREATE INDEX idx_customers_signup    ON CUSTOMERS(SIGNUP_DATE);
CREATE INDEX idx_customers_payment   ON CUSTOMERS(PAYMENT_STATUS);


-- ------------------------------------------------------------
-- 3. MONTHLY_STATS TABLOSU
--    Her müşterinin bu ayki kullanım istatistiklerini tutar.
--    Her müşteri için en fazla bir kayıt olmalıdır (UNIQUE constraint).
-- ------------------------------------------------------------
CREATE TABLE MONTHLY_STATS (
    STAT_ID             NUMBER          GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    CUSTOMER_ID         NUMBER          NOT NULL,
    STAT_MONTH          DATE            NOT NULL,   -- Ay başı tarihi (ör: 01-MAY-2025)
    DATA_USED_GB        NUMBER(6,3)     NOT NULL,
    MINUTES_USED        NUMBER(6)       NOT NULL,
    SMS_USED            NUMBER(6)       NOT NULL,
    CONSTRAINT fk_stats_customer
        FOREIGN KEY (CUSTOMER_ID) REFERENCES CUSTOMERS(CUSTOMER_ID),
    CONSTRAINT uq_customer_month
        UNIQUE (CUSTOMER_ID, STAT_MONTH),           -- Aynı ay için tekrar kayıt olamaz
    CONSTRAINT chk_data_used    CHECK (DATA_USED_GB    >= 0),
    CONSTRAINT chk_minutes_used CHECK (MINUTES_USED    >= 0),
    CONSTRAINT chk_sms_used     CHECK (SMS_USED        >= 0)
);

COMMENT ON TABLE  MONTHLY_STATS                 IS 'Aylık kullanım istatistikleri';
COMMENT ON COLUMN MONTHLY_STATS.STAT_MONTH      IS 'İstatistiğin ait olduğu ayın ilk günü';
COMMENT ON COLUMN MONTHLY_STATS.DATA_USED_GB    IS 'Kullanılan internet miktarı (GB)';

CREATE INDEX idx_stats_customer  ON MONTHLY_STATS(CUSTOMER_ID);
CREATE INDEX idx_stats_month     ON MONTHLY_STATS(STAT_MONTH);


-- ============================================================
-- CSV'DEN VERİ YÜKLEME (DBeaver ile)
-- ============================================================
-- DBeaver üzerinden:
--   1. Tabloya sağ tık → Import Data
--   2. CSV dosyasını seçin
--   3. Kolon eşleştirmelerini kontrol edin
--   4. Import edin
--
-- VEYA SQL*Loader ile yüklemek için ayrı .ctl dosyaları oluşturun.
-- ============================================================
