# AutoLust — test smoke-test

## Cel

Sprawdzić, czy adapter można załadować bez błędu i czy konfiguracja nie uruchamia funkcji ingerujących w grę.

## Zakres

Test obejmuje wyłącznie:

- wczytanie konfiguracji;
- wykrycie adaptera;
- próbę przygotowania jednego salonu;
- próbę przygotowania jednego markera;
- próbę przygotowania jednego promptu;
- otwarcie katalogu telefonu, jeśli API VISE jest dostępne.

## Test nie obejmuje

- płatności BuckMe;
- zakupu samochodu;
- personalizacji;
- spawnowania;
- zapisu pojazdu;
- zmiany save’a.

## Wynik pozytywny

Za pozytywny wynik uznajemy:

- brak błędu ładowania;
- komunikat adaptera w logu;
- brak zmian pieniędzy;
- brak spawnu pojazdu;
- brak zmian w zapisanym stanie gry.

Jeżeli konkretna funkcja VISE nie jest dostępna, adapter powinien ją pominąć i zapisać informację w logu zamiast przerywać działanie moda.

## Kolejny etap po pozytywnym teście

1. Włączyć jeden marker mapy.
2. Sprawdzić jego położenie.
3. Włączyć jeden prompt.
4. Sprawdzić Q i RB.
5. Otworzyć statyczny katalog.
6. Dopiero potem rozpocząć integrację prawdziwego katalogu pojazdów.
