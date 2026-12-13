package SORT_Potrzeby {
    private import ScalarValues::*;

    doc /* Rejestr S2 sortownika podkładek. Identyfikatory są trwałe.
           Ustalenia z przeglądu S1 zapisano w rozdz. 1 notatki S2. Rozmowa R-01–R-09 jest symulacją handlową.
           Priorytety i przypisania do ról są propozycją do przeglądu. */

    part def Sortownik;

    abstract part def Interesariusz {
        attribute nazwa : String;
        attribute etap : String;
        attribute wplyw : String;
    }

    part def <'IN-ZM'> Zamawiajacy :> Interesariusz {
        doc /* Kierownik montażowni reprezentuje zakład przy wyborze zakresu i odbiorze sortownika. */
        :>> nazwa = "Zamawiający";
        :>> etap = "Zamówienie i zakup";
        :>> wplyw = "duży";
    }

    part def <'IN-OP'> Operator :> Interesariusz {
        doc /* Uruchamia i nadzoruje sortowanie partii oraz reaguje na przerwy w pracy. */
        :>> nazwa = "Operator";
        :>> etap = "Eksploatacja";
        :>> wplyw = "duży";
    }

    part def <'IN-JK'> DzialJakosci :> Interesariusz {
        doc /* Ustala zasady odbioru frakcji i ocenia pomyłki na partii o znanym składzie. */
        :>> nazwa = "Dział jakości";
        :>> etap = "Eksploatacja";
        :>> wplyw = "duży";
    }

    part def <'IN-MG'> Magazynier :> Interesariusz {
        doc /* Przekazuje partie do sortowania, odbiera rozdzielone frakcje i rozlicza zwroty. */
        :>> nazwa = "Magazynier";
        :>> etap = "Eksploatacja";
        :>> wplyw = "średni";
    }

    part def <'IN-IN'> Integrator :> Interesariusz {
        doc /* Odpowiada za połączenie sortownika z istniejącym stanowiskiem i przygotowanie uruchomienia. */
        :>> nazwa = "Integrator stanowiska";
        :>> etap = "Instalacja i uruchomienie";
        :>> wplyw = "duży";
    }

    part def <'IN-UR'> UtrzymanieRuchu :> Interesariusz {
        doc /* Przywraca gotowość sortownika po zabrudzeniu, zacięciu lub obsłudze okresowej. */
        :>> nazwa = "Utrzymanie ruchu";
        :>> etap = "Utrzymanie";
        :>> wplyw = "duży";
    }

    part def <'IN-BH'> SluzbaBHP :> Interesariusz {
        doc /* Uzgadnia z użytkownikiem warunki bezpiecznej obsługi i interwencji na stanowisku. */
        :>> nazwa = "Służba BHP";
        :>> etap = "Bezpieczeństwo i przepisy";
        :>> wplyw = "duży";
    }

    part def <'IN-DO'> ZespolDemontazu :> Interesariusz {
        doc /* Rozdziela elementy stanowiska na części do ponownego użycia i materiały do odzysku. */
        :>> nazwa = "Zespół demontażu";
        :>> etap = "Wycofanie z eksploatacji";
        :>> wplyw = "mały";
    }

    concern def Potrzeba {
        subject sortownik : Sortownik;
        attribute rodzaj : String;       // F – funkcja, J – jakość, O – ograniczenie.
        attribute zrodlo : String;       // W – ustalenie z rozmowy, L – literatura, N – norma, Z – założenie studenta.
        attribute priorytet : String;    // MoSCoW: M – musi, S – powinna, C – może, W – poza bieżącą wersją.
        attribute podstawa : String;     // Dokument lub jawne założenie wraz z zakresem wniosku.
        attribute adres [0..1] : String; // Publiczny adres źródła, o ile dotyczy.
    }

    concern <'N-ZM-01'> trzyFrakcje : Potrzeba {
        doc /* Zamawiający chce otrzymać podkładki rozdzielone na trzy ustalone rozmiary, aby móc osobno odbierać każdy rozmiar. */
        subject :>> sortownik;
        stakeholder interesariusz : Zamawiajacy;
        :>> rodzaj = "F";
        :>> zrodlo = "W";
        :>> priorytet = "M";
        :>> podstawa = "Notatka S2, rozdz. 1. Parafraza udokumentowanej decyzji z przeglądu S1 o trzech frakcjach podkładek według rozmiaru.";
    }

    concern <'N-ZM-02'> czwartaFrakcja : Potrzeba {
        doc /* Zamawiający chce osobno otrzymać wszystko, czego nie przypisano do trzech rozmiarów, aby oddzielić elementy nieskategoryzowane od posortowanych podkładek. */
        subject :>> sortownik;
        stakeholder interesariusz : Zamawiajacy;
        :>> rodzaj = "F";
        :>> zrodlo = "W";
        :>> priorytet = "M";
        :>> podstawa = "Notatka S2, rozdz. 1. Parafraza udokumentowanej decyzji z przeglądu S1 o czwartej frakcji.";
    }

    concern <'N-ZM-03'> tempoPartii : Potrzeba {
        doc /* Zamawiający chce odbierać posortowane sztuki w tempie pracy montażowni, aby zwroty nie gromadziły się w magazynie. */
        subject :>> sortownik;
        stakeholder interesariusz : Zamawiajacy;
        :>> rodzaj = "J";
        :>> zrodlo = "Z";
        :>> priorytet = "S";
        :>> podstawa = "Karta projektu S1 v1, „Kryteria sukcesu”. Roboczy cel 30 szt./min na wyjściach w stanie ustalonym. Rozmowa R-03.";
        // Konflikt K-01 z N-JK-01.
    }

    concern <'N-ZM-04'> zmianaAsortymentu : Potrzeba {
        doc /* Zamawiający chce zmienić zestaw trzech rozmiarów między zleceniami, aby obsłużyć inną partię zwrotów. */
        subject :>> sortownik;
        stakeholder interesariusz : Zamawiajacy;
        :>> rodzaj = "F";
        :>> zrodlo = "Z";
        :>> priorytet = "C";
        :>> podstawa = "Notatka S2, rozdz. 4. Propozycja przezbrojenia na kolejne zlecenie. Rozmowa R-09.";
        // Konflikt K-03 z N-ZM-05.
    }

    concern <'N-ZM-05'> kosztStanowiska : Potrzeba {
        doc /* Zamawiający chce zmieścić koszt zakupu w budżecie stanowiska, aby móc sfinansować jego uruchomienie. */
        subject :>> sortownik;
        stakeholder interesariusz : Zamawiajacy;
        :>> rodzaj = "O";
        :>> zrodlo = "Z";
        :>> priorytet = "S";
        :>> podstawa = "Notatka S2, rozdz. 3.6–3.7. Budżet i jego górna granica do uzgodnienia z zamawiającym.";
        // Konflikt K-03 z N-ZM-04.
    }

    concern <'N-OP-01'> nadzorPartii : Potrzeba {
        doc /* Operator chce obsłużyć partię bez ręcznego przypisywania kolejnych sztuk do rozmiarów, aby móc jednocześnie nadzorować przebieg sortowania. */
        subject :>> sortownik;
        stakeholder interesariusz : Operator;
        :>> rodzaj = "F";
        :>> zrodlo = "Z";
        :>> priorytet = "M";
        :>> podstawa = "Notatka S2, rozdz. 3.4 i 9. Hipoteza o podziale czynności. Rozmowa R-07.";
    }

    concern <'N-OP-02'> rozpoznaniePrzerwy : Potrzeba {
        doc /* Operator chce wiedzieć, kiedy i z jakiego powodu sortowanie zostało przerwane, aby zdecydować, czy może sam wznowić pracę. */
        subject :>> sortownik;
        stakeholder interesariusz : Operator;
        :>> rodzaj = "F";
        :>> zrodlo = "Z";
        :>> priorytet = "S";
        :>> podstawa = "Karta projektu S1 v1, „Granica systemu” i „Ryzyka i sposób postępowania”. Hipoteza obsługi przerwy. Rozmowa R-07.";
    }

    concern <'N-OP-03'> koniecPartii : Potrzeba {
        doc /* Operator chce rozpoznać koniec bieżącej partii, aby kolejny wsad nie zmieszał się z poprzednim. */
        subject :>> sortownik;
        stakeholder interesariusz : Operator;
        :>> rodzaj = "F";
        :>> zrodlo = "Z";
        :>> priorytet = "M";
        :>> podstawa = "Notatka S2, rozdz. 9. Hipoteza o oddzielnym rozliczaniu partii. Rozmowa R-06.";
    }

    concern <'N-OP-04'> odbiorPojemnika : Potrzeba {
        doc /* Operator chce wymienić pełny pojemnik bez utraty przypisania rozmiaru, aby podkładki nadal trafiały do właściwej frakcji. */
        subject :>> sortownik;
        stakeholder interesariusz : Operator;
        :>> rodzaj = "F";
        :>> zrodlo = "Z";
        :>> priorytet = "S";
        :>> podstawa = "Notatka S2, załącznik B1. Rozwinięcie przykładowej roli operatora przy odbiorze frakcji.";
    }

    concern <'N-JK-01'> czystoscFrakcji : Potrzeba {
        doc /* Dział jakości chce mieć jednorodne frakcje użytkowe, aby w partii wydanej na montaż nie pojawił się niewłaściwy rozmiar ani obcy element. */
        subject :>> sortownik;
        stakeholder interesariusz : DzialJakosci;
        :>> rodzaj = "J";
        :>> zrodlo = "Z";
        :>> priorytet = "M";
        :>> podstawa = "Notatka S2, załącznik B2. Hipoteza potrzeb działu jakości. Rozmowa R-04.";
        // Konflikt K-01 z N-ZM-03.
    }

    concern <'N-JK-02'> przypadekWatpliwy : Potrzeba {
        doc /* Dział jakości chce odseparować sztukę, której rozmiaru lub przydatności nie można wiarygodnie ocenić, aby wątpliwy element nie trafił do montażu. */
        subject :>> sortownik;
        stakeholder interesariusz : DzialJakosci;
        :>> rodzaj = "F";
        :>> zrodlo = "Z";
        :>> priorytet = "M";
        :>> podstawa = "Notatka S2, rozdz. 4 i 9. Reguła dla wykrywalnego uszkodzenia lub niepewnej oceny wymaga potwierdzenia. Rozmowa R-02.";
        // Konflikt K-02 z N-MG-02.
    }

    concern <'N-JK-03'> zgodnoscZOdbiorem : Potrzeba {
        doc /* Dział jakości chce porównać docelową frakcję każdej znanej sztuki z miejscem jej faktycznego odbioru, aby ocenić skuteczność całego sortowania. */
        subject :>> sortownik;
        stakeholder interesariusz : DzialJakosci;
        :>> rodzaj = "F";
        :>> zrodlo = "Z";
        :>> priorytet = "M";
        :>> podstawa = "Karta projektu S1 v1, „Kryteria sukcesu”. Robocza metoda oceny na partii z niezależnym oznaczeniem sztuk. Rozmowa R-04.";
    }

    concern <'N-JK-04'> kryteriaWymiarowe : Potrzeba {
        doc /* Dział jakości chce posługiwać się granicznymi wymiarami wybranej rodziny podkładek, aby ocenić rozmiar sztuk bliskich granicy dopuszczalnego zakresu. */
        subject :>> sortownik;
        stakeholder interesariusz : DzialJakosci;
        :>> rodzaj = "O";
        :>> zrodlo = "N";
        :>> priorytet = "M";
        :>> podstawa = "ISO 7089:2000, tabela 1. Podstawa wymiarowa dla proponowanej rodziny. Wybór rodziny i potrzeba organizacyjna są propozycją projektu.";
        :>> adres = "https://www.iso.org/standard/13666.html";
    }

    concern <'N-JK-05'> widoczneUszkodzenia : Potrzeba {
        doc /* Dział jakości chce ustalić, które uszkodzenia widać na dostępnych obserwacjach, aby objąć odbiorem wady możliwe do odróżnienia w tych warunkach. */
        subject :>> sortownik;
        stakeholder interesariusz : DzialJakosci;
        :>> rodzaj = "F";
        :>> zrodlo = "L";
        :>> priorytet = "S";
        :>> podstawa = "Brambilla i in. (2023), rozdz. 3–5. Wniosek z badań widocznych wad podkładek z uzębieniem. Zakres wad podkładek płaskich wymaga uzgodnienia.";
        :>> adres = "https://doi.org/10.3390/s23052539";
    }

    concern <'N-MG-01'> licznoscFrakcji : Potrzeba {
        doc /* Magazynier chce poznać liczbę sztuk odebranych w każdej z czterech frakcji, aby rozliczyć partię zwrotów. */
        subject :>> sortownik;
        stakeholder interesariusz : Magazynier;
        :>> rodzaj = "F";
        :>> zrodlo = "Z";
        :>> priorytet = "S";
        :>> podstawa = "Notatka S2, rozdz. 4 i 9. Hipoteza o odbiorcy informacji o partii. Rozmowa R-06.";
    }

    concern <'N-MG-02'> odzyskDobrych : Potrzeba {
        doc /* Magazynier chce odzyskać możliwie wiele przydatnych podkładek wybranych rozmiarów, aby ograniczyć ponowne przeglądanie frakcji czwartej. */
        subject :>> sortownik;
        stakeholder interesariusz : Magazynier;
        :>> rodzaj = "J";
        :>> zrodlo = "Z";
        :>> priorytet = "S";
        :>> podstawa = "Notatka S2, rozdz. 4 i 9. Hipoteza o koszcie ręcznej kontroli poprawnych sztuk skierowanych do frakcji 4. Rozmowa R-04.";
        // Konflikt K-02 z N-JK-02.
    }

    concern <'N-MG-03'> identyfikacjaPartii : Potrzeba {
        doc /* Magazynier chce przypisać wynik do właściwej partii wejściowej, aby wyjaśnić ewentualne różnice przy zwrocie na stan magazynu. */
        subject :>> sortownik;
        stakeholder interesariusz : Magazynier;
        :>> rodzaj = "F";
        :>> zrodlo = "Z";
        :>> priorytet = "S";
        :>> podstawa = "Scenariusz A z S1, „Miejsce i cel”. Hipoteza o pochodzeniu z wymieszanych zwrotów. Rozmowa R-06.";
    }

    concern <'N-IN-01'> dostepneMedia : Potrzeba {
        doc /* Integrator stanowiska chce korzystać z zasobów dostępnych na miejscu instalacji, aby zakład mógł uruchomić sortownik bez przebudowy infrastruktury. */
        subject :>> sortownik;
        stakeholder interesariusz : Integrator;
        :>> rodzaj = "O";
        :>> zrodlo = "Z";
        :>> priorytet = "M";
        :>> podstawa = "Notatka S2, rozdz. 3.3 i 9. Dostępne zasilanie i sprężone powietrze wymagają sprawdzenia na stanowisku. Rozmowa R-08.";
    }

    concern <'N-IN-02'> warunkiPrzekazania : Potrzeba {
        doc /* Integrator stanowiska chce znać dopuszczalny sposób przekazania sztuki do sortownika, aby uzgodnić współpracę z podawaniem po stronie zakładu. */
        subject :>> sortownik;
        stakeholder interesariusz : Integrator;
        :>> rodzaj = "F";
        :>> zrodlo = "Z";
        :>> priorytet = "M";
        :>> podstawa = "Karta projektu S1 v1, „Granica systemu”. Założono pojedynczą, płasko ułożoną sztukę na wejściu. Rozmowa R-07.";
    }

    concern <'N-IN-03'> dostepnaPrzestrzen : Potrzeba {
        doc /* Integrator stanowiska chce zmieścić stanowisko w dostępnej przestrzeni, aby pozostawić miejsce na obsługę i odbiór czterech frakcji. */
        subject :>> sortownik;
        stakeholder interesariusz : Integrator;
        :>> rodzaj = "O";
        :>> zrodlo = "Z";
        :>> priorytet = "S";
        :>> podstawa = "Notatka S2, rozdz. 3.3 i 3.6. Wymiary miejsca instalacji i stref dostępu są nieznane. Rozmowa R-08.";
    }

    concern <'N-UR-01'> czyszczenie : Potrzeba {
        doc /* Utrzymanie ruchu chce usunąć zabrudzenia nagromadzone podczas sortowania, aby przywrócić powtarzalność rozdziału. */
        subject :>> sortownik;
        stakeholder interesariusz : UtrzymanieRuchu;
        :>> rodzaj = "F";
        :>> zrodlo = "Z";
        :>> priorytet = "S";
        :>> podstawa = "Notatka S2, rozdz. 3.3 i 4. Hipoteza o czyszczeniu elementów mających kontakt z rzeczywistym wsadem.";
    }

    concern <'N-UR-02'> wznowienie : Potrzeba {
        doc /* Utrzymanie ruchu chce przywrócić pracę po zacięciu w krótkim czasie, aby ograniczyć przestój stanowiska. */
        subject :>> sortownik;
        stakeholder interesariusz : UtrzymanieRuchu;
        :>> rodzaj = "J";
        :>> zrodlo = "Z";
        :>> priorytet = "S";
        :>> podstawa = "Notatka S2, rozdz. 3.3, etap utrzymania. Do potwierdzenia przez serwis. Rozmowa R-07.";
    }

    concern <'N-UR-03'> sprawdzeniePoObsludze : Potrzeba {
        doc /* Utrzymanie ruchu chce po obsłudze sprawdzić, czy sortownik nadal prawidłowo rozdziela znane sztuki, aby móc przekazać go operatorowi. */
        subject :>> sortownik;
        stakeholder interesariusz : UtrzymanieRuchu;
        :>> rodzaj = "F";
        :>> zrodlo = "Z";
        :>> priorytet = "M";
        :>> podstawa = "Notatka S2, rozdz. 3.3. Hipoteza o potwierdzeniu gotowości na zestawie kontrolnym po serwisie.";
    }

    concern <'N-BH-01'> stanDoInterwencji : Potrzeba {
        doc /* Służba BHP chce znać warunki bezpiecznego dostępu do strefy zacięcia, aby ograniczyć narażenie pracownika podczas interwencji. */
        subject :>> sortownik;
        stakeholder interesariusz : SluzbaBHP;
        :>> rodzaj = "J";
        :>> zrodlo = "Z";
        :>> priorytet = "M";
        :>> podstawa = "Notatka S2, rozdz. 3.3, etap bezpieczeństwa. Hipoteza interesariusza do konsultacji z osobą odpowiedzialną za BHP.";
    }

    concern <'N-BH-02'> wznowienieKontrolowane : Potrzeba {
        doc /* Służba BHP chce zapewnić pracownikom kontrolę nad wznowieniem ruchu po interwencji, aby uniknąć zaskoczenia osoby przebywającej przy stanowisku. */
        subject :>> sortownik;
        stakeholder interesariusz : SluzbaBHP;
        :>> rodzaj = "F";
        :>> zrodlo = "Z";
        :>> priorytet = "M";
        :>> podstawa = "Notatka S2, rozdz. 3.3, etap bezpieczeństwa. Hipoteza do konsultacji z zakładem w analizie ryzyka.";
    }

    concern <'N-DO-01'> rozdzielenieOdpadow : Potrzeba {
        doc /* Zespół demontażu chce rozpoznać części nadające się do odzysku, aby po wycofaniu stanowiska przekazać je do odpowiednich odbiorców. */
        subject :>> sortownik;
        stakeholder interesariusz : ZespolDemontazu;
        :>> rodzaj = "F";
        :>> zrodlo = "Z";
        :>> priorytet = "C";
        :>> podstawa = "Notatka S2, rozdz. 3.3, etap wycofania z eksploatacji. Hipoteza do konsultacji z zakładem.";
    }

    // Konflikty potrzeb
    comment <'K-01'> tempoICzystosc about tempoPartii, czystoscFrakcji
        /* Zależność. Przy krótszych odstępach między sztukami maleje czas na ocenę i skierowanie konkretnej podkładki. Wzrost tempa może zwiększyć domieszki w odbiorach użytkowych.
           Do rozstrzygnięcia. W S4 uzgodnić tempo i dopuszczalne domieszki. W porównaniu wariantów zestawić oba wyniki dla tej samej partii. */

    comment <'K-02'> czystoscIOdzysk about przypadekWatpliwy, odzyskDobrych
        /* Zależność. Ostrożne kierowanie przypadków niejednoznacznych do F4 chroni frakcje użytkowe, ale zwiększa liczbę dobrych sztuk wymagających ponownej kontroli.
           Do rozstrzygnięcia. Dla tej samej próby osobno policzyć elementy obce w F1–F3 i pełnowartościowe podkładki skierowane do F4. */

    comment <'K-03'> kosztIZmianaRozmiarow about kosztStanowiska, zmianaAsortymentu
        /* Zależność. Możliwość łatwej zmiany zestawu rozmiarów może zwiększyć koszt zakupu lub uruchomienia. Jej wartość zależy od częstości zmian asortymentu.
           Do rozstrzygnięcia. W S4 potwierdzić budżet i częstość zmian. W S6 porównać koszt wariantów oraz czas przezbrojenia. */

    // Pytania otwarte do zamawiającego
    comment <'P-01'> pochodzenie about trzyFrakcje, identyfikacjaPartii
        /* Pytanie. Skąd przychodzi wsad i jakie inne przedmioty trafiają do niego w praktyce?
           Punkt wyjścia. Scenariusz roboczy zakłada zwroty z montażu. Do doboru próby potrzebny jest opis lub próbka rzeczywistego wsadu. */

    comment <'P-02'> wyborRozmiarow about trzyFrakcje, kryteriaWymiarowe
        /* Pytanie. Czy M6, M8 i M10 z jednej rodziny podkładek płaskich odpowiadają najczęstszym zwrotom?
           Punkt wyjścia. Wielkości i rodzina są propozycją studenta. Do przeglądu można je zmienić. */

    comment <'P-03'> stanPowierzchni about widoczneUszkodzenia, czyszczenie
        /* Pytanie. Jak często powierzchnie bywają zaolejone lub brudne i jakie wady mają być wykrywane?
           Punkt wyjścia. Punktem odniesienia są czyste i suche sztuki. Oddzielnie trzeba ustalić dopuszczalny stan powierzchni oraz wadę możliwą do zaobserwowania. */

    comment <'P-04'> regulaUszkodzen about czwartaFrakcja, przypadekWatpliwy, widoczneUszkodzenia
        /* Pytanie. Które wykrywalne uszkodzenia dyskwalifikują podkładkę o właściwym rozmiarze i dokąd skierować sztukę niepewną?
           Punkt wyjścia. Roboczo do F4 trafia sztuka z widoczną wadą dyskwalifikującą lub bez wiarygodnej oceny. */

    comment <'P-05'> losReszty about odzyskDobrych, czwartaFrakcja
        /* Pytanie. Kto odbiera F4 i decyduje o kontroli ręcznej, ponownym sortowaniu lub złomowaniu?
           Punkt wyjścia. Propozycją jest kontrola ręczna po odbiorze. Dalsza decyzja należy do zakładu. */

    comment <'P-06'> partiaITempo about tempoPartii, zgodnoscZOdbiorem
        /* Pytanie. Jakie są rozmiar i skład zwykłej partii, oczekiwana wydajność oraz błędy dopuszczalne dla poszczególnych frakcji?
           Punkt wyjścia. Próba 100 sztuk w proporcjach 30/30/30/10, cel 30 szt./min i 95% poprawnych skierowań są propozycjami do oceny. */

    comment <'P-07'> warunkiStanowiska about dostepneMedia, dostepnaPrzestrzen
        /* Pytanie. Jakie zasilanie i media są dostępne oraz ile miejsca pozostaje na stanowisko i odbiór pojemników?
           Punkt wyjścia. Potrzebne są dane miejsca instalacji i stref obsługi. Dostępność sprężonego powietrza pozostaje otwarta. */

    comment <'P-08'> odbiorWynikow about licznoscFrakcji, identyfikacjaPartii
        /* Pytanie. Kto potrzebuje wyników liczbowych i jak długo trzeba je przechowywać?
           Punkt wyjścia. Roboczym odbiorcą wyniku jest magazynier rozliczający zwrot. Zakres zapisu należy uzgodnić. */

    comment <'P-09'> granicaPodawania about warunkiPrzekazania, nadzorPartii, przypadekWatpliwy
        /* Pytanie. Kto rozdziela wsad na pojedyncze płasko ułożone sztuki i jak postąpić ze sztukami stykającymi się lub nałożonymi?
           Punkt wyjścia. Scenariusz S1 zakłada przygotowanie podawania poza sortownikiem. W próbie trzeba udokumentować sposób podania. */

    comment <'P-10'> kosztIPrzezbrojenie about zmianaAsortymentu, kosztStanowiska
        /* Pytanie. Jaki jest budżet i jak często zakład zmienia zestaw trzech sortowanych rozmiarów?
           Punkt wyjścia. Odpowiedź pozwoli zestawić korzyść z przezbrojenia z kosztem urządzenia. */

    comment <'P-11'> bezpiecznySerwis about wznowienie, stanDoInterwencji, wznowienieKontrolowane
        /* Pytanie. Jak zakład organizuje interwencje przy zacięciu i kto potwierdza gotowość do ponownego uruchomienia?
           Punkt wyjścia. Szczegóły trzeba uzgodnić z osobami odpowiedzialnymi za utrzymanie ruchu i BHP. */

    // Rozmowa handlowa z kierownikiem montażowni. Wszystkie wypowiedzi są symulacją.
    comment <'R-01'> wynikZlecenia about trzyFrakcje, czwartaFrakcja, kryteriaWymiarowe
        /* Handlowiec. Co ma Pan dostać po zakończeniu sortowania?
           Klient. Chcę oddzielnie odebrać każdy z trzech rozmiarów podkładek. Pozostałe elementy chcę dostać razem. Na pierwszą próbę zaproponowałbym M6, M8 i M10.
           Odbiór. Oddzielnie odebrać F1, F2, F3 i F4. W próbie wskazać docelowy odbiór każdej znanej sztuki, a potem sprawdzić, gdzie trafiła.
           Status. Z. Podział na trzy rozmiary i F4 ustalono na przeglądzie S1 i zapisano w rozdz. 1 notatki S2. Konkretne rozmiary są propozycją. */

    comment <'R-02'> uszkodzoneElementy about czwartaFrakcja, przypadekWatpliwy, widoczneUszkodzenia
        /* Handlowiec. A jeśli przyjdzie krzywa podkładka M8 albo dwie sztuki zsuną się razem?
           Klient. Widocznie odkształconą podkładkę i parę, której nie uda się rozróżnić, odłożyłbym do F4. Magazyn może je ręcznie przejrzeć. Chcę wcześniej uzgodnić, jakie uszkodzenie dyskwalifikuje sztukę.
           Odbiór. Do próby włączyć obcy element, sztukę z uzgodnioną widoczną wadą i parę stykających się sztuk. Przed próbą określić oczekiwany odbiór i sposób rozliczenia obu sztuk pary.
           Status. Z. Reguła dla wad, stykających się sztuk i dalszy los F4 czekają na potwierdzenie. */

    comment <'R-03'> wydajnoscIOkno about tempoPartii, warunkiPrzekazania
        /* Handlowiec. Po czym pozna Pan, że stanowisko nadąża za pracą montażowni?
           Klient. Roboczo przyjmijmy 30 sztuk na minutę, gdy stanowisko pracuje już równomiernie. Przy zwrocie liczy się dla mnie rzeczywisty odbiór, a nie liczba elementów podanych na wejście.
           Odbiór. Uzgodnić okno obserwacji w stanie ustalonym. Policzyć wszystkie sztuki na czterech wyjściach i podzielić przez długość okna w minutach. Roboczy próg wynosi co najmniej 30 szt./min.
           Status. Z. Cel z karty projektu S1 v1, do potwierdzenia. Wielkość rzeczywistej partii pozostaje pytaniem P-06. */

    comment <'R-04'> rozliczeniePomylek about czystoscFrakcji, zgodnoscZOdbiorem, odzyskDobrych
        /* Handlowiec. Jak rozliczyć sztukę, która trafi w niewłaściwe miejsce?
           Klient. Obcy element prawidłowo odebrany w F4 to poprawny wynik. Dobra M8 omyłkowo skierowana do F4 to strata odzysku. Chciałbym widzieć oba przypadki w wynikach próby.
           Odbiór. Robocza próba ma 100 sztuk z etykietami F1/F2/F3/F4 w liczbie 30/30/30/10. Porównać odbiór z etykietą. Cel to co najmniej 95 poprawnych skierowań na 100 podanych sztuk. Sztuka zagubiona jest błędem. Wykazać pomyłki osobno dla każdej frakcji.
           Status. Z. Liczność i skład próby są propozycją S2. Próg 95% pochodzi z karty S1 v1 i wymaga potwierdzenia. */

    comment <'R-05'> czysteSuche about przypadekWatpliwy, widoczneUszkodzenia, czyszczenie
        /* Handlowiec. W jakim stanie najłatwiej będzie przygotować podkładki na pierwszą próbę?
           Klient. Zacznijmy od czystych, suchych sztuk z jednej rodziny. Chciałbym osobno ocenić, co zmieni olej albo brud. Nie zakładam, że wszystkie rzeczywiste zwroty będą tak samo czyste.
           Odbiór. Opisać stan powierzchni partii bazowej. Zestawić wyniki oddzielnej próby ze sztukami zabrudzonymi lub zaolejonymi po uzgodnieniu warunków oraz etykiet referencyjnych.
           Status. Z. Stan zwrotów i lista wad są otwarte. Wyniki obu prób będą porównywalne po ustaleniu warunków. */

    comment <'R-06'> partiaIRaport about koniecPartii, licznoscFrakcji, identyfikacjaPartii
        /* Handlowiec. Co powinien móc sprawdzić magazynier po odbiorze?
           Klient. Chcę, żeby magazynier widział numer partii i liczbę sztuk w każdym odbiorze. Gdy sztuki brakuje, trzeba móc wyjaśnić różnicę przed przyjęciem zwrotu na stan.
           Odbiór. W dwóch kolejnych oznaczonych partiach porównać cztery wyniki odbiorów z niezależnym przeliczeniem. Sprawdzić przypisanie do partii i odnotować różnicę względem liczby wejściowej.
           Status. Z. Odbiorca, forma i czas przechowywania wyniku wymagają odpowiedzi na P-08. */

    comment <'R-07'> obslugaWejscia about warunkiPrzekazania, nadzorPartii, rozpoznaniePrzerwy, wznowienie
        /* Handlowiec. Co zrobi operator, a w którym miejscu zaczyna się odpowiedzialność sortownika?
           Klient. Do pierwszej próby podawałbym pojedyncze sztuki na płasko. Operator ma nadzorować przebieg i wiedzieć, kiedy sortowanie stanęło. Dopiero po obejrzeniu stanowiska potwierdzimy, kto przygotuje podawanie.
           Odbiór. Na próbie wskazać miejsce przekazania sztuki. Przeprowadzić sortowanie w uzgodnionych warunkach i udokumentować reakcję obsługi na symulowaną przerwę.
           Status. Z. Założenie granicy systemu z karty S1 v1. Odpowiedzialność za separację oczekuje na decyzję. */

    comment <'R-08'> mediaIMiejsce about dostepneMedia, dostepnaPrzestrzen
        /* Handlowiec. Co trzeba sprawdzić w montażowni przed wyborem urządzenia?
           Klient. Ile miejsca zostanie przy pojemnikach i jakie mamy media. Na tym etapie nie potwierdzę, że w punkcie instalacji jest sprężone powietrze.
           Odbiór. Zebrać dane o dostępnej przestrzeni i mediach na stanowisku. Przy odbiorze projektu porównać zapotrzebowanie wariantu z tymi danymi.
           Status. Z. Rzeczywiste wymiary, zasilanie i dostępność powietrza wymagają sprawdzenia. */

    comment <'R-09'> kolejnyAsortyment about zmianaAsortymentu, kosztStanowiska
        /* Handlowiec. Czy za kilka miesięcy zakład może chcieć sortować inne rozmiary?
           Klient. To dla nas cenna możliwość, jeśli nie zwiększy nadmiernie kosztów. Najpierw chcę poznać cenę i czas zmiany zestawu. Ten wariant ma niższy priorytet niż poprawny odbiór czterech frakcji.
           Odbiór. Jeżeli zamawiający zatwierdzi potrzebę, porównać koszt oraz czas zmiany asortymentu dla dwóch zaproponowanych wariantów w S6.
           Status. Z. Zakres przezbrojenia i budżet pozostają do uzgodnienia. */

}

