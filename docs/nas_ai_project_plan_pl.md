# Plan realizacji etapowej: NAS + CCTV AI (ANPR + twarze + Insert GT)

## Cel
> Nowy? Zobacz szybki onboarding: `docs/start_here_pl.md`.

Zrealizować rozwiązanie działające na ZimaOS (Docker/Portainer), które:
1. pobiera obraz z kamer IP (ONVIF/RTSP),
2. odczytuje tablice rejestracyjne,
3. wykonuje analizę i rozpoznawanie twarzy,
4. umożliwia przypisanie twarzy i pojazdów do osoby,
5. wyszukuje historię serwisową po rejestracji w Insert GT / Serwis GT,
6. prezentuje wszystko na jednym dashboardzie.

---

## Etap 0 — przygotowanie środowiska (foundation)

### Zakres
- Instalacja i aktualizacja ZimaOS.
- Włączenie Docker + Portainer.
- Konfiguracja wolumenów danych:
  - `media/recordings` (nagrania),
  - `media/snapshots` (zrzuty),
  - `app/db` (baza),
  - `app/config` (konfiguracje).
- Konfiguracja reverse proxy (np. Nginx Proxy Manager) i podstawowych kont użytkowników.
- Ustalenie polityki backupu (np. codzienny backup DB + konfiguracji).

### Kryteria ukończenia
- Wszystkie kontenery bazowe uruchamiają się po restarcie hosta.
- Jest działający backup i test odtworzenia konfiguracji.

### Checkpoint
- Sprawdzenie stabilności usług przez 24h (brak restart loop i błędów krytycznych).

---

## Etap 1 — ingest kamer i zdarzenia wideo

### Zakres
- Podpięcie 1–2 kamer po RTSP/ONVIF.
- Wdrożenie NVR (rekomendacja: Frigate) i konfiguracja detekcji ruchu/obiektów.
- Rejestrowanie eventów z metadanymi: czas, kamera, typ zdarzenia.

### Kryteria ukończenia
- Dashboard pokazuje aktywne kamery i ostatnie zdarzenia.
- Eventy zapisują się do bazy i można je filtrować po czasie/kamerze.

### Checkpoint
- Test dzienny i nocny: poprawna detekcja przy różnym oświetleniu.

---

## Etap 2 — ANPR/LPR (tablice rejestracyjne)

### Zakres
- Dodanie usługi rozpoznawania tablic (ANPR) z pipeline:
  - detekcja pojazdu,
  - crop tablicy,
  - OCR,
  - zapis wyniku (tekst + confidence + obraz).
- Deduplikacja odczytów (np. okno czasowe 10–30 s).
- Widok wyszukiwarki po numerze rejestracyjnym.

### Kryteria ukończenia
- Skuteczność odczytu w warunkach dziennych na poziomie akceptowalnym operacyjnie.
- Możliwość ręcznej korekty błędnego OCR z dashboardu.

### Checkpoint
- Raport skuteczności: precision/recall dla próbki testowej (min. 100 zdarzeń).

---

## Etap 3 — rozpoznawanie twarzy

### Zakres
- Uruchomienie serwisu face recognition (np. CompreFace/DeepFace).
- Rejestr osób i embeddingów twarzy.
- Przypisywanie twarzy do osoby w panelu administracyjnym.
- Powiązanie „osoba ↔ pojazdy” (relacja wiele-do-wielu).

### Kryteria ukończenia
- Dla wykrytej twarzy system zwraca listę kandydatów z confidence.
- Administrator może zatwierdzić/odrzucić dopasowanie.

### Checkpoint
- Test błędów typu false positive i false negative na danych z realnej kamery.

---

## Etap 4 — integracja Insert GT / Serwis GT

### Zakres
- Stworzenie konektora integracyjnego (mikroserwis API):
  - wejście: numer rejestracyjny,
  - wyjście: historia prac serwisowych i dane pojazdu.
- Cache wyników (TTL) dla ograniczenia obciążenia systemu źródłowego.
- Logowanie zapytań i obsługa timeout/retry.

### Kryteria ukończenia
- Dla znalezionej rejestracji dashboard pokazuje historię serwisową.
- Integracja działa stabilnie i nie blokuje głównego systemu przy błędach źródła.

### Checkpoint
- Testy odporności: łączność chwilowo niedostępna, wolne odpowiedzi, brak rekordu.

---

## Etap 5 — finalny dashboard i automatyzacje

### Zakres
- Jednolity dashboard (kamery, tablice, twarze, osoby, pojazdy, serwis).
- Alerty i automatyzacje:
  - nowa nieznana tablica,
  - osoba nieznana,
  - wejście pojazdu przypisanego do konkretnej osoby.
- Role i uprawnienia (operator/admin).
- Retencja danych + harmonogram archiwizacji.

### Kryteria ukończenia
- Operator wykonuje pełny scenariusz bez użycia konsoli.
- Dane historyczne są wyszukiwalne i zgodne z polityką retencji.

### Checkpoint
- Odbiór UAT na scenariuszach biznesowych.

---

## Wspólna checklista jakości dla każdego etapu
- [ ] Monitoring kontenerów i zasobów (CPU/GPU/RAM/dysk).
- [ ] Centralne logowanie i podstawowe alerty błędów.
- [ ] Kopie zapasowe + test odtworzenia.
- [ ] Dokumentacja konfiguracji i runbook awaryjny.
- [ ] Weryfikacja bezpieczeństwa (hasła, dostęp zdalny, TLS).

## Wymogi prawne i bezpieczeństwo (RODO)
- Dane biometryczne i tablice rejestracyjne traktować jako dane wrażliwe operacyjnie.
- Wdrożyć podstawę prawną przetwarzania, retencję, audyt dostępu i procedurę usuwania danych.
- W dashboardzie dodać mechanizmy: maskowanie danych, role, pełny audit log.

## Proponowana kolejność realizacji (MVP → produkcja)
1. Etap 0
2. Etap 1
3. Etap 2
4. Etap 3
5. Etap 4
6. Etap 5

To pozwala najpierw potwierdzić stabilność i jakość detekcji, a dopiero potem dokładać integracje biznesowe.
