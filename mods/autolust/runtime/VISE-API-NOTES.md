# AutoLust — cele integracji VISE

Na podstawie aktualnej dokumentacji VISE dla buildu 1.0.2.1:

## Możliwe cele integracji

- require("phone_app") — natywny shell aplikacji telefonu;
- vise.gameui — natywne komunikaty, prompty i grupy interakcji;
- GameUI.map — POI i blipy na mapie;
- vise.input.pad_* — obsługa kontrolera;
- vise.on_unload — bezpieczne sprzątanie przy wyłączeniu moda;
- natywny bridge telefonu — dodawanie aplikacji do siatki telefonu.

## Kolejność wdrażania

1. Rejestracja testowej aplikacji AutoLust.
2. Wyświetlenie statycznego promptu przy wejściu do salonu.
3. Dodanie jednego testowego POI na mapie.
4. Obsługa RB i Q.
5. Otwieranie ekranu katalogu.
6. Dopiero potem podłączenie katalogu i personalizacji.
7. BuckMe oraz zakup dopiero po osobnych testach transakcji.

## Ważne

Ten plik nie oznacza jeszcze, że AutoLust działa w grze. Konkretne sygnatury funkcji muszą zostać sprawdzone z wybraną wersją VISE Developer SDK. Adapter pozostaje bezpiecznie wyłączony dla płatności, spawnów i zapisu pojazdów.
