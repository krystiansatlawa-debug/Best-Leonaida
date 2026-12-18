# AutoLust

Katalog samochodów do Phone Kit. Aplikacja ma nazwę AutoLust i identyfikator bvdealers.
Po kliknięciu auta pokazuje zdjęcie, opis, moc i cenę. Kategorie filtrują galerię.
Dźwięki kliknięć i przechodzenia między elementami można wyłączyć w nagłówku.

## Integracja

Pliki w scripts zachowują strukturę katalogu VISE/scripts. Wymagany jest działający
Phone Kit z obsługą aplikacji bvdealers i VISE z obsługą map.style oraz map.sprite.
Przed instalacją wykonaj kopię istniejących plików. Nie uruchamiaj równolegle
starszych skryptów obsługujących bvdealers. Biblioteki game_ui, list_menu_helpers
i prompt_helpers pochodzą z VISE.

Zdjęcia są materiałami referencyjnymi z gry lub z materiałów promocyjnych.
Źródła i podpisy znajdują się w media/catalog.json i w galerii.
Moc i ceny są orientacyjnymi wartościami projektu, bez potwierdzenia przez Rockstar.
Galeria służy do oglądania. Zakup w aplikacji jest wyłączony.

W zakładce Salony można ustawić GPS. Nazwane salony bez zweryfikowanych
współrzędnych wymagają zapisania pozycji postaci na miejscu. Punkty modowe
pochodzą z konfiguracji referencyjnej i wymagają sprawdzenia w grze.
Obsługa własnych ikon zależy od dostępności funkcji mapy w wersji VISE.

## Odtwarzanie galerii

Po zmianie media/catalog.json lub zdjęć uruchom python3 tools/build_gallery.py.
Wygenerowany index.html zawiera obrazy, więc aplikacja nie wymaga internetu.
Nie przeprowadzono testu w grze. Ten zestaw nie zawiera nowej implementacji
zakupu auta w świecie ani trwałej rejestracji pojazdu.

## Zmiany wyglądu i nawigacji

Galeria ma przewijany obszar z przyciskami góra/dół. Karta auta zawiera
przycisk nawigacji. Przypisania GPS powstają z punktów konfiguracji stanowisk
moda. Bez przypisania można wybrać punkt ręcznie. Przypisania wymagają
sprawdzenia w grze. Ikony mapy mają różne symbole i etykiety AutoLust.
Własne ikony wymagają obsługi map.sprite i map.style w VISE. W razie braku
obsługi skrypt próbuje utworzyć zwykły znacznik z nazwą.

## Interakcja przy aucie (wersja eksperymentalna)

Skrypt szuka istniejącego pojazdu zgodnego z modelem i pozycją stanowiska
w konfiguracji. Podejdź do takiego auta i użyj wskazanej interakcji. Menu
pokazuje cenę, moc, opis i potwierdzenie zakupu. Dostawa wymaga wolnego
miejsca z konfiguracji i dostępnego salda bankowego. Płatność następuje po
odnalezieniu dostarczonego pojazdu. Przy błędzie dostawy sprawdź saldo i miejsce
dostawy przed ponowieniem. Skrypt nie tworzy aut wystawowych.

Automatyczna rejestracja i trwałe przypisanie do Jasona pozostają niezaimplementowane.
Jeśli używasz Real Garages VI, rejestrację wykonaj w Sunshine zgodnie z zasadami
tego moda, na posiadanym parkingu. Integracja z grą nie została sprawdzona.
Nie uruchamiaj równolegle innego skryptu zakupu dla tych samych stanowisk.

## Podpowiedź przy samochodzie

Po podejściu do pojazdu w pobliżu skonfigurowanego stanowiska lub salonu
skrypt próbuje wyświetlić „Pokaz oferte samochodu”. Użyj przycisku wskazanego
przez grę, także na kontrolerze. Dane i ceny są orientacyjne. Dla nieznanych
modeli menu informuje o braku danych. Zakup jest dostępny wyłącznie przy
stanowisku zgodnym z modelem i z konfiguracją dostawy. Poza stanowiskami
nazwany salon wymaga zapisania pozycji w aplikacji. Weryfikacja w grze
pozostaje konieczna.

Na kontrolerze oferta otwiera się przez wciśnięcie lewego joysticka
(L3 na PlayStation, LS na Xbox). Podpowiedź jest wyświetlana w HUD przy
wykrytym aucie. Na klawiaturze pozostaje podpowiedź gry.

### Poprawka wykrywania

Podgląd działa teraz w pobliżu dowolnego auta, również poza zapisanymi salonami.
HUD wskazuje L3/LS lub F6 na klawiaturze. Zakup nadal wymaga zgodnego
stanowiska i konfiguracji dostawy. Nieznane modele mają komunikat o braku danych.
Log co 30 sekund podaje pozycję i wynik wykrywania, gdy postać jest pieszo.

## Marlin Motors — interakcja przy aucie

Menu otwiera się przy rozpoznanym samochodzie z listy `STOCK` w
`scripts/lib/autolust_marlin.luau`, w pobliżu zapisanego punktu Marlin Motors.
W AutoLust → Salony wybierz Marlin Motors i zapisz pozycję w środku salonu.
Promień salonu wynosi 22 m, a wykrywanie auta 3,5 m. Po podejściu do auta
przytrzymaj LT/L2 i wybierz „Przeglądaj katalog” przyciskiem A/Cross.
D-pad zmienia wybrane auto, B/Circle zamyka menu. Klawiatura używa F7,
Enter, strzałek i Esc. Lista jest konfiguracją AutoLust, a ceny i moc są
orientacyjne. Rozpoznawanie modeli i zgodność punktu salonu wymagają testu w grze.

Czcionka DejaVu Sans Condensed jest udostępniona na licencji z pliku
`scripts/autolust/fonts/LICENSE.txt`.

### Katalog przy sprzedawczyni Marlin Motors

W aplikacji AutoLust → Salony zapisz pozycję Marlin Motors. Podejdź do
sprzedawczyni na 1–2 m i wybierz „Zapisz sprzedawczynię”. Zapis obejmuje
model i pozycję najbliższej postaci. Następnie przytrzymaj LT/L2 i wybierz
„Przeglądaj katalog” przy tej postaci. A/Cross otwiera ofertę.
Rozpoznawanie wymaga obecności postaci w zapisanym miejscu. Integracja
korzysta z odczytu NPC przez VISE i wymaga sprawdzenia w grze.
Ramka stylu własnych znaczników mapy ma ciemny kolor.
