package S01Przenosnik {
    private import ScalarValues::*;

    item def Detal;
    port def TransportDetalu {
        out item detal : Detal;
    }
    port def SygnalObecnosci {
        out attribute obecny : Boolean;
    }

    part def Podajnik {
        port wyjscie : TransportDetalu;
    }
    part def Odbiornik {
        port wejscie : ~TransportDetalu;
    }
    part def OperatorStanowiska;
    part def CzujnikObecnosci {
        port wyjscie : SygnalObecnosci;
    }
    part def Sterownik {
        port wejscie : ~SygnalObecnosci;
    }

    part def Przenosnik {
        doc /* Granica układu obejmuje taśmę, czujnik obecności i sterownik.
               Detal wjeżdża przez wejście i opuszcza układ przez wyjście. */
        port wejscie : ~TransportDetalu;
        port wyjscie : TransportDetalu;
        part tasma;
        part czujnik : CzujnikObecnosci;
        part sterownik : Sterownik;
        connect czujnik.wyjscie to sterownik.wejscie;

        attribute czasTransportuS : Real;
        attribute opoznienieSygnaluMs : Real;
        attribute liczbaPoprawnychZgloszen : Integer;
    }

    part stanowisko {
        part podajnik : Podajnik;
        part przenosnik : Przenosnik;
        part odbiornik : Odbiornik;
        part operatorStanowiska : OperatorStanowiska;
        connect podajnik.wyjscie to przenosnik.wejscie;
        connect przenosnik.wyjscie to odbiornik.wejscie;

        requirement <'P-01'> terminTransportu {
            doc /* W pracy ustalonej pojedynczy detal ma opuścić wyjście
                   najpóźniej 5 s po przekroczeniu wejścia. Zmierzyć różnicę
                   znaczników czasu dla każdego z 20 osobno podanych detali. */
            subject badany : Przenosnik = przenosnik;
            require constraint { badany.czasTransportuS <= 5 }
        }
        requirement <'P-02'> czasDetekcji {
            doc /* Od przecięcia osi czujnika przez przednią krawędź detalu
                   do zmiany stanu wejścia sterownika na TRUE może minąć
                   najwyżej 100 ms. Sprawdzić każdy z 20 przejazdów. */
            subject badany : Przenosnik = przenosnik;
            require constraint { badany.opoznienieSygnaluMs <= 100 }
        }
        requirement <'P-03'> zgodnoscZgloszen {
            doc /* Dla 20 osobno podanych detali sterownik ma zarejestrować
                   dokładnie jedno zbocze narastające na każdy przejazd.
                   Policzyć przejazdy mające dokładnie jedno zgłoszenie. */
            subject badany : Przenosnik = przenosnik;
            require constraint { badany.liczbaPoprawnychZgloszen == 20 }
        }

        use case <'UC-01'> transportujDetal {
            doc /* Warunek początkowy: napęd pracuje, taśma jest pusta.
                   Operator podaje pojedynczy detal przez podajnik.
                   Przenośnik przesuwa detal przez strefę czujnika.
                   Czujnik sygnalizuje obecność, a sterownik rejestruje
                   zgłoszenie. Detal trafia do odbiornika. */
            subject uklad : Przenosnik = przenosnik;
            actor obslugujacy : OperatorStanowiska = operatorStanowiska;
            objective {
                doc /* Operator przekazuje detal do odbiornika i otrzymuje
                       potwierdzenie przejazdu w rejestrze sterownika. */
            }
        }
    }
}
