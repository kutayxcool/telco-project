# Telco Project — i2i Systems

Telekomünikasyon verisi analizi için Oracle XE + Docker + DBeaver kullanarak geliştirilmiş eğitim projesi.

---

## 📁 Dosya Yapısı

```
telco-project/
├── TABLE_CREATION_SCRIPTS.sql   ← Tablo, constraint ve index tanımları
├── SOLUTIONS.sql                ← Tüm sorgu çözümleri (açıklamalı)
├── docker-compose.yml           ← Oracle XE ortamını ayağa kaldırır
├── init-scripts/
│   └── 01_create_tables.sql     ← Container başlayınca otomatik çalışır
└── README.md
```

---

## 🚀 Kurulum Adımları

### 1. Docker Desktop Kurulumu

[https://www.docker.com/products/docker-desktop/](https://www.docker.com/products/docker-desktop/) adresinden indirip kurun.

---

### 2. Oracle XE Konteynerini Başlatma

Projenin kök dizininde terminali açın ve çalıştırın:

```bash
docker compose up -d
```

İlk açılış **2–3 dakika** sürer. Hazır olup olmadığını takip etmek için:

```bash
docker compose logs -f
```

`DATABASE IS READY TO USE!` mesajını gördüğünüzde devam edin.

---

### 3. DBeaver Kurulumu ve Bağlantı

1. [https://dbeaver.io/](https://dbeaver.io/) adresinden DBeaver Community Edition'ı indirin.
2. DBeaver'ı açın → **Yeni Bağlantı** → **Oracle** seçin.
3. Bağlantı bilgilerini girin:

| Alan          | Değer        |
|---------------|--------------|
| Host          | localhost    |
| Port          | 1521         |
| Database      | XE           |
| Kullanıcı Adı | telco_user   |
| Şifre         | Telco2025!   |

4. **Test Connection** ile bağlantıyı doğrulayın → **Finish**.

---

### 4. CSV Verilerini Import Etme

Tablolar container başlarken otomatik oluşturulur (`init-scripts/01_create_tables.sql`).

CSV verilerini DBeaver ile import etmek için:

1. Sol panelde `telco_user` şeması altında ilgili tabloya sağ tıklayın.
2. **Import Data** → **CSV** seçin.
3. Sırasıyla import edin: önce `TARIFFS.csv`, sonra `CUSTOMERS.csv`, son olarak `MONTHLY_STATS.csv`.
4. Kolon eşleştirmelerini kontrol edip **Proceed** ile tamamlayın.

> ⚠️ **Önemli:** TARIFFS tablosunu CUSTOMERS'dan önce doldurun; aksi hâlde foreign key hatası alırsınız.

---

### 5. Sorguları Çalıştırma

DBeaver'da **SQL Editor**'ü açın (`CTRL+]`) ve `SOLUTIONS.sql` dosyasının içeriğini yapıştırarak çalıştırın.

---

## 🛠️ Faydalı Komutlar

```bash
# Konteyneri durdur
docker compose down

# Konteyneri ve tüm verileri sıfırla
docker compose down -v

# Konteyner durumunu kontrol et
docker ps
```

---

## 📋 Gereksinimler

- Docker Desktop (Mac / Windows / Linux)
- DBeaver Community Edition
- Git
