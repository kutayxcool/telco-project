-- ============================================================
-- TELCO PROJECT - SOLUTIONS.sql
-- Oracle XE | i2i Systems Intern Project
-- ============================================================
-- Her sorgunun üzerinde en az 3 cümle açıklama bulunmaktadır.
-- ============================================================


-- ============================================================
-- BÖLÜM 1: TARİFE BAZLI MÜŞTERİ SORGULARI
-- ============================================================

-- ------------------------------------------------------------
-- 1.1 'Kobiye Destek' tarifesine abone olan müşteriler
-- ------------------------------------------------------------
-- Bu sorgu, CUSTOMERS ve TARIFFS tablolarını TARIFF_ID üzerinden birleştirerek
-- tarife adı 'Kobiye Destek' olan aboneleri listeler.
-- JOIN kullanılmasının sebebi, tarife adının TARIFFS tablosunda tutulmasıdır;
-- müşteri tablosu yalnızca TARIFF_ID değerini barındırır.
-- Sonuç, müşterinin tam adı, şehri ve kayıt tarihi ile birlikte döndürülür.

SELECT
    c.CUSTOMER_ID,
    c.FIRST_NAME || ' ' || c.LAST_NAME  AS FULL_NAME,
    c.PHONE_NUMBER,
    c.CITY,
    c.SIGNUP_DATE
FROM CUSTOMERS c
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
WHERE t.TARIFF_NAME = 'Kobiye Destek'
ORDER BY c.SIGNUP_DATE DESC;


-- ------------------------------------------------------------
-- 1.2 'Kobiye Destek' tarifesine en son abone olan müşteri
-- ------------------------------------------------------------
-- Bu sorgu, 1.1'in üzerine SIGNUP_DATE sütununa göre en büyük (en yeni)
-- tarihe sahip tek kaydı döndürecek şekilde FETCH FIRST 1 ROWS ONLY kısıtlamasını ekler.
-- Oracle sözdiziminde ROWNUM veya FETCH FIRST kullanılabilir; modern Oracle versiyonlarında
-- FETCH FIRST daha okunabilir ve standart SQL:2003 uyumludur.
-- Eğer aynı tarihte birden fazla kayıt varsa, bunlar arasından herhangi biri döndürülür.

SELECT
    c.CUSTOMER_ID,
    c.FIRST_NAME || ' ' || c.LAST_NAME  AS FULL_NAME,
    c.PHONE_NUMBER,
    c.CITY,
    c.SIGNUP_DATE
FROM CUSTOMERS c
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
WHERE t.TARIFF_NAME = 'Kobiye Destek'
ORDER BY c.SIGNUP_DATE DESC
FETCH FIRST 1 ROWS ONLY;


-- ============================================================
-- BÖLÜM 2: TARİFE DAĞILIMI
-- ============================================================

-- ------------------------------------------------------------
-- 2.1 Tarifelere göre müşteri sayısı dağılımı
-- ------------------------------------------------------------
-- Bu sorgu, her tarifenin kaç müşteriye sahip olduğunu hesaplar.
-- GROUP BY ile tarife bazında gruplama yapılır, COUNT(*) ile abone sayısı bulunur.
-- TARIFFS tablosuna JOIN yapılarak tarife ID'si yerine anlaşılır tarife adı gösterilir.
-- Sonuç, müşteri sayısına göre azalan sırada sıralanarak en popüler tarife en üstte yer alır.

SELECT
    t.TARIFF_NAME,
    COUNT(c.CUSTOMER_ID)                            AS CUSTOMER_COUNT,
    ROUND(COUNT(c.CUSTOMER_ID) * 100.0
          / SUM(COUNT(c.CUSTOMER_ID)) OVER (), 2)   AS PERCENTAGE
FROM CUSTOMERS c
JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
GROUP BY t.TARIFF_NAME
ORDER BY CUSTOMER_COUNT DESC;


-- ============================================================
-- BÖLÜM 3: MÜŞTERİ KAYIT ANALİZİ
-- ============================================================

-- ------------------------------------------------------------
-- 3.1 En erken kayıt olan müşteriler
-- ------------------------------------------------------------
-- Bu sorgu, en küçük SIGNUP_DATE değerine sahip müşterileri döndürür.
-- Proje notu uyarınca en eski müşteriler mutlaka en düşük ID'ye sahip değildir;
-- bu nedenle ID yerine tarih sütunu esas alınmıştır.
-- MIN() fonksiyonu ile en erken tarih bulunur ve bu tarihe eşit kayıtlar
-- WHERE koşuluyla filtrelenerek olası bağ (tie) durumları da kapsama alınır.

SELECT
    c.CUSTOMER_ID,
    c.FIRST_NAME || ' ' || c.LAST_NAME  AS FULL_NAME,
    c.CITY,
    c.SIGNUP_DATE
FROM CUSTOMERS c
WHERE c.SIGNUP_DATE = (
    SELECT MIN(SIGNUP_DATE) FROM CUSTOMERS
)
ORDER BY c.CUSTOMER_ID;


-- ------------------------------------------------------------
-- 3.2 En erken kayıt olan müşterilerin şehir bazlı dağılımı
-- ------------------------------------------------------------
-- Bu sorgu, 3.1'de bulunan en erken kayıt tarihindeki müşterilerin
-- hangi şehirlerde yoğunlaştığını gösterir.
-- Alt sorgu ile en erken tarih belirlenir; ana sorgu bu tarihe göre
-- şehir bazında gruplanarak her şehirdeki müşteri adedi hesaplanır.
-- Bu bilgi, şirketin hangi coğrafi bölgeden ilk aboneleri kazandığını ortaya koyar.

SELECT
    c.CITY,
    COUNT(c.CUSTOMER_ID) AS CUSTOMER_COUNT
FROM CUSTOMERS c
WHERE c.SIGNUP_DATE = (
    SELECT MIN(SIGNUP_DATE) FROM CUSTOMERS
)
GROUP BY c.CITY
ORDER BY CUSTOMER_COUNT DESC;


-- ============================================================
-- BÖLÜM 4: EKSİK AYLIK KAYITLAR
-- ============================================================

-- ------------------------------------------------------------
-- 4.1 MONTHLY_STATS kaydı olmayan müşterilerin ID'leri
-- ------------------------------------------------------------
-- Bu sorgu, CUSTOMERS tablosunda olup MONTHLY_STATS tablosunda bu aya ait
-- kaydı bulunmayan müşterileri tespit eder.
-- LEFT JOIN + IS NULL yöntemi, NOT EXISTS veya NOT IN'e kıyasla NULL değerlerle
-- daha güvenli çalıştığı için tercih edilmiştir.
-- TRUNC(SYSDATE, 'MM') ifadesi ile içinde bulunulan ayın ilk günü dinamik olarak
-- hesaplanır; böylece sorgu her ay sabit kodlama gerekmeksizin çalışır.

SELECT
    c.CUSTOMER_ID,
    c.FIRST_NAME || ' ' || c.LAST_NAME  AS FULL_NAME,
    c.CITY,
    c.PHONE_NUMBER
FROM CUSTOMERS c
LEFT JOIN MONTHLY_STATS ms
    ON  ms.CUSTOMER_ID = c.CUSTOMER_ID
    AND ms.STAT_MONTH  = TRUNC(SYSDATE, 'MM')
WHERE ms.STAT_ID IS NULL
ORDER BY c.CUSTOMER_ID;


-- ------------------------------------------------------------
-- 4.2 Eksik kayıtlı müşterilerin şehir bazlı dağılımı
-- ------------------------------------------------------------
-- Bu sorgu, 4.1'deki sonucu şehir bazında gruplar ve her şehirden
-- kaç müşterinin bu ay için kaydının eksik olduğunu gösterir.
-- Operasyonel ekiplerin hangi bölgeye öncelik vermesi gerektiğini belirlemeye yardımcı olur.
-- Önceki sorgudan farklı olarak GROUP BY ve COUNT agregasyonu eklenerek şehir bazlı özet üretilmiştir.

SELECT
    c.CITY,
    COUNT(c.CUSTOMER_ID) AS MISSING_COUNT
FROM CUSTOMERS c
LEFT JOIN MONTHLY_STATS ms
    ON  ms.CUSTOMER_ID = c.CUSTOMER_ID
    AND ms.STAT_MONTH  = TRUNC(SYSDATE, 'MM')
WHERE ms.STAT_ID IS NULL
GROUP BY c.CITY
ORDER BY MISSING_COUNT DESC;


-- ============================================================
-- BÖLÜM 5: KULLANIM ANALİZİ
-- ============================================================

-- ------------------------------------------------------------
-- 5.1 Data limitinin %75 veya fazlasını kullanan müşteriler
-- ------------------------------------------------------------
-- Bu sorgu, müşterinin kullandığı veri miktarını tarifesinin veri limitiyle
-- oranlar ve bu oranın 0.75 veya üzerinde olduğu kayıtları filtreler.
-- Üç tablo (CUSTOMERS, TARIFFS, MONTHLY_STATS) birbirine JOIN ile bağlanarak
-- gereken tüm sütunlara tek sorguda erişilir.
-- Sonuçlar kullanım yüzdesine göre azalan sırada gösterildiğinden en kritik
-- müşteriler (limiti en çok dolduranlar) listenin başında yer alır.

SELECT
    c.CUSTOMER_ID,
    c.FIRST_NAME || ' ' || c.LAST_NAME              AS FULL_NAME,
    t.TARIFF_NAME,
    t.DATA_LIMIT_GB,
    ms.DATA_USED_GB,
    ROUND(ms.DATA_USED_GB / t.DATA_LIMIT_GB * 100, 1) AS DATA_USAGE_PCT
FROM CUSTOMERS c
JOIN TARIFFS t        ON c.TARIFF_ID    = t.TARIFF_ID
JOIN MONTHLY_STATS ms ON ms.CUSTOMER_ID = c.CUSTOMER_ID
                      AND ms.STAT_MONTH  = TRUNC(SYSDATE, 'MM')
WHERE ms.DATA_USED_GB / t.DATA_LIMIT_GB >= 0.75
ORDER BY DATA_USAGE_PCT DESC;


-- ------------------------------------------------------------
-- 5.2 Tüm paket limitlerini (data + dakika + SMS) tamamen tüketen müşteriler
-- ------------------------------------------------------------
-- Bu sorgu, üç kaynağın (veri, konuşma, SMS) tamamını tam olarak ya da aşarak
-- bitirmiş olan müşterileri listeler.
-- Her bir kaynak için kullanım miktarının limit değerine eşit veya büyük olma
-- koşulu AND operatörüyle birleştirilerek yalnızca üçünü de dolduran aboneler seçilir.
-- Bu müşteriler üst segment tüketicilerdir; şirkete ek paket veya daha kapsamlı
-- tarife önerisi yapılabilecek aday kitleyi oluşturur.

SELECT
    c.CUSTOMER_ID,
    c.FIRST_NAME || ' ' || c.LAST_NAME  AS FULL_NAME,
    t.TARIFF_NAME,
    t.DATA_LIMIT_GB,   ms.DATA_USED_GB,
    t.MINUTES_LIMIT,   ms.MINUTES_USED,
    t.SMS_LIMIT,       ms.SMS_USED
FROM CUSTOMERS c
JOIN TARIFFS t        ON c.TARIFF_ID    = t.TARIFF_ID
JOIN MONTHLY_STATS ms ON ms.CUSTOMER_ID = c.CUSTOMER_ID
                      AND ms.STAT_MONTH  = TRUNC(SYSDATE, 'MM')
WHERE ms.DATA_USED_GB  >= t.DATA_LIMIT_GB
  AND ms.MINUTES_USED  >= t.MINUTES_LIMIT
  AND ms.SMS_USED      >= t.SMS_LIMIT
ORDER BY c.CUSTOMER_ID;


-- ============================================================
-- BÖLÜM 6: ÖDEME ANALİZİ
-- ============================================================

-- ------------------------------------------------------------
-- 6.1 Ödenmemiş ücreti olan müşteriler
-- ------------------------------------------------------------
-- Ödeme bilgisi CUSTOMERS değil MONTHLY_STATS tablosunda tutulduğundan
-- bu sorgu üç tabloyu birden JOIN ile birleştirmek zorundadır.
-- MONTHLY_STATS'a bağlanırken STAT_MONTH filtresi eklenerek sadece bu aya
-- ait ödeme durumu kontrol edilir; geçmiş ayların UNPAID kayıtları dışarıda kalır.
-- Sonuçlar şehre göre, aynı şehir içinde ise aylık ücrete göre azalan sırada
-- sıralandığından finans ekibi tahsilat önceliğini kolayca belirleyebilir.

SELECT
    c.CUSTOMER_ID,
    c.FIRST_NAME || ' ' || c.LAST_NAME  AS FULL_NAME,
    c.PHONE_NUMBER,
    c.CITY,
    t.TARIFF_NAME,
    t.MONTHLY_FEE,
    ms.PAYMENT_STATUS
FROM CUSTOMERS c
JOIN TARIFFS t        ON c.TARIFF_ID    = t.TARIFF_ID
JOIN MONTHLY_STATS ms ON ms.CUSTOMER_ID = c.CUSTOMER_ID
                      AND ms.STAT_MONTH  = TRUNC(SYSDATE, 'MM')
WHERE ms.PAYMENT_STATUS = 'UNPAID'
ORDER BY c.CITY, t.MONTHLY_FEE DESC;


-- ------------------------------------------------------------
-- 6.2 Tüm ödeme durumlarının tarife bazlı dağılımı
-- ------------------------------------------------------------
-- Ödeme bilgisi MONTHLY_STATS tablosunda yer aldığından bu sorguda da
-- üç tablo JOIN ile birleştirilmiş ve STAT_MONTH filtresi eklenmiştir.
-- CASE WHEN içindeki COUNT ile her ödeme durumu (PAID, UNPAID, PENDING)
-- ayrı bir sütuna dönüştürülür; böylece her tarife için tek satırda
-- tam bir ödeme özeti elde edilir.
-- Bu özet, hangi tarifelerin ödeme sorunuyla daha fazla karşılaştığını hızlıca
-- anlamayı sağlar ve müşteri segmentasyonu çalışmalarına girdi oluşturur.

SELECT
    t.TARIFF_NAME,
    COUNT(c.CUSTOMER_ID)                                               AS TOTAL_CUSTOMERS,
    COUNT(CASE WHEN ms.PAYMENT_STATUS = 'PAID'    THEN 1 END)         AS PAID_COUNT,
    COUNT(CASE WHEN ms.PAYMENT_STATUS = 'UNPAID'  THEN 1 END)         AS UNPAID_COUNT,
    COUNT(CASE WHEN ms.PAYMENT_STATUS = 'PENDING' THEN 1 END)         AS PENDING_COUNT,
    ROUND(COUNT(CASE WHEN ms.PAYMENT_STATUS = 'PAID'    THEN 1 END)
          * 100.0 / COUNT(c.CUSTOMER_ID), 1)                          AS PAID_PCT,
    ROUND(COUNT(CASE WHEN ms.PAYMENT_STATUS = 'UNPAID'  THEN 1 END)
          * 100.0 / COUNT(c.CUSTOMER_ID), 1)                          AS UNPAID_PCT
FROM CUSTOMERS c
JOIN TARIFFS t        ON c.TARIFF_ID    = t.TARIFF_ID
JOIN MONTHLY_STATS ms ON ms.CUSTOMER_ID = c.CUSTOMER_ID
                      AND ms.STAT_MONTH  = TRUNC(SYSDATE, 'MM')
GROUP BY t.TARIFF_NAME
ORDER BY UNPAID_COUNT DESC;


-- ============================================================
-- SON: Tüm sorgular tamamlandı.
-- ============================================================
