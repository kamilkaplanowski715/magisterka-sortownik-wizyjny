package S01Cwiczenia {
    private import ScalarValues::*;

    port def Rozkaz {
        out attribute wlaczony : Boolean;
    }
    part def Przycisk {
        port wyjscie : Rozkaz;
    }
    part def Lampka {
        attribute czasReakcjiMs : Real;
        port wejscie : ~Rozkaz;
    }
    part def Technik;

    part def Pulpit {
        part przycisk : Przycisk;
        part lampka : Lampka;
        connect przycisk.wyjscie to lampka.wejscie;
    }

    requirement def ReakcjaLampki {
        doc /* Czas od wciśnięcia przycisku do zaświecenia lampki
               ma wynosić maksymalnie 200 ms. */
        subject pulpit : Pulpit;
        require constraint { pulpit.lampka.czasReakcjiMs <= 200 }
    }

    use case def SprawdzLampke {
        subject testowany : Pulpit;
        actor wykonawca : Technik;
        objective {
            doc /* Technik naciska przycisk i sprawdza reakcję lampki. */
        }
    }

    part stanowiskoCwiczeniowe {
        part pulpit : Pulpit;
        part technik : Technik;
        requirement oczekiwanaReakcja : ReakcjaLampki {
            subject :>> pulpit = stanowiskoCwiczeniowe.pulpit;
        }
        use case probaLampki : SprawdzLampke {
            subject :>> testowany = pulpit;
            actor :>> wykonawca = technik;
        }
    }
}
