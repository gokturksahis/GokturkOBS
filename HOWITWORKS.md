# GokturkOBS - Nasıl Çalışır

## Genel Bakış

GokturkOBS, Türk okullarının OBS (Okul Bilgi Sistemi) verilerini görüntülemek ve yönetmek için geliştirilmiş native bir macOS/iOS/iPad uygulamasıdır. AK BİM OBS sistemi ile entegre çalışır.

**Platformlar:** macOS, iOS, iPadOS
**Dil:** Swift / SwiftUI
**Minimum OS:** macOS 26.0, iOS 27.0

---

## Mimari

### Dosya Yapısı

| Dosya | Açıklama |
|---|---|
| `anadosya.swift` | Ana uygulama modeli (AppModel), MainView, AppSection enum, sidebar |
| `foodList.swift` | Yemek listesi UI, FoodPhotoService, fotoğraf sağlayıcıları |
| `FoodMenuParser.swift` | PDF parser, cache store (JSON), tarih/heading parse |
| `AppleIntelligence.swift` | Apple Intelligence servisi, AI analiz, araçlar (tools) |
| `AppleIntelligenceView.swift` | AI sohbet görünümü (tool calling) |
| `HomeDashboardView.swift` | Ana ekran dashboard |
| `SidebarProfileView.swift` | Sidebar ve profil görünümü |
| `exams.swift` | Sınavlar, sınav raporu, konu analizi |
| `homework.swift` | Ödevler, ödev detayı, dosya indirme |
| `lSchedule.swift` | Ders programı, ScheduleView, ScheduleExport |
| `ScheduleExport.swift` | PDF export/yazdırma (renkli ve siyah-beyaz) |
| `login.swift` | Giriş, profil, çerez yönetimi |
| `TaramalarView.swift` | Tarama (sınav) görünümü |
| `PlatformCompat.swift` | Platform uyumluluk (NSImage/UIImage) |
| `CafeteriaIntelligenceModels.swift` | Yemek kategorileri, diyet etiketleri |
| `MenuAIParser.swift` | AI menü parser |
| `MenuContentExtractor.swift` | PDF içerik çıkarıcı |
| `MenuSourceService.swift` | Menü kaynak servisi |
| `PortalFeatures.swift` | Portal özellikleri |
| `HomeworkCheckView.swift` | Ödev kontrol & kitap önerisi |

---

## Özellikler

### 1. Ana Ekran (Home Dashboard)
- Öğrenci profili (ad, sınıf, numara)
- Hızlı özet kutucukları (Ders, Yemek, Ödev, Sınav, Duyuru)
- Ders programı (bugünün dersleri)
- Yemek listesi (en yakın günün yemeği)
- Ödevler (aktif ödev sayısı + en yakın teslim tarihi)
- Sınavlar (son sınav sonucu)
- Duyurular (son 3)
- Hızlı erişim (8 kısayol)
- Apple Intelligence paneli (toggle ile)
- Ödev Kontrol & Kitap kartı

### 2. Ders Programı
- Tam haftalık ders programı görünümü
- Kompakt görünüm (dar ekranlar için)
- Ders saati, öğretmen, ders adı
- **PDF Export/Yazdırma:**
  - "Yazdır" butonu → Renkli / Siyah-Beyaz seçenekleri
  - "PDF Olarak Kaydet" → dosya kaydetme (macOS) / share sheet (iOS)

### 3. Yemek Listesi
- OBS'den PDF olarak indirilir
- Deterministik parser (çoklu format desteği):
  - Sütun düzeni (OBS/Arel/ABC)
  - Satır düzeni (TED/TOKİ)
  - Hafta çizelgesi (Mimar Sinan I.–V. HAFTA)
- JSON cache (v5) - PDF bir kez parse edilir
- Apple Intelligence ile analiz:
  - Kategori (çorba, ana yemek, yan yemek, tatlı, içecek)
  - Kalori tahmini
  - Diyet etiketleri (vegan, vejetaryen, glutensiz, vb.)
  - Alerjen listesi
  - Haftalık özet (cache'lenmiş)
- Fotoğraf sağlayıcıları (zincir):
  1. Yemek.com (arama + doğrudan slug)
  2. TheMealDB
  3. Wikimedia Commons
  4. Bing Image Search
  5. Dish alias fallbacks (83+ alias)
  6. Genel stock fotoğraf (Pexels) - son çare

### 4. Sınavlar
- Sınav sonuçları (puan, net, doğru/yanlış/boş)
- Sınav puan grafiği (bar chart)
- Ders başarı oranları
- Konu bazlı analiz
- Sınıf/Kurum derecesi
- Din/Sosyal Bilgiler yanlış sayıları düzeltildi

### 5. Ödevler
- Aktif ve tamamlanmış ödevler
- Ödev detayı (açıklama, konu, öğretmen yorumu, ek dosyalar)
- Dosya indirme/açma
- Durum: Eksik, Yapılmadı, Yapıldı, Değerlendirilmedi

### 6. Ödev Kontrol & Kitap
- Günlük ödev kontrol takibi
- Hangi derslerin ödevi kontrol edilecek (checkbox)
- Getirilecek kitaplar listesi
- Sonraki günün dersleri (okul bittiyse)
- Seçimler UserDefaults'a kaydedilir (kalıcı)
- Tekrar eden dersler birleştirilir

### 7. Mesajlar
- OBS mesajları görüntüleme
- Mesaj detayı

### 8. Devamsızlık
- Devamsızlık kayıtları
- Dönem bazlı görüntüleme

### 9. Öğretmenlerim
- Öğretmen listesi
- İletişim bilgileri

### 10. Duyurular
- Okul duyuruları
- Anket desteği

### 11. Etkinlikler
- Okul etkinlikleri
- Tarih ve detay bilgileri

### 12. Profil
- Öğrenci bilgileri (ad, sınıf, numara, veli)
- Profil fotoğrafı
- Tema seçimi (açık/koyu/otomatik)
- Apple Intelligence toggle
- Yemek Listesi Parse (AI olmadan)

### 13. Apple Intelligence
- On-device AI (macOS 26+, Foundation Models)
- Doğal dil sohbet
- Tool calling (dinamik veri çekme):
  - getCurrentDate (bugün/yarın tarihi)
  - getFoodMenu (yemek listesi)
  - getSchedule (ders programı)
  - getHomework (ödevler, son 8 gün, detay, subject filtresi)
  - getAnnouncements (duyurular)
  - getExams (sınav sonuçları)
- Ana ekranda panel (toggle ile)
- Cihaz desteği yoksa otomatik gizlenir

### 14. Taramalar
- Tarama sınavları
- Konu bazlı analiz
- Başarı oranları

---

## AK BİM OBS API Endpoint'leri

AK BİM OBS sistemi REST API endpoint'leri (base URL: okulun OBS adresi, ör: `https://tedemkolejiobs.com`)

### Kimlik Doğrulama (Auth)
| Endpoint | Açıklama |
|---|---|
| `POST /pages/student/require/foodListAction.php` | Yemek listesi hash'i al |
| `GET /download.php?file=<hash>&view=` | Yemek listesi PDF indir |
| `GET /studentPhoto.php` | Profil fotoğrafı |
| `POST /obsapi/auth/verifyUrl` | URL doğrulama |

### Öğrenci (Student)
| Endpoint | Açıklama |
|---|---|
| `GET /pages/student/profile.php` | Profil bilgileri |
| `GET /pages/student/index.php` | Ana sayfa / ders programı |
| `GET /pages/student/homework.php` | Ödevler |
| `GET /pages/student/exams.php` | Sınavlar |
| `GET /pages/student/attendance.php` | Devamsızlık |
| `GET /pages/student/messages.php` | Mesajlar |
| `GET /pages/student/announcements.php` | Duyurular |
| `GET /pages/student/events.php` | Etkinlikler |
| `GET /pages/student/teachers.php` | Öğretmenler |

### Ödev (Homework)
| Endpoint | Açıklama |
|---|---|
| `GET /obsapi/homework/getHomeworkDetail?id=<id>` | Ödev detayı (açıklama, konu, öğretmen yorumu, ek dosyalar) |
| `GET /download.php?file=<hash>` | Ödev dosyası indir |

### Ders Programı (Schedule)
| Endpoint | Açıklama |
|---|---|
| `GET /pages/student/index.php` | Ders programı (HTML parse) |

### Sınav (Exam)
| Endpoint | Açıklama |
|---|---|
| `GET /pages/student/exams.php` | Sınav sonuçları |
| `GET /pages/student/examReport.php` | Sınav raporu (konu bazlı analiz) |

### Tarama (Tarama)
| Endpoint | Açıklama |
|---|---|
| `GET /pages/student/taramalar.php` | Tarama sınavları |
| `GET /pages/student/taramaDetail.php` | Tarama detayı |

### Duyuru (Announcement)
| Endpoint | Açıklama |
|---|---|
| `GET /pages/student/announcements.php` | Duyuru listesi |
| `GET /pages/student/announcementDetail.php` | Duyuru detayı |

### Mesaj (Message)
| Endpoint | Açıklama |
|---|---|
| `GET /pages/student/messages.php` | Mesaj listesi |
| `GET /pages/student/messageDetail.php` | Mesaj detayı |

### Devamsızlık (Attendance)
| Endpoint | Açıklama |
|---|---|
| `GET /pages/student/attendance.php` | Devamsızlık kayıtları |

### Etkinlik (Event)
| Endpoint | Açıklama |
|---|---|
| `GET /pages/student/events.php` | Etkinlik listesi |

### Öğretmen (Teacher)
| Endpoint | Açıklama |
|---|---|
| `GET /pages/student/teachers.php` | Öğretmen listesi |

### Profil (Profile)
| Endpoint | Açıklama |
|---|---|
| `GET /pages/student/profile.php` | Profil bilgileri |
| `GET /studentPhoto.php` | Profil fotoğrafı |

---

## AK BİM OBS API Endpoint'leri (Tam Liste)

### Ders / Etüt (Course)
| Endpoint | Açıklama |
|---|---|
| `/course/student/lesson` | Öğrenci dersleri |
| `/course/student/subject` | Ders konuları |
| `/course/student/teacher` | Ders öğretmenleri |
| `/course/student/studyOtoData` | Etüt verileri |
| `/course/student/create` | Ders oluşturma |
| `/course/student/delete` | Ders silme |
| `/course/teacher/addEtude` | Etüt ekleme |
| `/course/teacher/updateEtude` | Etüt güncelleme |
| `/course/teacher/deleteEtude` | Etüt silme |
| `/course/teacher/etudeDetail` | Etüt detayı |
| `/course/teacher/etudeStudentSelectList` | Etüt öğrenci seçimi |
| `/course/teacher/loadStudyEtudeAll` | Tüm etütler |
| `/course/teacher/studyOtoStudentList` | Etüt öğrenci listesi |
| `/course/teacher/changeEtudeAttendee` | Etüt katılımcı değişikliği |
| `/course/teacher/changeStudyOtoAttendance` | Etüt devamsızlık değişikliği |
| `/course/sm/getStudentList` | Öğrenci listesi (SM) |
| `/course/sm/getTeacherData` | Öğretmen verisi (SM) |
| `/course/sm/initialData` | Başlangıç verileri (SM) |
| `/course/sm/addEtude` | Etüt ekleme (SM) |
| `/course/sm/deleteEtude` | Etüt silme (SM) |
| `/course/sm/getEtudeDetail` | Etüt detayı (SM) |
| `/course/sm/updateEtude` | Etüt güncelleme (SM) |

### Ödev (Homework)
| Endpoint | Açıklama |
|---|---|
| `/homework/teacher/addHomework` | Ödev ekleme |
| `/homework/teacher/updateHomework` | Ödev güncelleme |
| `/homework/teacher/deleteHomework` | Ödev silme |
| `/homework/teacher/getHomeworkDetail` | Ödev detayı |
| `/homework/teacher/getHomeworkFileToken` | Ödev dosya token'ı |
| `/homework/teacher/loadHomeworkStudentList` | Ödev öğrenci listesi |
| `/homework/teacher/updateScores` | Puan güncelleme |
| `/homework/teacher/updateStudentList` | Öğrenci listesi güncelleme |
| `/homework/teacher/deleteFile` | Dosya silme |
| `/digitalHomework/student/initialData` | Dijital ödev verileri |
| `/upload/student/homework` | Ödev dosyası yükleme |

### Sınav (Exam)
| Endpoint | Açıklama |
|---|---|
| `/exam/learningAssistantStudent/getAssistantFileName` | Yardımcı dosya adı |

### Tarama (Quiz/Exam)
| Endpoint | Açıklama |
|---|---|
| `/quiz/student/quizList` | Quiz listesi |

### Soru-Cevap (Q&A)
| Endpoint | Açıklama |
|---|---|
| `/qa/student/init` | Q&A başlatma |
| `/qa/student/addQuestion` | Soru ekleme |
| `/qa/student/deleteQuestion` | Soru silme |

### Duyuru (Announcement)
| Endpoint | Açıklama |
|---|---|
| `/announcement/edit/addAnnouncement` | Duyuru ekleme |
| `/announcement/edit/updateAnnouncement` | Duyuru güncelleme |
| `/announcement/edit/deleteAnnouncement` | Duyuru silme |
| `/announcement/edit/deleteFile` | Dosya silme |
| `/announcement/edit/deleteSurveyQuestion` | Anket sorusu silme |
| `/announcement/edit/getParticipantList` | Katılımcı listesi |

### Etkinlik (Event)
| Endpoint | Açıklama |
|---|---|
| `/event/edit/addEvent` | Etkinlik ekleme |
| `/event/edit/updateEvent` | Etkinlik güncelleme |
| `/event/edit/deleteEvent` | Etkinlik silme |
| `/event/edit/deleteFile` | Dosya silme |
| `/event/edit/getParticipantList` | Katılımcı listesi |

### Devamsızlık (Attendance)
| Endpoint | Açıklama |
|---|---|
| `/attendance/teacher/getAttendanceFiche` | Devamsızlık fişi |
| `/attendance/teacher/getAttendanceList` | Devamsızlık listesi |
| `/attendance/teacher/saveAttendanceList` | Devamsızlık kaydetme |
| `/attendance/teacher/notifyParent` | Veli bildirimi |
| `/attendance/teacher/sendAttendanceNotification` | Devamsızlık bildirimi |
| `/attendance/teacher/sendAttendeeNotification` | Katılımcı bildirimi |

### Günlük Defter (Daily Notebook)
| Endpoint | Açıklama |
|---|---|
| `/dailyNotebook/parent/dataInput` | Veli veri girişi |
| `/dailyNotebook/parent/getDailyNotebooks` | Veli günlük defterleri |
| `/dailyNotebook/parent/getDailyNotebookDetails` | Veli günlük detayı |
| `/dailyNotebook/teacher/addOrUpdateDailyNote` | Günlük not ekleme/güncelleme |
| `/dailyNotebook/teacher/addOrUpdateDailyInput` | Günlük veri ekleme/güncelleme |
| `/dailyNotebook/teacher/addOrUpdateDailyDescription` | Günlük açıklama ekleme/güncelleme |
| `/dailyNotebook/teacher/getDailyNotebooks` | Öğretmen günlük defterleri |
| `/dailyNotebook/teacher/getDailyNotebookGroups` | Günlük defter grupları |
| `/dailyNotebook/teacher/getParentInputs` | Veli verileri |
| `/dailyNotebook/teacher/getStudentInfo` | Öğrenci bilgisi |

### Randevu (Appointment)
| Endpoint | Açıklama |
|---|---|
| `/appointment/client/cancel` | Randevu iptal |
| `/appointment/client/create` | Randevu oluşturma |
| `/appointment/client/getEvents` | Randevu etkinlikleri |
| `/appointment/client/getHostHours` | Host saatleri |
| `/appointment/client/getType` | Randevu türü |
| `/appointment/client/hosts` | Host listesi |
| `/appointment/host/cancelAppointment` | Randevu iptal (host) |
| `/appointment/host/getClosedHours` | Kapalı saatler |
| `/appointment/host/getHours` | Saatler |
| `/appointment/host/loadEvents` | Etkinlikler |
| `/appointment/host/saveClosedHours` | Kapalı saatleri kaydet |

### Rehberlik (Consultancy)
| Endpoint | Açıklama |
|---|---|
| `/ConsultancyConversationList` | Görüşme listesi |
| `/ConsultancyConversationForm` | Görüşme formu |
| `/ConsultancyConversationDetail` | Görüşme detayı |
| `/ConsultancyConversationStudentList` | Öğrenci listesi |

### Etüt (Study Sessions)
| Endpoint | Açıklama |
|---|---|
| `/course/teacher/addEtude` | Etüt ekleme |
| `/course/teacher/updateEtude` | Etüt güncelleme |
| `/course/teacher/deleteEtude` | Etüt silme |
| `/course/teacher/etudeDetail` | Etüt detayı |
| `/course/teacher/etudeStudentSelectList` | Etüt öğrenci seçimi |
| `/course/teacher/loadStudyEtudeAll` | Tüm etütler |
| `/course/teacher/studyOtoStudentList` | Etüt öğrenci listesi |
| `/course/teacher/changeEtudeAttendee` | Etüt katılımcı değişikliği |
| `/course/teacher/changeStudyOtoAttendance` | Etüt devamsızlık değişikliği |
| `/course/teacher/sendAttendanceNotification` | Devamsızlık bildirimi |
| `/course/teacher/sendAttendeeNotification` | Katılımcı bildirimi |

### Hediye Puan (Gift Points)
| Endpoint | Açıklama |
|---|---|
| `/giftPoint/student/initialData` | Başlangıç verileri |
| `/giftPoint/student/requestGift` | Hediye talebi |
| `/giftPoint/student/studentList` | Öğrenci listesi |
| `/giftPoint/teacher/initialData` | Başlangıç verileri (öğretmen) |
| `/giftPoint/teacher/studentList` | Öğrenci listesi (öğretmen) |
| `/giftPoint/teacher/addStudentTransaction` | İşlem ekleme |
| `/giftPoint/sm/initialData` | Başlangıç verileri (SM) |
| `/giftPoint/sm/studentList` | Öğrenci listesi (SM) |
| `/giftPoint/sm/addStudentTransaction` | İşlem ekleme (SM) |
| `/giftPoint/sm/sendGift` | Hediye gönderme (SM) |

### Bireysel Çalışma (Unisel)
| Endpoint | Açıklama |
|---|---|
| `/unisel/student/register` | Kayıt |
| `/unisel/student/saveStudentUniselList` | Liste kaydetme |
| `/unisel/student/saveUniselProfile` | Profil kaydetme |
| `/unisel/student/studentDetail` | Öğrenci detayı |
| `/unisel/teacher/saveStudentUniselList` | Liste kaydetme (öğretmen) |
| `/unisel/teacher/studentDetail` | Öğrenci detayı (öğretmen) |

### SOK (Sosyal? Sokak?)
| Endpoint | Açıklama |
|---|---|
| `/sok/sm/list` | Liste |
| `/sok/sm/createOrUpdate` | Oluşturma/güncelleme |
| `/sok/sm/approve` | Onaylama |
| `/sok/sm/delete` | Silme |

### Rapor (Report)
| Endpoint | Açıklama |
|---|---|
| `/report/eventLog/init` | Başlatma |
| `/report/eventLog/report` | Rapor |
| `/report/eventLog/studentDetail` | Öğrenci detayı |

### İzin (Leave Request)
| Endpoint | Açıklama |
|---|---|
| `/hr/leaveRequest/init` | Başlatma |
| `/hr/leaveRequest/create` | Oluşturma |
| `/hr/leaveRequest/update` | Güncelleme |
| `/hr/leaveRequest/delete` | Silme |
| `/hr/leaveRequest/teacherCalender` | Öğretmen takvimi |

### Veri Okuma (Data Reader)
| Endpoint | Açıklama |
|---|---|
| `/dataReader/admin/getBranches` | Şube listesi |

### Kimlik Doğrulama (Auth)
| Endpoint | Açıklama |
|---|---|
| `/obsapi/auth/verifyUrl` | URL doğrulama |
| `/auth/admin/changeUser` | Kullanıcı değiştirme |
| `/auth/admin/getUsers` | Kullanıcı listesi |

### Öğrenci (Student)
| Endpoint | Açıklama |
|---|---|
| `/course/student/create` | Öğrenci oluşturma |
| `/course/student/delete` | Öğrenci silme |
| `/course/student/lesson` | Dersler |
| `/course/student/subject` | Konular |
| `/course/student/teacher` | Öğretmenler |

### Diğer
| Endpoint | Açıklama |
|---|---|
| `/place/autocomplete/json` | Yer arama (Google Places) |
| `/place/details/json` | Yer detayı |
| `/place/nearbysearch/json` | Yakın yer arama |

---

## Bizim Uygulamadaki (GokturkOBS) API Kullanımı

### Kullandığımız Endpoint'ler
| Endpoint | Açıklama | Dosya |
|---|---|---|
| `POST /pages/student/require/foodListAction.php` | Yemek listesi hash'i | foodList.swift |
| `GET /download.php?file=<hash>` | Yemek listesi PDF | foodList.swift |
| `GET /pages/student/profile.php` | Profil bilgileri | login.swift |
| `GET /studentPhoto.php` | Profil fotoğrafı | login.swift |
| `GET /pages/student/index.php` | Ders programı | anadosya.swift |
| `GET /pages/student/homework.php` | Ödevler | homework.swift |
| `GET /obsapi/homework/getHomeworkDetail?id=<id>` | Ödev detayı | homework.swift |
| `GET /pages/student/exams.php` | Sınavlar | exams.swift |
| `GET /pages/student/taramalar.php` | Taramalar | TaramalarView.swift |
| `GET /pages/student/attendance.php` | Devamsızlık | anadosya.swift |
| `GET /pages/student/messages.php` | Mesajlar | anadosya.swift |
| `GET /pages/student/announcements.php` | Duyurular | anadosya.swift |
| `GET /pages/student/events.php` | Etkinlikler | anadosya.swift |
| `GET /pages/student/teachers.php` | Öğretmenler | anadosya.swift |

### Kullanmadığımız (AK BİM'de var)
- Tüm `/course/`, `/homework/teacher/`, `/dailyNotebook/`, `/giftPoint/`, `/qa/`, `/quiz/`, `/exam/`, `/report/`, `/sok/`, `/unisel/`, `/hr/`, `/giftPoint/`, `/attendance/teacher/`, `/event/edit/`, `/announcement/edit/`, `/appointment/`, `/auth/admin/`, `/dataReader/` endpoint'leri

---

## Teknoloji Stack

### Bizim Uygulama (GokturkOBS)
- **Dil:** Swift 5.0
- **UI:** SwiftUI
- **Platform:** macOS, iOS, iPadOS (universal)
- **Minimum OS:** macOS 26.0, iOS 27.0
- **AI:** Foundation Models (Apple Intelligence, on-device)
- **PDF:** PDFKit
- **Cache:** JSON (CryptoKit SHA-256)
- **Fotoğraf:** URLSession, yemek.com API, TheMealDB, Wikimedia, Bing
- **Build:** Xcode 27, Swift 6 concurrency

### AK BİM OBS
- **Dil:** React Native (JavaScript)
- **Platform:** Android (APK), iOS (App Store)
- **Backend:** PHP (OBS sistemi)
- **AI:** Yok
- **Fotoğraf:** Yok
- **Cache:** Yok (her seferinde server'dan çeker)

---

## Özet

AK BİM OBS, 100+ API endpoint'i ile çok kapsamlı bir sistem. Öğrenci, öğretmen, veli, yönetici rolleri için ayrı arayüzler sunuyor. Bizim uygulama ise öğrenci odaklı, native macOS/iOS deneyimi sunuyor ve Apple Intelligence ile AI özellikleri ekliyor.

**Bizde olup AK BİM'de olmayan:**
- Apple Intelligence (on-device AI)
- Yemek fotoğrafı (recipe photos)
- macOS Native App (SwiftUI)
- Yemek listesi cache (JSON)
- Çoklu okul formatı desteği
- Fotoğraf fallback zinciri
- PDF Export/Yazdırma
- Ödev Kontrol & Kitap
- Yemek listesi özeti (AI cache)
- iOS/iPad/macOS universal

**AK BİM'de olup bizde olmayan:**
- Rehberlik/PDR, Etüt, Servis, Veli modülü, Anket, Gifted, Soru bankası, Günlük defter, İzin talepleri, Muhasebe, Galeri, Dosya yükleme, Kamera, Konum, Push notification, Takvim, Dijital ödev, Teacher daily notebook, Parent daily notebook, General accounting, Teacher DBS dashboard

---

*Son güncelleme: 24 Kasım 2026*
*Toplam API endpoint (AK BİM): 100+*
*Toplam özellik (GokturkOBS): 20+ ana özellik*