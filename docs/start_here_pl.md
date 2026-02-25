# Start tutaj: jak uruchomić projekt krok po kroku (dla początkującego w Codex)

Ten dokument to praktyczny "first run" dla osoby, która nigdy nie używała Codex.

## 1) Czym jest Codex w tym procesie
Codex traktuj jako asystenta, który:
- rozpisuje kolejne kroki,
- przygotowuje pliki konfiguracyjne (np. `docker-compose.yml`),
- tłumaczy błędy i proponuje poprawki,
- pomaga walidować każdy etap.

Najprościej: Ty uruchamiasz komendy, a Codex prowadzi Cię etapami.

## 2) Co przygotować przed startem (Twoja maszyna)
- Komputer z ZimaOS (albo Linux + Docker).
- Działający Docker i Portainer.
- Co najmniej 1 kamera IP z RTSP/ONVIF.
- Dysk na nagrania i snapshoty.

## 3) Minimalny przepływ pracy z Codex
1. Otwórz katalog projektu.
2. Poproś Codex o "Etap 0" i wykonuj komendy 1:1.
3. Po każdym etapie poproś o checklistę walidacji i test „go/no-go”.
4. Dopiero po zaliczeniu checkpointu przejdź do następnego etapu.

## 4) Etap 0 — co konkretnie zrobić teraz
Zgodnie z roadmapą (`nas_ai_project_plan_pl.md`) zacznij od fundamentu:
- uruchom Docker/Portainer,
- utwórz wolumeny danych,
- skonfiguruj reverse proxy,
- dodaj backup.

### Przykładowa struktura katalogów
```bash
mkdir -p ~/nas-ai/{app/config,app/db,media/recordings,media/snapshots,backups}
```

### Szybka walidacja środowiska
```bash
docker --version
docker compose version
nvidia-smi
```

Jeśli `nvidia-smi` nie działa, najpierw napraw sterownik GPU i runtime NVIDII, potem przechodź dalej.

## 5) Etap 1 — pierwszy "działający kawałek"
Cel: podpiąć 1 kamerę i zobaczyć eventy.

- postaw NVR (np. Frigate),
- dodaj pojedynczy strumień RTSP,
- potwierdź, że eventy zapisują się w czasie rzeczywistym,
- sprawdź dzień/noc i jakość detekcji.

## 6) Jak rozmawiać z Codex, żeby iść szybko
Używaj krótkich, jednoznacznych promptów, np.:
- "Przygotuj Etap 0 dla ZimaOS i wygeneruj checklistę odbioru".
- "Daj mi docker-compose dla Frigate pod 1 kamerę RTSP i GTX 1660 Super".
- "Zrób testy po wdrożeniu i wypisz, co poprawić przed Etapem 2".

## 7) Co dalej po starcie
Kiedy Etap 0 i 1 są stabilne, przechodzisz dalej wg roadmapy:
- Etap 2: ANPR/tablice,
- Etap 3: twarze,
- Etap 4: Insert GT,
- Etap 5: finalny dashboard i automatyzacje.

Powiązany dokument główny: `docs/nas_ai_project_plan_pl.md`.
