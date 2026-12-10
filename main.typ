#set text(lang: "pl")
#import "template.typ": equation_with_description, jacow

#show: paper => jacow(
  title: [Sprawozdanie projektowe z gry "Fabryka kompresji"],
  authors: (
    (name: "Benjamin Jurewicz", email: "s198326@student.pg.edu.pl"),
    (name: "Oliwia Błaszczuk", email: "s198071@student.pg.edu.pl"),
  ),
  abstract: [
    "Fabryka kompresji" to edukacyjna gra logiczna 2D wykonana w Unity. Gra przedstawia dwa algorytmy kompresji bezstratnej (ang. lossless compression). Gracz samodzielnie wykonuje operacje kodowania długości serii (ang. run-length encoding, RLE) oraz kodowania Huffmana (ang. Huffman coding).
  ],
  paper,
)

#let screen(file, caption, width: 132mm) = figure(
  align(center, image("images/" + file + ".png", width: width)),
  kind: image,
  supplement: [Rys.],
  caption: caption,
)

= Założenia i realizacja projektu

Projekt zakładał naukę kompresji przez samodzielne wykonywanie kroków algorytmu. Zadania miały działać na strumieniu symboli przedstawionych jako kolorowe klocki oznaczone literami. Zakres obejmował pakowanie serii w RLE oraz zliczanie symboli, budowę drzewa i odczyt kodów w metodzie Huffmana.

Gra realizuje ten zakres w czterech poziomach, nazywanych w interfejsie zmianami. Ostatni poziom stosuje obie metody do tego samego ciągu wejściowego.

#table(
  columns: (auto, 1fr, 1fr),
  inset: (x: 8pt, y: 5pt),
  stroke: (x, y) => if y == 0 { (bottom: 0.6pt) } else { none },
  fill: (x, y) => if y == 0 { luma(235) },
  table.header([*Nr*], [*Nazwa zmiany*], [*Metoda*]),
  [01], [Długie serie], [RLE],
  [02], [Rzadkie i częste], [Huffman],
  [03], [Sześć symboli], [Huffman],
  [04], [Inwentaryzacja], [RLE i Huffman],
)

Przycisk *Graj* otwiera menu wszystkich poziomów. Menu wyróżnia pierwszy poziom bez zdobytej gwiazdki. Instrukcja pojawia się przy pierwszym wejściu na dane stanowisko. Przycisk *?* otwiera ją ponownie. Klawisz `Esc` lub przycisk pauzy otwiera menu wznowienia, powtórzenia zmiany i powrotu do wyboru poziomu.

#screen("menu-wybor-zmiany", [Ekran wyboru zmiany.])

#pagebreak()
= Przebieg rozgrywki

== Pakowanie serii w RLE

Gracz podaje liczbę jednakowych klocków tworzących serię na początku taśmy. Stanowisko przyjmuje cyfry od `1` do `9` z klawiatury lub z przycisków ekranowych. Po poprawnej odpowiedzi gra pakuje serię do jednej skrzynki. Zapis `4A2BC` odpowiada ciągowi `AAAABBC`. Pojedynczy symbol nie otrzymuje przedrostka `1`. Rozdzielone serie tej samej litery są kodowane osobno.

#screen(
  "rle-pakowanie-szesciu-b",
  [Pakowanie serii na poziomie "Inwentaryzacja". Gra zapisuje sześć kolejnych klocków `B` jako `6B`.],
)

== Zliczanie symboli w metodzie Huffmana

Gracz przypisuje klocek z podświetlonej strefy do pojemnika z tym samym symbolem. Pojemnik można wskazać kliknięciem lub klawiszem z cyfrą widoczną pod pojemnikiem. Pominięty klocek wraca na taśmę. Wybór niewłaściwego pojemnika zmniejsza liczbę żyć o jeden. Po posortowaniu wszystkich klocków liczba wystąpień każdego symbolu staje się wagą odpowiadającego mu liścia drzewa.

#screen("huffman-sortowanie-klockow", [Na poziomie "Rzadkie i częste" aktywny klocek `A` odpowiada pojemnikowi `3`.])

#pagebreak()
== Budowa drzewa Huffmana

Gracz wybiera dwie paczki o najmniejszych wagach. Przycisk *Połącz*, klawisz `Enter` i spacja zatwierdzają wybór. Waga nowej paczki jest sumą wag połączonych paczek. Nowa paczka wraca do puli. Przy remisie gra przyjmuje dowolną parę o dwóch najmniejszych wagach. Etap kończy się, gdy w puli pozostaje jedna paczka. Reprezentuje ona korzeń drzewa.

#screen("huffman-laczenie-paczek", [Dwie zaznaczone paczki mają wagę 3. Połączenie tworzy paczkę o wadze 6.])

== Odczyt kodów Huffmana

Gracz prowadzi wózek od korzenia drzewa do liścia oznaczonego przewożonym symbolem. Przejazd w lewo dopisuje `0`. Przejazd w prawo dopisuje `1`. Gałąź można wskazać kliknięciem toru, przyciskiem ekranowym, klawiszem `0` lub `1` albo strzałką kierunkową. Sekwencja bitów z poprawnej trasy jest kodem symbolu.

#screen(
  "huffman-prowadzenie-wozka",
  [Wózek przewozi klocek `D`. Przebyta trasa odpowiada prefiksowi `01`. Najbliższy skręt w lewo daje kod `010`.],
)

#pagebreak()
= Wynik i zapis postępu

Gracz rozpoczyna zmianę z trzema życiami. Każdy błąd zmniejsza liczbę żyć o jeden. Trzeci błąd przerywa zmianę. Ukończenie zmiany daje tyle gwiazdek, ile pozostało żyć. Gra zapisuje w `PlayerPrefs` najlepszą liczbę gwiazdek dla każdego poziomu i stan wyświetlenia instrukcji. Opcja *Wyzeruj postęp* usuwa oba rodzaje zapisów.

#screen(
  "huffman-podsumowanie-wyniku",
  [Na poziomie "Rzadkie i częste" zapis wejściowy zajmuje 96 bitów, a dane zakodowane metodą Huffmana zajmują 21 bitów.],
  width: 115mm,
)

Aby porównać rozmiary danych, gra przyjmuje, że każda litera i każda cyfra zajmuje 8 bitów. W zapisie RLE `4A2BC` cyfra `4` oznacza cztery wystąpienia litery `A`, ale sama zajmuje tyle samo miejsca co jedna litera. Dlatego zapis `4A2BC` zajmuje 40 bitów (dwie cyfry i trzy litery), a ciąg wejściowy `AAAABBC` zajmuje 56 bitów (siedem liter).

Długość danych zakodowanych metodą Huffmana oblicza się ze wzoru

#equation_with_description(
  [$ L = sum_(s in S) n_s dot l_s $],
  [$L$ - łączna długość danych w bitach.],
  [$S$ - zbiór różnych symboli w ciągu.],
  [$n_s$ - liczba wystąpień symbolu $s$.],
  [$l_s$ - długość kodu symbolu $s$ w bitach.],
)

Na Rys. 6 symbol `A` występuje sześć razy i ma kod jednobitowy, więc zajmuje 6 bitów. Po doliczeniu pozostałych symboli otrzymuje się $6 dot 1 + 3 dot 2 + 2 dot 3 + 1 dot 3 = 21$ bitów. Wynik nie obejmuje danych potrzebnych do odtworzenia słownika kodów lub drzewa. Nie jest więc rozmiarem gotowego pliku.

= Instalacja i uruchomienie

Projekt wykonano w Unity 6.3 (`6000.3.30f1`).

Aby uruchomić grę w edytorze, należy otworzyć projekt w Unity Hub, a następnie otworzyć scenę `SampleScene` i uruchomić tryb *Play*.

#pagebreak()
= Dodawanie poziomów

Tablica `LevelCatalog.Levels` w pliku `Assets/Game/Scripts/Core/LevelCatalog.cs` definiuje poziomy. Menu tworzy kartę dla każdego wpisu w tablicy. Dodanie poziomu nie wymaga zmiany sceny ani interfejsu.

#table(
  columns: (auto, 1fr),
  inset: (x: 8pt, y: 5pt),
  stroke: (x, y) => if y == 0 { (bottom: 0.6pt) } else { none },
  fill: (x, y) => if y == 0 { luma(235) },
  table.header([*Pole*], [*Znaczenie*]),
  [`Title`], [Nazwa na karcie poziomu i podczas rozgrywki.],
  [`Sequence`], [Niepusty ciąg symboli w kolejności ich podawania na taśmę.],
  [`Rle`], [Włącza pakowanie serii.],
  [`Huffman`], [Włącza kolejno zliczanie symboli, budowę drzewa i odczyt kodów.],
)

== Przykład dodania poziomu

Przykładową zmianę definiuje następujący wpis na końcu tablicy `Levels`:

```csharp
new LevelDef("Próba pakowania", "AAAABBCDDDAA", rle: true, huffman: true),
```

Po zapisaniu pliku i ponownej kompilacji skryptów w Unity nowy poziom pojawia się w menu wyboru zmiany.

= Zasoby zewnętrzne i wykorzystanie AI

- *Grafika* - Gra wykorzystuje grafiki Kenney na licencji CC0, w tym elementy pakietu *UI Pack 2.0*.
- *Kroje pisma* - Interfejs wykorzystuje Barlow Condensed, Russo One i Share Tech Mono z Google Fonts. Wszystkie trzy kroje są dostępne na licencji SIL Open Font License 1.1.
- *Algorytmy* - Logika kodowania RLE i Huffmana jest zaimplementowana w kodzie `C#` projektu. Gra nie korzysta z zewnętrznej biblioteki kompresji.

Narzędzia AI służyły jako wsparcie przy tworzeniu kodu gry.

= Materiały do pobrania

#let download-url = "https://drive.google.com/drive/folders/1nGTy40FTBnPQG6mtZxGfd5c2rGKta2ym"

Link do pobrania projektu źródłowego (ZIP) i wersji dla systemu Windows (EXE):

#link(download-url, download-url)
