# task_flow — Tema token'ları (taslaklardan çıkarılmış, AÇIK sürümler)

> Kaynak: `docs/design/ref/*.dc.html` — denetçi sohbetinde onaylanan "task_flow — 5 tema taslağı" (Furkan onayı: 2026-12-01).
> Bu dosyalar **görsel referanstır**, uygulama kodu değildir. Taslaklardaki Google Fonts bağlantısı sadece önizleme içindir; uygulamada fontlar `assets/fonts/` altında gömülü olur.
> Koyu sürümleri 0.4.1'de bu değerlerden türet: D §6 kural 5 (koyu tema, açığın basit tersi değil, kendi ayarlanmış yüzey tonları). Gece temasının **açık** sürümü de 0.4.1'de türetilir.
> Ölçüler dp/px (390 genişlikli telefon çerçevesi).

## Ortak
- Yatay kenar boşluğu 18–22 · bölümler arası 14–20 · satır dikey dolgu 9–10
- Dokunma alanı ≥ 44 (küçük ikon düğmeler görsel olarak 30–40, dokunma alanı genişletilir)
- Sayılar tabular (`tnum`)
- Sekme çubuğu: 5 sekme (Bugün · Takvim · Projeler · İstatistik · Ayarlar), yükseklik 76–82; hızlı ekleme düğmesi sağ altta, 52–56
- İkonlar: 1.8–2.2 çizgi kalınlığında, yuvarlak uçlu, tek ikon ailesi

## 1 · Sade (varsayılan) — Things hissi
| Token | Değer |
|---|---|
| Font | Inter · başlık 30/700 (-0.02em) · gövde 15/400–600 · meta 12–13/500 · bölüm etiketi 11/600 BÜYÜK HARF, 0.08em |
| Zemin / yüzey | #FFFFFF / #F3F4F6 (çip) |
| Metin / ikincil / soluk | #111318 / #6B7280 / #9AA0A9 (bitmiş), ≈#8E95A1 (sıradaki; taslakta #B3B8C0, ≥3:1 için türetildi, DNT-16/DNT-19) |
| Çizgi | #ECEDF0 (bölüm), #F1F2F4 (satır), kontrol kenarı #E3E5E8, boş onay kutusu #C9CDD3 |
| Vurgu (varsayılan + seçenekler) | **#3B6FF5** · #0F766E · #7C3AED · #C2410C |
| Zamanlayıcı kartı | koyu: zemin #111318, metin #FFFFFF, ikincil #A7ABB4, köşe 16 |
| Bütçe çubuğu | 6 yükseklik, 3 parça: rutin = vurgu, işler = vurgu %45, boşta = #ECEDF0 |
| Köşe | kart 16 · hap düğme tam yuvarlak · onay dairesi 22 · ekle düğmesi 18 (56×56, koyu #111318) |
| Gölge | sadece ekle düğmesi: 0 8 24 rgba(17,19,24,.18) |

## 2 · Belge — Notion hissi
| Token | Değer |
|---|---|
| Font | Inter · sayfa başlığı 32/700 · bölüm (açılır başlık) 18/600 · gövde 15 · özellik satırı 14 |
| Zemin / not kutusu / üzerine gelme | #FFFFFF / #F7F6F3 / #F1F1EF · sekme çubuğu #FBFBFA |
| Metin / ikincil / soluk | #37352F / #6F6E69 / #9B9A97, #B4B4B0 |
| Çizgi | #E9E9E7, #EDEDEC · onay kutusu kenarı #C7C6C3 |
| Vurgu | **#2383E2** · #37352F · #D9730D · #448361 |
| Etiketler (zemin / metin) | yeşil #DBEDDB / #1C3829 · kırmızı #FBE4E4 / #5D1715 · mavi #E7F3F8 / #183347 · sarı #FDECC8 / #402C1B |
| Köşe | düğme 6 · etiket 4 · onay kutusu 3 (kare) · not kutusu 6 · sayfa ikonu kutusu 8 |
| Yapı | yol çubuğu ("Çalışma alanı / Bugün") · sayfa ikonu + başlık · özellik ızgarası (110 px etiket sütunu) · açılır başlıklar (▸/▾) · girintili yapılacaklar |

## 3 · Gece — Linear / Akiflow hissi (koyu varsayılan)
| Token | Değer |
|---|---|
| Font | Inter · başlık 22/600 · gövde 14 · meta 11–12 · görev kimliği JetBrains Mono 11/500 |
| Zemin / yüzeyler | #0D0E11 / #121418 · #16181D · #1C1F25 |
| Çizgi | #23262D, #2A2D35 · satır ayırıcı #1C1F25 · boş onay #4A4E58 |
| Metin / ikincil / bölüm / soluk | #E8E9ED / #8B8F99 / #C9CBD1 / #5E626C, #6B6F79 |
| Vurgu | **#8A8FFF** · #4CC38A · #F2A65A · #E5E7EB |
| Öğeler | öncelik çubukları (3 çubuk), görev kimliği (TEZ-12), 3 sütunlu istatistik şeridi, ilerleme halkası (34) |
| Köşe | 8–12 · ekle düğmesi 14 |

## 4 · Akış — Structured hissi
| Token | Değer |
|---|---|
| Font | Manrope · başlık 26/800 · öğe 15/700 · saat/meta 12/600 · "ŞİMDİ" 11/800 |
| Zemin / kart | #FBFAF8 / #FFFFFF (gölge 0 2 10 rgba(29,27,32,.06), köşe 16) |
| Metin / ikincil / soluk | #1D1B20 / #6E6A72 / #A9A4AD |
| Ray / zaman çizgisi | #EFECE8 / kesikli #E4E0DB (2 px) |
| Vurgu | **#F0603E** · #5B7CFA · #1F8A5E · #1D1B20 |
| Kapsüller | genişlik 30, yükseklik süreyle orantılı (min 30), köşe 15 · proje renkleri: mavi #5B7CFA (dolu) · mercan #F4D9CF/#B4533A · yeşil #CDEFE0/#1F8A5E · amber #FBE7B8/#9A6A06 |
| Öğeler | hafta şeridi (seçili gün vurgu zemin, kilitli günler üstü çizili soluk) · saat sütunu 40 · "şimdi" çizgisi (vurgu, 2 px + 10 px nokta) · "Tüm işler ~HH:MM'de biter" |
| Sekme çubuğu | yüzen: kenarlardan 12, köşe 22, gölge 0 6 24 rgba(29,27,32,.08) · ekle düğmesi tam yuvarlak |

## 5 · Pastel — modern pastel
| Token | Değer |
|---|---|
| Font | Plus Jakarta Sans · selamlama 26/800 · kart başlığı 15–18/700–800 · meta 12–13/600 |
| Zemin / kart | #F6F3FA / #FFFFFF (köşe 20–24, gölge 0 6 20 rgba(91,71,194,.06)) |
| Metin / ikincil / soluk | #24212F / #6C6880 / #A7A2B6 |
| Vurgu | **#7A5AF8** · #E06A93 · #2E9E83 · #E0844A |
| Pastel aileler (zemin / koyu / metin) | lavanta #E7E0F8 / #5B47C2 / #3A2C8F · nane #DDF2E8 / #2E9E73 / #1E5C44 · şeftali #FDE5D6 / #B5532A / #6B2E14 · mavi #E3EAFE / #3E5BD9 · nötr çip #F1EEF6 · halka rayı #EFEAF8 |
| Öğeler | "Günaydın, Furkan" selamlaması · günlük süre halkası (64) · tam genişlik "Şimdi ne yapsam?" · 2 sütun rutin kartları · ilerleme çubuklu proje kartı |
| Sekme çubuğu | üst köşeler 26, seçili sekmede hap zemin #EEE8FC |

## textGhost — çalışan token setinden okunan değerler (DNT-20, 2026-12-02)
`resolveTokens(...).colors.textGhost` (zemin ve kartta ≥3:1 türetmesinden sonra). Taslak değerler yukarıdaki tablolardadır; uygulamada geçerli olan bunlardır.

| Tema | Açık | Koyu |
|---|---|---|
| Sade | #8E95A1 | #5F656F |
| Belge | #959590 | #6A6A67 |
| Gece | #8E919F | #60646F |
| Akış | #968F9B | #6F6A75 |
| Pastel | #918AA3 | #7A7490 |
