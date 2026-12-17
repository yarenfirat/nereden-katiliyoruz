# Nereden katılıyoruz? · HTML/JS + Supabase

Bootcamp açılışları için kalıcı bir karşılama aracı. Katılımcı yaşadığı ile haritadan dokunur (yurt dışı için ABD / Birleşik Krallık / Avrupa), sunum ekranı canlı güncellenir. Her grup için kod değiştirmek gerekmez, linkteki `c` parametresini değiştirmen yeterli.

```
index.html            tek sayfa: katılımcı + sunum ekranı
config.js             Supabase URL + publishable key (config.example.js'ten kopyala)
tr-cities.json        81 il sınırları (opsiyonel, yoksa jsDelivr'dan yüklenir)
supabase/schema.sql   tablolar, RLS, sayım fonksiyonu, realtime
```

## Mimari

| Katman | Ne yapıyor |
|---|---|
| `cohorts` | Her bootcamp bir satır: `code` (DA12), `title`, `is_open` |
| `places` | 81 il (plaka ile) + 3 yurt dışı seçeneği; oylar sadece bunlara yazılabilir |
| `city_votes` | `(cohort, voter_id)` birincil anahtar → kişi başına oturum başına tek oy |
| Anonim auth | Her tarayıcı bir Supabase anonim kullanıcısı olur; `voter_id = auth.uid()` |
| RLS | Kişi yalnızca kendi oyunu ekler/günceller, yalnızca açık oturuma; kimse silemez |
| `cohort_counts()` | Haritanın çağırdığı sayım fonksiyonu |
| Realtime | Tablo değişince tüm ekranlar 0,4 sn içinde yeniden sayar; ayrıca 10–20 sn'de bir yoklama |

## Kurulum

### 1. Supabase
1. supabase.com → **New project** (bölge: Frankfurt, `eu-central-1`).
2. **SQL Editor** → `supabase/schema.sql` içeriğini yapıştır → **Run**.
3. **Authentication → Sign In / Providers → Allow anonymous sign-ins** → aç.
4. **Authentication → Rate Limits → anonymous sign-ins** varsayılanı IP başına saatte 30. Katılımcılar aynı Wi-Fi'dan bağlanıyorsa (yüz yüze sınıf) bunu 300 gibi bir değere çıkar.
5. **Project Settings → API Keys** → *Project URL* ve *Publishable key*'i al.

### 2. Site
1. `config.example.js` → `config.js` olarak kopyala ve değerleri yaz. Bu anahtar herkese açık olmak üzere tasarlanmıştır, repoya girebilir. **`service_role` / secret key'i asla koyma.**
2. Opsiyonel: harita dosyasını repoya ekle (jsDelivr'a bağımlılık kalkar):
   https://raw.githubusercontent.com/cihadturhan/tr-geojson/master/geo/tr-cities-utf8.json → `tr-cities.json`
3. Lokal test (`file://` ile açma, `fetch` çalışmaz):
   ```powershell
   python -m http.server 5500
   ```
   → http://localhost:5500/?c=DA12 ve http://localhost:5500/?c=DA12&view=sunum

### 3. Yayın (GitHub Pages)
Repo → **Settings → Pages → Deploy from a branch → main / (root)**. Birkaç dakika içinde `https://<kullanici>.github.io/<repo>/` adresinde yayında olur. Netlify veya Vercel'e sürükle-bırak da aynı şekilde çalışır, build adımı yok.

## Linkler

| Ekran | Link |
|---|---|
| Katılımcı | `…/?c=DA12` |
| Sunum (ekran paylaşımı, QR kodlu) | `…/?c=DA12&view=sunum` |

## Oturum yönetimi (SQL Editor)

```sql
-- Yeni bootcamp aç
insert into cohorts (code, title) values ('DA13', 'DA13 · Nereden katılıyoruz?');

-- Oylamayı kapat (harita sonuçları göstermeye devam eder)
update cohorts set is_open = false where code = 'DA12';

-- Prova oylarını temizle
delete from city_votes where cohort = 'TEST';

-- Sonuçlar
select v.city, p.plaka, count(*) as kisi
from city_votes v join places p on p.name = v.city
where v.cohort = 'DA12'
group by v.city, p.plaka
order by kisi desc;

-- Tüm bootcamp'ler boyunca il dağılımı
select city, count(*) as kisi, count(distinct cohort) as bootcamp
from city_votes group by city order by kisi desc;
```

## Oturum öncesi kontrol

- [ ] `TEST` oturumu aç, 2–3 telefonla dokun → kaydet → sunum ekranında anında görünüyor mu?
- [ ] `delete from city_votes where cohort = 'TEST';`
- [ ] Sunum ekranındaki QR kodu slayta ya da ekran paylaşımına koy.
- [ ] Ücretsiz Supabase projeleri 7 gün kullanılmazsa duraklatılır. Oturumdan önceki gün projeyi panelden aç.
