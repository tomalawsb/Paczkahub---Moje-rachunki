# PaczkaHub 1.0 v25.11.26.0924 — przekazanie (GLS bezpośrednio, z siatką bezpieczeństwa)

**Data:** 25.11.2026 · **versionName:** `1.0 v25.11.26.0924` · **versionCode:** `263290924` · **DB:** v9 (bez migracji)
**Pliki:** `GROK\PaczkaHub-1.0_v25.11.26.0924.apk` i `GROK\PaczkaHub-1.0_v25.11.26.0924-src.zip`.
**Opis:** `docs/DOKUMENTACJA-TECHNICZNA-1.0.md` (rozdz. 2a), `docs/ZMIANY-1.0.md`, `docs/TEST-1.0-PRZEWOZNICY.md`.

Stan:
* GLS jest sprawdzany z nieoficjalnego publicznego źródła (decyzja właściciela).
* Przy każdym problemie paczka zostaje z e-mailami. Po 3 błędach bezpiecznik wyłącza GLS na 24 h.
* Ustawienia mają przełącznik GLS. Maile GLS z 11-cyfrowym numerem są importowane.
* JUnit 218/218.

Otwarte:
* (a) zapis kodu pocztowego z maili GLS, czyli pełna historia (migracja DB v10, ADD COLUMN),
* (b) nagranie pozytywnej odpowiedzi GLS przy najbliższej paczce,
* (c) przed Play: ryzyko prawne nieoficjalnego źródła GLS,
* (d) reszta jak w sekcji 1.0 v25.11.26.0907 poniżej.

---

# PaczkaHub 1.0 v25.11.26.0907 — przekazanie (śledzenie bezpośrednio u przewoźników)

**Data:** 25.11.2026 · **versionName:** `1.0 v25.11.26.0907` · **versionCode:** `263290907` · **DB:** v9
**Pliki wydania:** `E:\Programy\Dropbox\Wszystko\Prace\Tomek\Python\PaczkaHub\GROK\PaczkaHub-1.0_v25.11.26.0907.apk` i `…-src.zip`.
**Dokumenty:** `docs/DOKUMENTACJA-TECHNICZNA-1.0.md`, `docs/ZMIANY-1.0.md` (raport zmian), `docs/TEST-1.0-PRZEWOZNICY.md` (raport z testów).

Stan:
* InPost i Poczta Polska są sprawdzane bezpośrednio z telefonu; DHL także, jeśli użytkownik poda własny klucz.
* Allegro idzie przez serwer. DPD/GLS/UPS/ORLEN są śledzone z e-maili.
* Każda paczka ma jedno źródło. Działa backoff, archiwum i karta źródła w szczegółach.
* JUnit 192/192, w tym 6 testów na żywo. Podpis bez zmian.

**Jak kontynuować:**
1. Budowanie: `build.cmd` / `build.ps1 -Tryb Sprawdz -BezZip` (testy + lint) albo `-Tryb Release` (APK + ZIP do GROK).
2. Testy na żywo: przed budowaniem `set PACZKAHUB_LIVE=1`.
3. Otwarte sprawy:
   * (a) parser poczty nie przyjmuje numerów PX… ani 20-cyfrowych DHL,
   * (b) pozytywna odpowiedź PP do nagrania przy najbliższej aktywnej paczce (zastąpi syntetyczną),
   * (c) decyzja o nieoficjalnym endpoincie GLS,
   * (d) **przed Play: regulaminy i limity InPost ShipX i PP „Sledzenie”**,
   * (e) test na telefonie: klucz DHL w Keystore, aktualizacja z 1.6.1.
4. Kopia źródeł 1.6.1 sprzed zmian: `D:\Users\Admin\BuildEnvironments\PaczkaHub\backup\PaczkaHub-1.6.1-oryginal-20261125-0847.zip`.

Punkty audytu 1.6.1 poniżej pozostają w mocy. Punkt 8 (pomiar zapytań) częściowo rozwiązuje to, że InPost i PP nie obciążają już Cloudflare.

---

# PaczkaHub 1.6.1 — raport przekazania (QR i oszczędna synchronizacja)

**Data:** 25.11.2026  
**Baza tej poprawki:** `Python/PaczkaHub/Wspólne/PaczkaHub-1.6.1-pelny-kod-zrodlowy/PaczkaHub-1.6.1-kod-zrodlowy.zip` (archiwum źródłowe z 25.11.2026).  
**Status:** punkty 1, 2 i 7 wdrożone w źródłach; punkt 7 wymaga niezależnej weryfikacji przez kolejnego programistę na Androidzie. Punkty 3–6 oraz 8–12 pozostają otwarte. Nie wydano nowego APK. Baza: wskazany ZIP 1.6.1 z nałożoną kumulacyjną poprawką marginesu QR (zawiera także rozpoznawanie ORLEN). W tej iteracji zmieniono wyłącznie synchronizację i jej opis w ustawieniach.

## 1. Podsumowanie stanu i priorytety

| Nr | Priorytet | Zadanie z audytu | Stan |
|---|---|---|---|
| 1 | Wysoki | Rozpoznawanie ORLEN po nazwie punktu odbioru, również dla starszych rekordów | **WDROŻONE W ŹRÓDŁACH — 12/12 nowych testów JVM** |
| 2 | Wysoki | Margines QR: zwiększenie z 1 do 4 modułów (quiet zone) | **WDROŻONE W ŹRÓDŁACH — 12/12 prób parametrów; test bitmapy oczekuje** |
| 3 | Wysoki | Walidacja oryginalnego QR i awaryjne generowanie, gdy obraz jest uszkodzony | **NIEWDROŻONE** |
| 4 | Średni | Możliwość ponowienia/resetowania testu QR wybranego przewoźnika | **NIEWDROŻONE** |
| 5 | Średni | Weryfikacja rzeczywistych formatów QR innych przewoźników oraz wariantów usług ORLEN | **NIEWDROŻONE** |
| 6 | Niski (przed publikacją) | Uzupełnienie polityki prywatności i danych kontaktowych | **NIEWDROŻONE** |
| 7 | Wysoki | Poczta niezależna od aktywności API; brak żądań Cloudflare, gdy nie ma przesyłek do sprawdzenia | **WDROŻONE W ŹRÓDŁACH — 10/10 prób JVM; niezależna weryfikacja wymagana** |
| 8 | Wysoki (przed publikacją) | Pomiar realnej liczby żądań i zużycia limitów Cloudflare/D1/API przewoźników | **NIEWDROŻONE** |
| 9 | Średni | Audyt cache, grupowania, limitów na instalację i ochrony globalnego budżetu API | **NIEWDROŻONE jako dalsza optymalizacja** |
| 10 | Średni (przed publikacją) | Rozważenie podziału FREE/PRO; maksymalnie local-first, bez reklam przy odbiorze | **NIEWDROŻONE — decyzja biznesowa** |
| 11 | Wysoki (przed publikacją) | Weryfikacja Google OAuth, polityki Gmail i gotowości dystrybucji Google Play | **NIEZWERYFIKOWANE w tej iteracji** |
| 12 | Średni | Sprawdzenie efektywnej częstotliwości poczty w tle (JobScheduler, Doze, checkpointy i powiadomienia) | **DO WERYFIKACJI** |

Punkt 1 dotyczy wyłącznie fizycznego operatora używanego do wyboru schematu i klucza testów QR. Nie zmieniono klasyfikacji przesyłek w innych częściach aplikacji, nazwy wyświetlanej w UI, trackingu, parsera poczty ani zapisów w bazie. Punkty 1 i 2 są opisane historycznie poniżej; nową zmianę nr 7 opisuje sekcja 10. Punkty 3–6 i 8–12 nie zostały wdrożone jako nowe zmiany.

## 2. Zgłoszenie i stan odziedziczony z wersji 1.6.1

Użytkownik zgłosił nieudany odczyt lokalnego QR przy automacie ORLEN. Przesyłka pochodziła z Allegro Delivery. Mail zawierał osobno sześciocyfrowy kod odbioru, numer telefonu i nazwę punktu „Automat ORLEN Paczka”. W poprzedniej pracy oryginalny QR z dostarczonego zrzutu został odczytany przy użyciu OpenCV: zawierał sześć cyfr bez spacji, średnika, telefonu i numeru przesyłki. Nie powielamy rzeczywistych danych odbioru.

Przykład syntetyczny: PIN `012 345`, telefon `600 111 222`.
- 1.6.0: `012345;600111222`, jeśli dostępny był telefon.
- 1.6.1: dla rozpoznanego ORLEN `012345`, schemat `code`, wersja generatora 2. Nieprawidłowy lub brakujący sześciocyfrowy PIN nie pozwala generować lokalnego QR ORLEN; nie zastępuje go numer przesyłki.
- 1.6.1 przed niniejszą poprawką: starszy rekord ALLEGRO_ONE/UNKNOWN bez prawidłowego `allegroCarrierId`, ale z nazwą punktu ORLEN, nadal wybierał `code_phone` v1.
- 1.6.1 po niniejszej poprawce: taki rekord wybiera ORLEN / `code` / 2, czyli `012345`.

Wersja 1.6.1 już zapewnia pierwszeństwo oryginalnego obrazu QR z e-maila i rozróżnia wyniki testów według operatora, schematu i wersji generatora. Nie potwierdzono jeszcze fizycznej skuteczności QR v2 dla wszystkich automatów ani wariantów usług ORLEN. Jeden przykład oryginalnego QR nie stanowi pełnej specyfikacji.

## 3. Zakres wcześniejszej zmiany nr 1 i lokalizacja

Jedyny zmieniony plik produkcyjny: `app/src/main/java/pl/paczkahub/qr/QrGenerator.java`.

- Linia 25: import `java.util.regex.Pattern`.
- Linie 51–53: skompilowany wzorzec nazw punktów ORLEN. Rozpoznaje m.in. „ORLEN Paczka”, „ORLENPaczka”, „Automat ORLEN”, „Punkt odbioru: ORLEN Paczka”, „Automat paczkowy ORLEN Paczka”; bez rozróżniania wielkości liter; obsługa zwykłych i Unicode odstępów.
- Linie 84–98: metoda `physicalCarrier(Parcel p)`. Najpierw respektuje prawidłowy jawny `allegroCarrierId`; następnie konkretny zapisany operator inny niż UNKNOWN/ALLEGRO_ONE; dopiero przy ogólnym ALLEGRO_ONE, UNKNOWN lub null korzysta z `pickupPoint`. Przy braku jednoznacznej nazwy zachowuje dotychczasowy operator.
- Linia 238 (po poprawce nr 2): aktualizacja informacji o sposobie wyznaczania klucza testu w `openQuestions()` (raport TXT/JSON).
- `tests/OrlenPickupPointRegressionTest.java`: nowy, osobny plik 12 testów regresji, automatycznie uwzględniany przez istniejące `sourceSets.test.java.srcDirs += '../tests'`.

**Decyzja projektowa:** nie nadpisujemy jawnego identyfikatora ani innego konkretnego przewoźnika na podstawie tekstu punktu. Sama wzmianka „ORLEN”, np. adres stacji paliw albo inny automat obok ORLEN, nie wystarcza. Dopasowanie zaczyna się od nazwy punktu (dopuszcza typowe prefiksy), aby ograniczyć fałszywe przypisania na podstawie opisów lokalizacji. Nietypowe nazwy lub sprzeczne jawne dane nie są automatycznie naprawiane; można rozbudować regułę po zebraniu rzeczywistych przykładów. ALLEGRO_ONE bez jawnego identyfikatora jest traktowany jako potencjalnie ogólny rekord, także jeśli historyczna flaga `carrierConfirmed` ma wartość true.

Nie zmieniono `plan()` ani formatu ORLEN v2, więc `ALGORITHM_VERSION=2` pozostaje bez zmian. Nie zmieniono też `versionName 1.6.1` / `versionCode 26`: użytkownik zamówił pojedynczą poprawkę do źródeł, nie nowe wydanie. Przed odrębnym wydaniem można nadać wersję 1.6.2 i kolejny versionCode, uzgadniając to z użytkownikiem i aktualnym stanem wydań.

## 4. Dane i kompatybilność wcześniejszych poprawek QR

- Rozpoznawanie odbywa się przy odczycie rekordu; nie trzeba ponownie importować poczty ani modyfikować SQLite. Istniejące przesyłki z zachowanym `pickupPoint` zyskują właściwy plan QR.
- `PackageDetailActivity.storedQrResult()` pobiera wynik według `carrierKey`, `schemeId`, `algorithmVersion` aktualnego planu. Starsza negatywna próba ALLEGRO_ONE/code_phone/1 nie blokuje ORLEN/code/2. Już zapisana negatywna próba ORLEN/code/2 nadal obowiązuje (reset to osobne zadanie nr 4).
- Wszystkie inne jawnie wskazane lub konkretnie zapisane typy przewoźnika zachowują dotychczasowy sposób generowania. Oryginalny QR nadal ma pierwszeństwo.
- Bez zmian w bazie, danych paczek, kontach, archiwizacji, Gmail/IMAP, synchronizacji, OAuth, API, backendzie, konfiguracji podpisu oraz identyfikatorze `pl.paczkahub.app`.

## 5. Historyczna weryfikacja poprawki nr 1 z 25.11.2026

| Sprawdzenie | Wynik |
|---|---|
| Nowy zestaw 12 testów na bazowej wersji 1.6.1 | 4 zaliczone, 8 niezaliczonych: potwierdzenie regresji |
| Ten sam zestaw po poprawce | **12/12 zaliczonych** |
| Powtórzone wcześniejsze sprawdzenia generatora i parsera | **19/19 zaliczonych** |
| Kompilacja wydzielonych rzeczywistych klas Java (`javac --release 17`) | ZALICZONA |
| Pełne Gradle/JUnit/Robolectric, Android/SQLite i renderer ZXing | NIEURUCHOMIONE w tej sesji |
| Nowy APK, podpis i test aktualizacji | NIEWYKONANE |
| Próba w rzeczywistym automacie ORLEN | NIEWYKONANA |

Lokalny przebieg JVM używa minimalnych atrap brakujących bibliotek Android/ZXing/org.json oraz adnotacji i asercji JUnit, z prostym runnerem refleksyjnym dla rzeczywistych 12 metod testowych. Atrapy renderera i JSON nie były wywoływane. To sprawdzenie rzeczywistego kodu wyboru planu, a nie pełne uruchomienie Gradle. Wcześniejsze 19 sprawdzeń wykonano osobnym istniejącym programem Smoke. Zapis wyników: `docs/TEST-ORLEN-PUNKT-1.6.1.txt`. Atrapy nie wchodzą do projektu ani ZIP-a.

W poprzednim audycie raportowano 30/30 testów serwera i kompilację TypeScript. Backend nie był zmieniany ani ponownie testowany w tej sesji. W katalogu bazowym istnieje APK 1.6.1, ale nie zawiera niniejszej poprawki; nie weryfikowano jego podpisu ani pełnej zgodności z aktualnym kodem.

## 6. Poprawka nr 2 — margines QR (WDROŻONA W ŹRÓDŁACH)

- `app/src/main/java/pl/paczkahub/qr/QrGenerator.java`, metoda `render()`, linie 217–218: parametr ZXing `EncodeHintType.MARGIN` zmieniono z 1 na 4 moduły. Biała strefa dotyczy wszystkich lokalnie generowanych QR, nie wyłącznie ORLEN. Rozmiar bitmapy, minimum 128 px, UTF-8, poziom korekcji M, czarne moduły i białe tło pozostają bez zmian.
- Linia 239: zaktualizowano opis w `openQuestions()`, który trafia do eksportów raportów.
- `tests/QrQuietZoneRegressionTest.java`: trzy testy Robolectric/ZXing dla PIN-u z zerem, kodu z telefonem i numeru przesyłki. Każdy sprawdza cztery rozmiary (64, 128, 240, 480 px; 64 jest podnoszone do 128), oblicza rzeczywisty rozmiar modułu na podstawie surowej macierzy ZXing, sprawdza białą strefę z czterech stron i dekoduje bitmapę do identycznego payloadu. Testy dodano, ale NIE URUCHOMIONO ich tutaj.
- Przegląd statyczny `PackageDetailActivity.java`, linie 439, 454–478: renderer wywoływany z `dp(240)`, ImageView ma `FIT_CENTER`, padding 12 dp i wysokość 220 dp. Nie znaleziono jawnego przycinania bitmapy. Nie zmieniano UI. Rzeczywisty rozmiar modułów po przeskalowaniu na telefonie nadal wymaga testu. Szersza strefa może zmniejszyć rozmiar modułów przy niezmienionym rozmiarze obrazka.
- Oryginalne obrazy QR z wiadomości nie przechodzą przez ten renderer i pozostają bez zmian. Nie zmieniono payloadu, schematów, wersji algorytmu, rozpoznawania przewoźnika ani zapisanych wyników. Zdecydowano zachować dotychczasowe wyniki testów: wcześniej negatywny wynik może nadal ukrywać lokalny QR mimo nowego marginesu; świadomy reset jest odrębnym punktem 4, niewdrożonym na życzenie użytkownika. Wersja aplikacji 1.6.1 / 26 pozostaje bez zmian.

### Weryfikacja poprawki nr 2

| Sprawdzenie | Wynik |
|---|---|
| Przechwycenie parametrów rzeczywistej metody `render()` przez testową atrapę `QRCodeWriter` przed zmianą | 0/12 (margines 1) |
| Ta sama kontrola po zmianie, z weryfikacją payloadu, UTF-8, korekcji M i rozmiaru | 12/12 (margines 4) |
| Powtórzenie testów rozpoznawania ORLEN i wcześniejszych testów logiki | 12/12 + 19/19 = 31/31 |
| Kompilacja wydzielonych klas Java na JVM | ZALICZONA z atrapami bibliotek |
| Rzeczywisty renderer ZXing/Bitmap i nowe testy Robolectric | NIEURUCHOMIONE (brak SDK/Gradle i biblioteki ZXing w środowisku; próba pobrania zależności nie powiodła się z powodu DNS) |
| APK i fizyczne skanowanie | NIEWYKONANE |

Kontrola parametrów nie tworzy bitmapy: atrapa przechwytuje argumenty przekazane do ZXing i kończy wywołanie przed renderowaniem. Nie jest dowodem poprawnego odczytu obrazu ani skanowania przy automacie. Log: `docs/TEST-QR-MARGINES-1.6.1.txt`. Atrapy pozostają poza ZIP-em. Jeżeli odczyt na telefonie nadal zawodzi, sprawdzić skalowanie, kontrast, rozmiar modułów i warunki skanowania. 

## 7. Pozostałe poprawki z audytu — NIEWDROŻONE (nr 3–6)

### 3. Uszkodzony QR z e-maila (wysoki)
`QrGenerator.hasOriginalQr()` (linie 80–82) uznaje każdy niepusty `pickupQrBase64` za oryginał. `PackageDetailActivity.addPickupCodesAndQr()` (linie 433–478) przechwytuje wyjątki dekodowania, ale może pozostawić pusty obraz oraz zablokować lokalny generator. Należy walidować obraz i jego odczytywalność jako QR, zachować poprawny oryginał w pierwszej kolejności, a przy uszkodzeniu dopuścić bezpieczny lokalny plan, jeśli jest dostępny i nie został oznaczony jako nieskuteczny. Nie usuwać źródłowego obrazu bez potrzeby. Dodać testy poprawnego, uszkodzonego, zbyt dużego oraz niebędącego QR obrazu; uwzględnić wyświetlanie powiększonego QR.

### 4. Reset i ponowienie testu QR (średni)
`QrTestReportActivity.java`, `AppDatabase.java` i ścieżka QR w `PackageDetailActivity.java`: dodać opcję świadomego ponowienia próby dla określonego operatora i schematu. Nie kasować globalnie wyników i nie obchodzić automatycznie aktualnego negatywnego wyniku. Zapewnić potwierdzenie akcji, zachowanie historii lub jawne oznaczenie resetu i test izolacji między przewoźnikami. Niniejszy punkt 1 nie implementuje resetowania.

### 5. Formaty przewoźników i warianty usług (średni)
Ustalić faktyczny payload poprzez odczyt oryginalnych QR (za zgodą użytkownika, bez ujawniania prawdziwych kodów w testach). Zebrać przykłady od poszczególnych przewoźników, rozróżnić usługi, ustalić kolejność pól, delimitery i format telefonu. Wersja 1 nadal używa domyślnych `code_phone`, `code`, `tracking`, które nie mają potwierdzenia dla wszystkich automatów. Nie wprowadzać formatu ORLEN globalnie. Wprowadzać zweryfikowane schematy osobno i stosownie wersjonować wyniki testów.

### 6. Dokumentacja i prywatność (niski, przed publikacją)
Uzupełnić `docs/PRYWATNOSC-PROJEKT.md`: aktualny administrator i kontakt, zakres danych, cele, retencja, uprawnienia użytkownika i rzeczywisty stan zewnętrznych integracji. Zweryfikować zgodność opisu z aplikacją, OAuth Google i wymaganiami dystrybucji. Nie deklarować ukończonej publicznej weryfikacji OAuth bez potwierdzenia.

## 8. Plan dalszej weryfikacji i wydania

- [ ] Zrobić kopię projektu, sprawdzić zgodność rozpakowanego `QrGenerator.java` z bazą ZIP (jeżeli programista zmienił kod po utworzeniu archiwum, scalić wyłącznie zmiany z sekcji 3, nie nadpisywać nowszej pracy). Nałożyć niniejszy kumulacyjny ZIP na katalog 1.6.1, nie na 1.6.0. Zawiera również poprzednią poprawkę nr 1; nie trzeba jej nakładać osobno. Odtworzyć ścieżki plików z ZIP-a.
- [ ] Uruchomić w istniejącym środowisku Windows `build.ps1 -Tryb Sprawdz`; wykonać testy Androida/JUnit/Robolectric, lint i kompilację. Naprawić rzeczywiste niepowodzenia, nie usuwać testów dla zielonego wyniku.
- [ ] Uruchomić `QrQuietZoneRegressionTest` oraz sprawdzić bitmapę poprzez ZXing (również istniejący `renderedOrlenQrDecodesToPinOnly`), a następnie starszą paczkę z `pickupPoint=Automat ORLEN Paczka`, bez identyfikatora operatora; sprawdzić wynik przed i po ponownym uruchomieniu.
- [ ] Zbudować podpisane APK istniejącym kluczem (nie tworzyć nowego), z właściwym adresem HTTPS API. Testowy pakiet `.test` nie aktualizuje wersji produkcyjnej. Przed wydaniem ustalić wersję aplikacji.
- [ ] Zweryfikować podpis nowego APK względem dotychczasowego; zainstalować jako aktualizację bez odinstalowania i bez czyszczenia danych (zarówno 1.6.0, jak i 1.6.1, jeżeli wspierane). Sprawdzić zachowanie paczek, SQLite, kodów, ustawień, kont, archiwum i starych wyników QR.
- [ ] Fizycznie zeskanować lokalny QR przy automacie ORLEN dla Allegro Delivery oraz bezpośrednich przesyłek ORLEN, także PIN z zerem na początku; zapisać wynik po próbie. W razie problemu użyć oryginalnego QR lub ręcznego PIN-u. Nie publikować rzeczywistych kodów i numerów telefonów.
- [ ] Sprawdzić synchronizację Gmail i IMAP na rzeczywistym telefonie, powiadomienia i przypomnienia o terminie odbioru, zachowanie bez internetu, archiwizację i synchronizację API.
- [ ] Wdrożyć pozostałe zadania 3–6 dopiero w uzgodnionym zakresie. Nie oznaczać ich jako wykonane na podstawie samego raportu.

## 9. Stan całego projektu

Projekt obejmuje listę/szczegóły paczek, archiwizację, Gmail/IMAP, filtry, powiadomienia, tracking, serwer TypeScript i skrypty budowania oraz raportowanie QR. Nie jest to potwierdzenie działania wszystkich funkcji na produkcji. Zachować `TESTY.md`, `GOOGLE-OAUTH.md`, `server/README.md` oraz historyczne dokumenty w `docs/`. Nie dołączać prywatnych konfiguracji ani kluczy podpisu do ZIP-a.

## 10. Poprawka nr 7 — oszczędna synchronizacja (WDROŻONA W ŹRÓDŁACH, DO NIEZALEŻNEJ WERYFIKACJI)

### 10.1 Diagnoza i cel

Przed zmianą `ImapSyncManager.sync()` pobierał Gmail/IMAP i dopiero później uruchamiał `ApiSyncManager.run()`, ale ten ostatni wywoływał `InstallationManager.connect()` jeszcze przed wyborem paczek. Skutkowało to możliwością rejestracji instalacji (`POST /v1/installations`) oraz okresowych kontroli zdrowia (`/v1/health`) bez żadnej paczki wymagającej śledzenia. `InstallationManager` posiada cache kontroli zdrowia (30 minut), ale ten cache nie usuwał problemu pustych przebiegów. Nie trzeba wprowadzać dwóch osobnych jobów: istniejący wspólny koordynator już zapewnia właściwą kolejność i blokadę współbieżności.

**Cel:** przy braku kwalifikujących się przesyłek lub przed upływem czasu ich ponownego sprawdzenia automatyczna synchronizacja i ręczne odświeżanie nie wysyłają do Cloudflare żadnych żądań rejestracji, health ani trackingu. Poczta działa dalej. Gdy nowa kwalifikująca się przesyłka trafi do bazy, jest brana pod uwagę przez API w tym samym przebiegu, bez globalnego oczekiwania 30 minut. Nadal obowiązują autoryzacja, backoff, blokada instalacji i dostępność integracji. Jawny przycisk „Połącz ponownie / sprawdź połączenie” pozostaje wyjątkiem — użytkownik świadomie żąda diagnostyki nawet bez paczek.

### 10.2 Zmiany i dokładne lokalizacje

| Plik | Zakres |
|---|---|
| `app/src/main/java/pl/paczkahub/sync/ApiSyncManager.java` | L. 4: import `Supplier`; L. 15–24: przeciążenie z transportem wstrzykiwanym do testów, produkcja używa istniejącego `InstallationClient` i leniwie tworzy `WorkerTrackingProvider`; L. 25–32: po sprawdzeniu przełącznika i anulowania, wybór lokalnych paczek **przed** połączeniem; pusty wynik oznacza pominięcie API bez błędu i bez aktualizowania `lastApiSync`; L. 33–44: istniejące połączenie i odświeżenie, z ponowną selekcją wewnątrz `refresh()` (uwzględnia archiwizację/usunięcie w trakcie łączenia). |
| `app/src/main/java/pl/paczkahub/util/AppPrefs.java` | L. 130: domyślna wartość `sync_minutes` 15 zamiast 30. Istniejące jawnie zapisane ustawienia 15/30/60/120/360 pozostają bez zmian. Dla dotychczasowej instalacji z zapisanym dłuższym interwałem wybrać 15 minut w ustawieniach, jeśli użytkownik chce szybszych powiadomień. |
| `app/src/main/java/pl/paczkahub/SettingsActivity.java` | L. 199: etykieta „Sprawdzaj pocztę w tle”; L. 217: objaśnienie, że serwer odpytuje daną paczkę automatycznie nie częściej niż co 30 minut i pomija puste przebiegi. |
| `app/src/main/java/pl/paczkahub/sync/SyncScheduler.java` | L. 15–17: aktualizacja komentarza. Istniejąca logika joba już poprawnie wybiera minimum z interwału poczty i 30 minut przy włączonym API (minimum systemowe 15 minut). Nie dodano osobnego joba. |
| `tests/ApiSyncIdleRegressionTest.java` | 12 nowych testów z transportem kontrolowanym i bazą Robolectric; 10 z nich uruchomiono na JVM z pamięciową atrapą bazy. |
| `docs/TEST-SYNC-BEZ-PACZEK-1.6.1.txt` | Wyniki porównawcze prób JVM. |

Nie zmieniono `ImapSyncManager` (obie pętle importu, następnie API w l. 90), `SyncJobService`, mechanizmu checkpointów Gmail/IMAP, filtrów, bazy SQLite, powiadomień, serwera, konfiguracji podpisu, danych QR ani numeru wersji aplikacji. Selekcja paczek nadal wyklucza archiwalne, usunięte, terminalne, niepotwierdzone, UNKNOWN i bez numeru. Interwał automatyczny na paczkę pozostaje minimum 30 minut, ręczny minimum 60 sekund. Nie jest to nowy limit globalny API. Pominięcie API liczy się jako udana lokalna operacja bez pracy, aby przebieg w trybie tylko-serwer nie wyglądał jak awaria; nie oznacza sukcesu sieciowego, nie zmienia stanu połączenia ani `lastApiSync`.

### 10.3 Oczekiwane zachowanie (bez gwarancji dokładnego czasu)

- Pusta lista: planowy import poczty nadal co 15 minut (domyślnie), zero żądań Cloudflare w cyklu synchronizacji.
- Nowa paczka z maila: po zapisaniu do bazy, jeśli spełnia kryteria, próba trackingu w tym samym cyklu, niezależnie od interwałów innych paczek. Jeśli API niedostępne, import nie jest anulowany; stosowany jest dotychczasowy backoff.
- Aktywne paczki: sprawdzane według własnych `lastAttempt`, grupowane do 20 według przewoźnika; pominięcie także wtedy, gdy wszystkie są jeszcze w okresie ochronnym. Po odebraniu/archiwizacji ostatniej paczki kolejny cykl nie łączy się z serwerem.
- Jawna diagnostyka połączenia może wysłać żądanie mimo pustej listy. Jeżeli użytkownik zarchiwizuje ostatnią paczkę już po rozpoczęciu żądania, tego rozpoczętego żądania nie można cofnąć; ponowna selekcja przed trackingiem ogranicza kolejne wywołania.
- Android JobScheduler, Doze, oszczędzanie baterii, brak internetu, długość synchronizacji i kontrola `lastSuccess` mogą opóźniać pobranie maila poza 15 minut. Istniejący job okresowy i kontrola od ostatniego udanego importu mogą się rozminąć. Nie obiecujemy push ani maksymalnej latencji. Wstępny import konta celowo wycisza część powiadomień zgodnie z istniejącą logiką. Nie zmieniono tego w tej iteracji.
- Zero żądań Cloudflare nie oznacza zero żądań Gmail API/IMAP. To odrębne usługi, z własnymi limitami (w tym limity projektu Google OAuth/API). Kosztów i statystyk produkcji nie mierzono.

### 10.4 Wykonana weryfikacja i ograniczenia

| Test | Wynik |
|---|---|
| Kontrolny przebieg JVM z usuniętą wyłącznie nową bramką (zachowany testowalny transport) | 3/10 zaliczonych, 7 niezaliczonych |
| Te same testy z poprawioną bramką | **10/10 zaliczonych** |
| Kompilacja wydzielonych rzeczywistych `ApiSyncManager`, `InstallationManager`, `CancellationToken` i modeli Java 17 | ZALICZONA z atrapami |
| Nowe testy Robolectric/SQLite: realny import maila oraz ustawienia domyślne i jawnie zapisane | DODANE, NIEURUCHOMIONE |
| Pełna kompilacja Android, Gradle, testy urządzenia, weryfikacja produkcyjnego Cloudflare | NIEWYKONANE |

Próby uruchomiono bez dostępu do sieci, z rzeczywistą logiką koordynacji API i połączenia, ale z pamięciowymi atrapami `AppDatabase`, `AppPrefs`, Androida, JSON, JUnit i transportu. Nie wykonano rzeczywistego importu wiadomości ani zapisu SQLite, nie uruchamiano JobSchedulera ani nie pobierano danych produkcyjnych. Weryfikacja zakresu wcześniejszych poprawek QR polega na zachowaniu ich plików w ZIP-ie; ich wcześniejszych testów nie uruchamiano ponownie w tej iteracji. Nie dołączać atrap do projektu. Log: `docs/TEST-SYNC-BEZ-PACZEK-1.6.1.txt`.

### 10.5 OBOWIĄZKOWE zadanie dla kolejnego programisty: niezależny audyt wdrożenia

Nie zakładać, że poprawka jest gotowa do wydania tylko na podstawie 10 prób JVM. Przejrzeć kod i wykonać poniższe testy w docelowym środowisku. Jeśli któryś zawiedzie, naprawić i udokumentować przyczynę oraz powtórzyć testy.

- [ ] Porównać bieżący katalog roboczy z bazą ZIP; jeżeli od ostatniej kopii zmieniono te same pliki, scalić zmiany zamiast nadpisywać nowsze prace. Uruchomić pełne `build.ps1 -Tryb Sprawdz`, w tym wszystkie 12 testów `ApiSyncIdleRegressionTest`, testy QR, SQLite i lint.
- [ ] Nowa instalacja bez paczek z poprawnie podłączonym Gmailem/IMAP i włączonym API: sprawdzić domyślny interwał 15 min, wykonać minimum kilka przebiegów (w tym ręczny i otwarcie aplikacji) i potwierdzić na testowym Workerze lub w logach HTTP **0** wywołań `/v1/installations`, `/v1/health`, `/v1/tracking` pochodzących z synchronizacji. Nie naciskać ręcznego przycisku diagnostyki w trakcie pomiaru.
- [ ] Wysłać syntetyczny mail po pustym przebiegu, oddzielnie dla Gmail i IMAP; potwierdzić wykrycie i powiadomienie po zakończeniu pierwszego importu konta. Sprawdzić, że pierwsza próba API następuje w tym samym przebiegu dla nowej kwalifikującej się paczki (bez czekania na `lastApiSync` innych paczek); policzyć wywołania register/health/tracking.
- [ ] Sprawdzić kilka paczek i kilku operatorów, automatyczny limit 30 min na paczkę oraz ręczny 60 s, nową paczkę w czasie cooldownu innej paczki, ponowne uruchomienie aplikacji, odebranie/archiwizację/usunięcie ostatniej paczki i ponowne 0 żądań. Sprawdzić, czy przy dłuższym zapisanym interwale poczty API nie jest hamowane tym interwałem i czy UI jasno rozróżnia ustawienia.
- [ ] Sprawdzić awarię serwera przy pustej liście (nie powoduje fałszywego błędu importu), awarię przy aktywnej paczce, błędy autoryzacji, backoff, wyłączone API, odrębność ręcznej diagnostyki i zachowanie `lastApiSync` bez pracy. Sprawdzić wyścig przy archiwizacji podczas health; nie zmieniać dotychczasowych zabezpieczeń scalania statusów.
- [ ] Zmierzyć rzeczywisty odstęp synchronizacji Gmail/IMAP na urządzeniu z wygaszonym ekranem, Doze, po restarcie, przy utracie i odzyskaniu sieci oraz podczas importu większej liczby maili. Jeżeli kontrola `lastSuccess` powoduje pomijanie co drugiego joba przy ustawionych 15 min, dopracować planowanie na podstawie pomiarów bez nieograniczonego odpytywania. Nie kasować zapisanych preferencji bez zgody.
- [ ] Zainstalować podpisany APK jako aktualizację, bez czyszczenia danych i sprawdzić wcześniej działające funkcje (w tym oba poprawione elementy QR, powiadomienia i bazę kont).
- [ ] Zapisać datę testów, wersję, środowisko, rzeczywiste liczby żądań, czas wykrycia maila, wyniki i ewentualne poprawki w raporcie przekazania. Oznaczyć punkt 7 jako zweryfikowany na urządzeniu dopiero po wykonaniu tych prób.

## 11. Dalsze zalecenia przed publikacją (NIEWDROŻONE)

- Nr 8: panel/statystyki zużycia Workers/D1/Allegro i Gmail API; rozróżnienie przychodzących żądań Cloudflare, operacji D1 i zapytań wychodzących do przewoźnika, pomiar pustych i aktywnych przebiegów. Alerty kosztów i limitów. Nie zapisywać w logach tokenów, numerów odbioru ani pełnej treści maili.
- Nr 9: sprawdzić efektywność istniejącego cache, grupowania i limitów, zapobieganie równoległym pobraniom tych samych statusów, retry/backoff, globalny budżet dzienny integracji. Dalsze zmiany dopiero po pomiarze.
- Nr 10: local-first i ewentualne FREE/PRO po poznaniu rzeczywistego zużycia; podstawowe funkcje lokalne bez opłat, ewentualny abonament za serwerowe funkcje premium. Bez reklam na ekranie odbioru. Nie wdrażać płatności ani reklam bez decyzji właściciela.
- Nr 11: zweryfikować wymogi publikacji Google Play i Google OAuth/Gmail, politykę prywatności, bezpieczeństwo danych oraz limity projektu. Nie zakładać, że prywatna konfiguracja działa dla wszystkich nowych użytkowników.
- Nr 12: sprawdzić i udokumentować realną częstotliwość poczty w tle; ewentualny push wymaga osobnego projektu i oceny kosztów/prywatności, nie jest częścią poprawki nr 7.

## 12. Dostarczona paczka

Kumulacyjny ZIP z poprawkami do 1.6.1 zawiera wcześniejsze 5 plików zmian QR (generator, dwa testy i dwa logi), cztery pliki produkcyjne z sekcji 10.2, nowy test synchronizacji, nowy log i niniejszy raport. Rozpakować z zachowaniem struktury katalogów. Nie trzeba wcześniej nakładać poprzednich ZIP-ów QR. Nie zawiera pełnego projektu ani APK. Wersja źródeł 1.6.1 / versionCode 26 pozostaje. Nie modyfikowano plików na Dropboxie. Bazą jest poprzednio pobrane archiwum 1.6.1 z katalogu Wspólne, a nie odczyt aktualnych luźnych plików po ewentualnych późniejszych zmianach.
