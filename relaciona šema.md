bolnica(***bolnica_id***, naziv, adresa)

protokol(***protokol_id***, naziv, id_oznaka, opis)

istrazivac(***istrazivac_id***, ime, prezime, email, kvalifikacije, tip)

tip_instrumenta(***tip_id***, naziv, opis)

supstanca(***supstanca_id***, naziv, hemijski_sastav, izvor, napomena)

pacijent(***pacijent_id***, ime, prezime, datum_rodjenja, medicinska_istorija, napomena)

instrument(***instrument_id***, ~bolnica_id~, ~tip_id~, datum_nabavke, datum_proizvodnje)

bolnica_pacijent(***~bolnica_id~, ~pacijent_id~***, status_prisustva, datum_prijema, iskljucivo)

bolnica_supstanca(***~bolnica_id~, ~supstanca_id~***, dostupna_kolicina, status)

istrazivanje(***istrazivanje_id***, naziv, ~protokol_id~)

dizajner_istrazivanja(***~istrazivanje_id~, ~istrazivac_id~***)

istrazivanje_supstanca(***~istrazivanje_id~, ~supstanca_id~***, potrebna_kolicina)

istrazivanje_tip_instrumenta(***~istrazivanje_id~, ~tip_id~***)

izvodjenje(***izvodjenje_id***, ~istrazivanje_id~, ~bolnica_id~, datum, status)

ucesnik_izvodjenja(***~izvodjenje_id~, ~istrazivac_id~***, uloga, putanja_beleske)

termin(***termin_id***, ~izvodjenje_id~, datum, vreme_pocetka, vreme_zavrsetka)

utrosak_supstance(***~termin_id~, ~supstanca_id~***, ~bolnica_id~, kolicina)

utrosak_instrumenta(***~termin_id~, ~instrument_id~***)