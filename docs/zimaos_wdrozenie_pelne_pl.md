# ZimaOS (NAS): pełne wdrożenie krok po kroku — gotowe rozwiązanie

## 0) Najważniejsze: gdzie są pliki i co jeśli masz Windows

To, że rozmawiasz w przeglądarce z Codex, **nie oznacza**, że pliki są automatycznie na Twoim NAS.
Musisz je najpierw pobrać na komputer (Windows), a potem wysłać na ZimaOS.

Masz 2 drogi:
1. **Masz lokalne repo na Windows** (np. sklonowane z GitHub) → kopiujesz `deploy/nas-ai` na NAS.
2. **Nie masz repo** → pobierasz ZIP repo i wypakowujesz go na Windows, potem kopiujesz folder na NAS.

### Windows + brak repo (najprościej)
1. Wejdź na stronę repo w przeglądarce.
2. Kliknij **Code → Download ZIP**.
3. Rozpakuj ZIP, np. do `C:\Users\<TY>\Downloads\repo`.
4. Otwórz PowerShell w folderze repo i wykonaj:

```powershell
scp -r .\deploy\nas-ai <user>@<IP_ZIMAOS>:/DATA/AppData/
```

### Windows + masz Git
Jeśli masz zainstalowany Git:

```powershell
git clone <URL_REPO>
cd <NAZWA_REPO>
scp -r .\deploy\nas-ai <user>@<IP_ZIMAOS>:/DATA/AppData/
```

---

Poniżej masz **kompletną instrukcję dla laika** pod ZimaOS. Nie jest to lista "coś kiedyś" — to gotowy proces: kopiujesz pliki, uruchamiasz kontenery i sprawdzasz efekt.

> Zakładany cel: działający stack `Portainer + Nginx Proxy Manager + Frigate + Mosquitto + Homepage` jako baza pod ANPR/twarze/Insert GT.

---

## 1) Co przygotować na ZimaOS (jednorazowo)

1. **Dostęp do panelu ZimaOS** w przeglądarce.
2. **Włącz Docker** w ZimaOS (jeśli nie jest aktywny).
3. **Włącz SSH** w ZimaOS (Ustawienia → Dostęp zdalny / SSH).
4. Z komputera lokalnego połącz się:

```bash
ssh <user>@<IP_ZIMAOS>
```

5. Sprawdź narzędzia:

```bash
docker --version
docker compose version
nvidia-smi
```

Jeśli `nvidia-smi` nie działa, popraw sterownik NVIDIA w systemie hosta przed dalszymi krokami.

---

## 2) Wgraj gotowy starter na ZimaOS

Masz gotowca w repo: `deploy/nas-ai/`.

### Opcja A (najprościej): przez `scp`
Uruchom na swoim komputerze lokalnym (tam gdzie jest repo):

```bash
scp -r deploy/nas-ai <user>@<IP_ZIMAOS>:/DATA/AppData/
```

Po zalogowaniu SSH na ZimaOS:

```bash
cd /DATA/AppData/nas-ai
cp .env.example .env
chmod +x ./scripts/*.sh
```

> Po kopiowaniu plików na NAS prawa wykonywania mogą się zgubić — dlatego od razu dodaj `chmod +x ./scripts/*.sh`.

### Opcja B: przez menedżer plików ZimaOS
- Utwórz folder `/DATA/AppData/nas-ai`
- Wgraj do niego całą zawartość `deploy/nas-ai`
- Potem przez terminal wykonaj `cp .env.example .env`

---

## 3) Uzupełnij konfigurację (obowiązkowe)

Edytuj `.env`:

```bash
nano /DATA/AppData/nas-ai/.env
```

Ustaw minimum:
- `TZ=Europe/Warsaw`
- `FRIGATE_RTSP_PASSWORD=<mocne_haslo>`
- `PUID` i `PGID` (zwykle `1000`)

Edytuj kamerę w `frigate/config.yml`:

```bash
nano /DATA/AppData/nas-ai/frigate/config.yml
```

Podmień adres:

```text
rtsp://admin:TwojeHaslo@IP_KAMERY:554/Streaming/Channels/101
```

---

## 4) Preflight (sprawdzenie przed startem)

W katalogu stacka uruchom:

```bash
cd /DATA/AppData/nas-ai
./scripts/preflight_zimaos.sh
```

To sprawdzi Docker, compose, GPU i poprawność składni compose.

---

## 5) Start całego rozwiązania

```bash
cd /DATA/AppData/nas-ai
docker compose up -d
```

Status:

```bash
docker compose ps
```

Logi (w razie problemu):

```bash
docker compose logs -f frigate
docker compose logs -f portainer
docker compose logs -f npm
```

---

## 6) Pierwsze uruchomienie usług (UI)

Po starcie wejdź w przeglądarce:

- Portainer: `https://IP_ZIMAOS:9443`
- Nginx Proxy Manager: `http://IP_ZIMAOS:81`
- Frigate: `http://IP_ZIMAOS:5000`
- Homepage: `http://IP_ZIMAOS:3000`

Co sprawdzić:
1. Portainer: ustaw hasło admina.
2. Frigate: czy kamera "wjazd" pokazuje obraz i eventy.
3. Homepage: czy widzisz kafelki usług.

---

## 7) Jak uruchomić to z GUI ZimaOS (bez CLI)

Jeśli chcesz przez GUI (Apps/Containers):
1. Utwórz nową aplikację typu **Compose / Custom stack**.
2. Wklej `docker-compose.yml` z `deploy/nas-ai/docker-compose.yml`.
3. Dodaj plik `.env` i katalogi mapowań zgodnie z compose.
4. Deploy/Start.

CLI jest po prostu łatwiejsze i szybsze na pierwsze uruchomienie.

---

## 8) Backup i aktualizacje (operacyjnie)

Backup ręczny:

```bash
cd /DATA/AppData/nas-ai
./scripts/backup_nas_ai.sh
```

Aktualizacja obrazów:

```bash
cd /DATA/AppData/nas-ai
docker compose pull
docker compose up -d
```

---

## 9) Najczęstsze problemy i szybkie fixy

### A) Frigate nie widzi kamery
- sprawdź RTSP poza Frigate:

```bash
ffprobe "rtsp://user:haslo@IP:554/Streaming/Channels/101"
```

- jeśli timeout: problem sieci, hasła lub portu kamery.

### B) Frigate działa, ale bez GPU
- `nvidia-smi` musi działać na hoście,
- sprawdź czy Docker ma wsparcie GPU,
- w compose zostawione jest `gpus: all`.

### C) Porty zajęte
Jeśli port 80/443/81/5000/9000/9443/3000 jest zajęty, zmień mapowanie po lewej stronie `HOST:CONTAINER`, np. `8081:81`.

---

## 10) Co dalej (kolejny etap po stabilizacji)

Kiedy ten starter działa stabilnie minimum 48h:
1. dokładamy ANPR (tablice),
2. dokładamy face recognition,
3. dopinamy konektor Insert GT,
4. robimy wspólny panel operacyjny i reguły automatyzacji.

Powiązane materiały:
- start dla początkującego: `docs/start_here_pl.md`
- plan etapowy: `docs/nas_ai_project_plan_pl.md`
- szybki starter: `docs/gotowe_wdrozenie_krok_po_kroku_pl.md`
