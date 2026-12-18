# AutoLust runtime

## Punkt wejścia

Głównym plikiem runtime jest:

- `main.luau`

Uruchamia on:

- `autolust_runtime.luau`
- `vise_adapter.luau`
- `phone_app_adapter.luau`
- `showroom_interaction_adapter.luau`
- `map_poi_adapter.luau`

## Aktualny tryb

Runtime działa jako bezpieczny szkielet:

- aplikacja telefonu nie jest wymuszana bez potwierdzonego API;
- markery mapy są wyłączone;
- prompt salonu jest wyłączony;
- płatności BuckMe są wyłączone;
- spawn pojazdu jest wyłączony;
- zapis własności jest wyłączony.

## Kolejność aktywacji

1. Potwierdzić wersję VISE i sygnatury API.
2. Włączyć testową rejestrację aplikacji.
3. Włączyć jeden marker mapy.
4. Włączyć jeden prompt przy salonie.
5. Otworzyć statyczny katalog.
6. Dopiero potem podłączyć prawdziwe pojazdy.
7. Na końcu testować płatności i zapis.

Nie należy włączać kilku niezweryfikowanych funkcji jednocześnie.
