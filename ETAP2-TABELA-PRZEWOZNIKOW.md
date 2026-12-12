# Dostępność API — stan 27.09.2026

Żaden przewoźnik nie został potwierdzony na rzeczywistej przesyłce użytkownika w tej integracji. Odpowiedź HTTP na fikcyjny numer ani test z atrapą nie potwierdzają dostępu do historii.

| Przewoźnik | Z Allegro | Spoza Allegro | Włączenie |
|---|---|---|---|
| Allegro One / Allegro API | Brak danych klienta i rzeczywistej próby | Niepotwierdzone | Wyłączone |
| InPost / Allegro API | Niepotwierdzone | Niepotwierdzone | Wyłączone |
| DPD / Allegro API | Niepotwierdzone | Niepotwierdzone | Wyłączone |
| DHL / Allegro API | Niepotwierdzone | Niepotwierdzone | Wyłączone |
| UPS / Allegro API | Niepotwierdzone | Niepotwierdzone | Wyłączone |
| ORLEN / Allegro API | Niepotwierdzone | Niepotwierdzone | Wyłączone |
| Poczta, Pocztex / Allegro API | Niepotwierdzone | Niepotwierdzone | Wyłączone |
| GLS, FedEx, Packeta / Allegro API | Niepotwierdzone | Niepotwierdzone | Wyłączone |
| InPost Global Tracking | Brak przyznanych credentials i potwierdzenia dostępu odbiorcy | Niepotwierdzone | Adapter bezpośredni odłożony |

Allegro dopuszcza token aplikacyjny dla endpointu tracking. Nie oznacza to automatycznie prawa ani dostępu do dowolnych przesyłek. Trzeba sprawdzić zastosowanie, realne przypadki i mapowanie carrierId. InPost Global wymaga przyznania danych klienta i zakresu api:tracking:read. Nie zastępujemy tego niesprawdzonym publicznym endpointem.

Próbnik: server/tools/probe.mjs. Uruchamiać z zewnętrznej kopii przygotowanej przez build-server.ps1. Osobny przypadek dla każdej pary przewoźnik/pochodzenie; zapisać outcome, liczbę zdarzeń i potwierdzenie dozwolonego użycia. Dokumentację konfiguracji zawiera server/README.md. Nie używać numerów losowych ani należących do innych osób.

Źródła: [Allegro](https://developer.allegro.pl/documentation), [InPost](https://developers.inpost-group.com/authentication).

Sprawdzenie 27.09.2026: dostępna zalogowana sesja Allegro Developer Apps pokazuje brak zarejestrowanych aplikacji. Nie znaleziono w niej istniejących danych integracji PaczkaHub.

