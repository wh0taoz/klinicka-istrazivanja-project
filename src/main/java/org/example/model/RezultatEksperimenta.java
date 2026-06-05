package org.example.model;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class RezultatEksperimenta {

    private int izvodjenje_id;
    private String naziv_istrazivanja;
    private String bolnica;
    private String datum_zavrsetka;
    private int trajanje_dana;
    private int broj_pacijenata;
    private String zakljucak;
    private String istrazivac_vodeci;
    private String status_publikacije;

    public RezultatEksperimenta(int izvodjenje_id, String naziv_istrazivanja, String bolnica,
                                String datum_zavrsetka, int trajanje_dana, int broj_pacijenata,
                                String zakljucak, String istrazivac_vodeci, String status_publikacije) {
        this.izvodjenje_id = izvodjenje_id;
        this.naziv_istrazivanja = naziv_istrazivanja;
        this.bolnica = bolnica;
        this.datum_zavrsetka = datum_zavrsetka;
        this.trajanje_dana = trajanje_dana;
        this.broj_pacijenata = broj_pacijenata;
        this.zakljucak = zakljucak;
        this.istrazivac_vodeci = istrazivac_vodeci;
        this.status_publikacije = status_publikacije;
    }

    @Override
    public String toString() {
        return naziv_istrazivanja + " (" + bolnica + ")";
    }
}