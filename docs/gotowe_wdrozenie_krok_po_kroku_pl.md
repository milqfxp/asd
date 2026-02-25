# Gotowe wdrożenie krok po kroku (dla laika)

Ten poradnik prowadzi Cię od zera do działającego środowiska: **Portainer + Frigate + Dashboard + MQTT**.
To jest realny „starter”, który możesz uruchomić na swoim sprzęcie i potem rozbudować o tablice/twarze/Insert GT.

Pełna wersja pod ZimaOS (NAS): `docs/zimaos_wdrozenie_pelne_pl.md`.

## 0) Co będziesz mieć po zakończeniu
- Portainer: `https://IP_SERWERA:9443`
- Nginx Proxy Manager: `http://IP_SERWERA:81`
- Frigate: `http://IP_SERWERA:5000`
- Dashboard (Homepage): `http://IP_SERWERA:3000`

## 1) Przygotowanie systemu (jednorazowo)
## 1a) Jeśli masz Windows i nie masz lokalnego repo

1. Pobierz repo jako ZIP (Code → Download ZIP) i rozpakuj na Windows.
2. Otwórz PowerShell w folderze rozpakowanego repo.
3. Wyślij starter na NAS:

```powershell
scp -r .\deploy\nas-ai <user>@<IP_ZIMAOS>:/DATA/AppData/
```

Dalej kontynuuj na NAS przez SSH.

Na maszynie z ZimaOS/Linux uruchom:

```bash
docker --version
docker compose version
nvidia-smi
```

Jeśli `nvidia-smi` działa, GPU jest gotowe.

## 2) Skopiuj gotowy starter
W tym repo masz gotowca w folderze `deploy/nas-ai/`.

Przejdź do niego:

```bash
cd deploy/nas-ai
cp .env.example .env
chmod +x ./scripts/*.sh
```

> Po kopiowaniu plików na NAS prawa wykonywania mogą się zgubić — dlatego od razu dodaj `chmod +x ./scripts/*.sh`.

## 3) Uzupełnij konfigurację (.env)
Edytuj plik `.env` i ustaw:
- `TZ`
- `FRIGATE_RTSP_PASSWORD`

Następnie edytuj `frigate/config.yml` i w sekcji `cameras.wjazd.ffmpeg.inputs.path` wpisz pełny RTSP z kamery.

Przykład URL:

```text
rtsp://admin:TwojeHaslo@192.168.1.50:554/Streaming/Channels/101
```

## 4) Uruchom cały stack

```bash
docker compose up -d
```

Sprawdź status:

```bash
docker compose ps
```

## 5) Pierwsze logowanie
1. Portainer: wejdź na `https://IP_SERWERA:9443` i ustaw hasło admina.
2. NPM: `http://IP_SERWERA:81` (domyślnie przy pierwszym uruchomieniu wymusi zmianę danych).
3. Frigate: `http://IP_SERWERA:5000` — sprawdź czy kamera „wjazd” pokazuje obraz.

## 6) Co zrobić, gdy kamera nie działa
1. Sprawdź RTSP poza Frigate:

```bash
ffprobe "rtsp://user:haslo@IP:554/Streaming/Channels/101"
```

2. Podejrzyj logi Frigate:

```bash
docker compose logs -f frigate
```

3. Jeśli obraz jest niestabilny, zmniejsz `detect.fps` albo rozdzielczość w `frigate/config.yml`.

## 7) Backup (minimum)
Codzienny backup katalogu `deploy/nas-ai/data`.

Przykład ręczny:

```bash
tar -czf nas-ai-backup-$(date +%F).tar.gz data/
```

## 8) Aktualizacja kontenerów

```bash
docker compose pull
docker compose up -d
```

## 9) Kolejne kroki rozbudowy
Po stabilnym działaniu tego startera idziesz dalej:
1. ANPR/tablice,
2. Rozpoznawanie twarzy,
3. Integracja z Insert GT,
4. Spięcie wszystkiego w jeden panel operacyjny.

Szczegółowy roadmap: `docs/nas_ai_project_plan_pl.md`.
