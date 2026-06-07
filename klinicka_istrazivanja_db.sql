DROP DATABASE IF EXISTS klinicka_istrazivanja;
CREATE DATABASE klinicka_istrazivanja CHARACTER SET utf8mb4;
USE klinicka_istrazivanja;

CREATE TABLE bolnica (
                         bolnica_id   INT          NOT NULL PRIMARY KEY AUTO_INCREMENT,
                         naziv        VARCHAR(100) NOT NULL,
                         adresa       VARCHAR(200) NOT NULL
);

CREATE TABLE protokol (
                          protokol_id  INT          NOT NULL PRIMARY KEY AUTO_INCREMENT,
                          naziv        VARCHAR(100) NOT NULL,
                          id_oznaka    VARCHAR(50)  NOT NULL UNIQUE,
                          opis         TEXT
);

CREATE TABLE istrazivac (
                            istrazivac_id  INT         NOT NULL PRIMARY KEY AUTO_INCREMENT,
                            ime            VARCHAR(50) NOT NULL,
                            prezime        VARCHAR(50) NOT NULL,
                            email          VARCHAR(100) NOT NULL UNIQUE,
                            kvalifikacije  TEXT,
                            tip            ENUM('dizajner', 'izvodjac', 'oba') NOT NULL
);

CREATE TABLE tip_instrumenta (
                                 tip_id  INT          NOT NULL PRIMARY KEY AUTO_INCREMENT,
                                 naziv   VARCHAR(100) NOT NULL,
                                 opis    TEXT
);

CREATE TABLE supstanca (
                           supstanca_id     INT          NOT NULL PRIMARY KEY AUTO_INCREMENT,
                           naziv            VARCHAR(100) NOT NULL,
                           hemijski_sastav  VARCHAR(200),
                           izvor            VARCHAR(100),
                           napomena         TEXT
);

CREATE TABLE pacijent (
                          pacijent_id        INT         NOT NULL PRIMARY KEY AUTO_INCREMENT,
                          ime                VARCHAR(50) NOT NULL,
                          prezime            VARCHAR(50) NOT NULL,
                          datum_rodjenja     DATE        NOT NULL,
                          medicinska_istorija TEXT,
                          napomena           TEXT
);

CREATE TABLE instrument (
                            instrument_id     INT         NOT NULL PRIMARY KEY AUTO_INCREMENT,
                            bolnica_id        INT         NOT NULL,
                            tip_id            INT         NOT NULL,
                            datum_nabavke     DATE        NOT NULL,
                            datum_proizvodnje DATE,
                            FOREIGN KEY (bolnica_id) REFERENCES bolnica(bolnica_id),
                            FOREIGN KEY (tip_id)     REFERENCES tip_instrumenta(tip_id)
);

CREATE TABLE bolnica_pacijent (
                                  bolnica_id       INT         NOT NULL,
                                  pacijent_id      INT         NOT NULL,
                                  status_prisustva ENUM('aktivan', 'otpušten', 'na_čekanju') NOT NULL DEFAULT 'na_čekanju',
                                  datum_prijema    DATE        NOT NULL,
                                  iskljucivo       BOOLEAN     NOT NULL DEFAULT FALSE,
                                  PRIMARY KEY (bolnica_id, pacijent_id),
                                  FOREIGN KEY (bolnica_id)  REFERENCES bolnica(bolnica_id),
                                  FOREIGN KEY (pacijent_id) REFERENCES pacijent(pacijent_id)
);

CREATE TABLE bolnica_supstanca (
                                   bolnica_id        INT         NOT NULL,
                                   supstanca_id      INT         NOT NULL,
                                   dostupna_kolicina DECIMAL(10,2) NOT NULL DEFAULT 0,
                                   status            ENUM('dostupna', 'nedostupna', 'naručena') NOT NULL DEFAULT 'dostupna',
                                   PRIMARY KEY (bolnica_id, supstanca_id),
                                   FOREIGN KEY (bolnica_id)   REFERENCES bolnica(bolnica_id),
                                   FOREIGN KEY (supstanca_id) REFERENCES supstanca(supstanca_id)
);

CREATE TABLE istrazivanje (
                              istrazivanje_id  INT          NOT NULL PRIMARY KEY AUTO_INCREMENT,
                              naziv            VARCHAR(200) NOT NULL,
                              protokol_id      INT          NOT NULL,
                              FOREIGN KEY (protokol_id) REFERENCES protokol(protokol_id)
);

CREATE TABLE dizajner_istrazivanja (
                                       istrazivanje_id  INT NOT NULL,
                                       istrazivac_id    INT NOT NULL,
                                       PRIMARY KEY (istrazivanje_id, istrazivac_id),
                                       FOREIGN KEY (istrazivanje_id) REFERENCES istrazivanje(istrazivanje_id),
                                       FOREIGN KEY (istrazivac_id)   REFERENCES istrazivac(istrazivac_id)
);

CREATE TABLE istrazivanje_supstanca (
                                        istrazivanje_id   INT           NOT NULL,
                                        supstanca_id      INT           NOT NULL,
                                        potrebna_kolicina DECIMAL(10,2) NOT NULL,
                                        PRIMARY KEY (istrazivanje_id, supstanca_id),
                                        FOREIGN KEY (istrazivanje_id) REFERENCES istrazivanje(istrazivanje_id),
                                        FOREIGN KEY (supstanca_id)    REFERENCES supstanca(supstanca_id)
);

CREATE TABLE istrazivanje_tip_instrumenta (
                                              istrazivanje_id  INT NOT NULL,
                                              tip_id           INT NOT NULL,
                                              PRIMARY KEY (istrazivanje_id, tip_id),
                                              FOREIGN KEY (istrazivanje_id) REFERENCES istrazivanje(istrazivanje_id),
                                              FOREIGN KEY (tip_id)          REFERENCES tip_instrumenta(tip_id)
);

CREATE TABLE izvodjenje (
                            izvodjenje_id    INT  NOT NULL PRIMARY KEY AUTO_INCREMENT,
                            istrazivanje_id  INT  NOT NULL,
                            bolnica_id       INT  NOT NULL,
                            datum            DATE NOT NULL,
                            status           ENUM('planirano','zapoceto','otkazano',
                          'uspesno','neuspesno') NOT NULL DEFAULT 'planirano',
                            FOREIGN KEY (istrazivanje_id) REFERENCES istrazivanje(istrazivanje_id),
                            FOREIGN KEY (bolnica_id)      REFERENCES bolnica(bolnica_id)
);

CREATE TABLE ucesnik_izvodjenja (
                                    izvodjenje_id  INT          NOT NULL,
                                    istrazivac_id  INT          NOT NULL,
                                    uloga          VARCHAR(100) NOT NULL,
                                    putanja_beleske VARCHAR(300),
                                    PRIMARY KEY (izvodjenje_id, istrazivac_id),
                                    FOREIGN KEY (izvodjenje_id) REFERENCES izvodjenje(izvodjenje_id),
                                    FOREIGN KEY (istrazivac_id) REFERENCES istrazivac(istrazivac_id)
);

CREATE TABLE termin (
                        termin_id      INT      NOT NULL PRIMARY KEY AUTO_INCREMENT,
                        izvodjenje_id  INT      NOT NULL,
                        datum          DATE     NOT NULL,
                        vreme_pocetka  TIME     NOT NULL,
                        vreme_zavrsetka TIME    NOT NULL,
                        FOREIGN KEY (izvodjenje_id) REFERENCES izvodjenje(izvodjenje_id)
);

CREATE TABLE utrosak_supstance (
                                   termin_id    INT           NOT NULL,
                                   supstanca_id INT           NOT NULL,
                                   bolnica_id   INT           NOT NULL,
                                   kolicina     DECIMAL(10,2) NOT NULL,
                                   PRIMARY KEY (termin_id, supstanca_id),
                                   FOREIGN KEY (termin_id)    REFERENCES termin(termin_id),
                                   FOREIGN KEY (supstanca_id, bolnica_id)
                                       REFERENCES bolnica_supstanca(supstanca_id, bolnica_id)
);

CREATE TABLE utrosak_instrumenta (
                                     termin_id     INT NOT NULL,
                                     instrument_id INT NOT NULL,
                                     PRIMARY KEY (termin_id, instrument_id),
                                     FOREIGN KEY (termin_id)     REFERENCES termin(termin_id),
                                     FOREIGN KEY (instrument_id) REFERENCES instrument(instrument_id)
);

-- pretraga istrazivaca po emailu u proc_obrisi_termin
-- btree jer email ima puno razlicitih vrednosti
-- nije klasterovan jer PK vec jeste; ubrzava WHERE REPLACE(SUBSTRING_INDEX(email,'@',1),'.','') = p_username
CREATE INDEX IX_istrazivac_email ON istrazivac(email);

-- JOIN po bolnica_id (trazenje instrumenata u bolnici)
-- btree jer bolnica_id ima puno razlicitih vrednosti
-- nije klasterovan, ubrzava JOIN instrument ON bolnica_id
CREATE INDEX IX_instrument_bolnica ON instrument(bolnica_id);

-- JOIN po tip_id (trazenje instrumenata odredjenog tipa)
-- bitmap bi bio dobar jer tipova ima ogranicen broj,
-- ali mysql ne podrzava bitmap pa koristimo btree
-- nije klasterovan, ubrzava WHERE tip_id = ?
CREATE INDEX IX_instrument_tip ON instrument(tip_id);

-- filtriranje po statusu supstance u bolnici (dostupna/nedostupna/narucena)
-- bitmap bi bio dobar jer status ima samo 3 vrednosti,
-- ali mysql ne podrzava bitmap pa koristimo btree
-- nije klasterovan, ubrzava WHERE status = ? nad bolnica_supstanca
CREATE INDEX IX_bolnica_supstanca_status ON bolnica_supstanca(status);

-- filtriranje izvodjenja po statusu (planirano/zapoceto/otkazano/uspesno/neuspesno)
-- bitmap bi bio dobar jer status ima samo 5 vrednosti,
-- ali mysql ne podrzava bitmap pa koristimo btree
-- nije klasterovan, ubrzava WHERE status = ? nad izvodjenje
CREATE INDEX IX_izvodjenje_status ON izvodjenje(status);

-- JOIN izvodjenje -> istrazivanje u readAllSaNazivom() i Termin.readAllSaNazivom()
-- btree jer istrazivanje_id ima puno razlicitih vrednosti
-- nije klasterovan, ubrzava JOIN izvodjenje ON istrazivanje_id
CREATE INDEX IX_izvodjenje_istrazivanje ON izvodjenje(istrazivanje_id);

-- JOIN ucesnik_izvodjenja -> istrazivac u proc_obrisi_termin
-- btree jer istrazivac_id ima puno razlicitih vrednosti
-- nije klasterovan, ubrzava WHERE istrazivac_id = ? u proveri ucesca
CREATE INDEX IX_ucesnik_istrazivac ON ucesnik_izvodjenja(istrazivac_id);

-- provera preklapanja sesija u istoj bolnici (datum je uslov u CHECK logici)
-- btree jer datum ima puno razlicitih vrednosti
-- nije klasterovan, ubrzava WHERE datum = ? i ORDER BY datum
CREATE INDEX IX_termin_datum ON termin(datum);

-- JOIN termin -> izvodjenje u Termin.readAllSaNazivom() i proc_obrisi_termin
-- btree jer izvodjenje_id ima puno razlicitih vrednosti
-- nije klasterovan, ubrzava JOIN termin ON izvodjenje_id
CREATE INDEX IX_termin_izvodjenje ON termin(izvodjenje_id);

-- DELETE FROM utrosak_supstance WHERE termin_id = ? u proc_obrisi_termin
-- btree jer termin_id ima puno razlicitih vrednosti
-- nije klasterovan, ubrzava DELETE WHERE termin_id = ? pri brisanju termina
CREATE INDEX IX_utrosak_supstance_termin ON utrosak_supstance(termin_id);

DELIMITER $$
CREATE PROCEDURE proc_promeni_status(
    IN p_izvodjenje_id INT,
    IN p_novi_status ENUM('planirano','zapoceto','otkazano','uspesno','neuspesno')
)
BEGIN
UPDATE izvodjenje
SET status = p_novi_status
WHERE izvodjenje_id = p_izvodjenje_id;
END $$
DELIMITER ;

-- grupa 1, 1
DELIMITER $$
CREATE PROCEDURE proc_nabavi_resurs(
    IN laboratorija_id INT,
        IN resurs_id INT,
        IN kolicina_resursa DECIMAL(10, 2),
        IN max_kolicina DECIMAL(10,2)
)
BEGIN
    DECLARE trenutna_kolicina DECIMAL(10,2) DEFAULT 0;
    SELECT COALESCE(dostupna_kolicina, 0) INTO trenutna_kolicina
    FROM bolnica_supstanca bs
        WHERE bs.bolnica_id = laboratorija_id AND bs.supstanca_id = resurs_id;

    IF trenutna_kolicina + kolicina_resursa > max_kolicina THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Prekoracena dozvoljena kolicina.';
    end if;
    INSERT INTO bolnica_supstanca(bolnica_id, supstanca_id, dostupna_kolicina)
        VALUES(laboratorija_id, resurs_id, kolicina_resursa)
    ON DUPLICATE KEY UPDATE
        dostupna_kolicina = dostupna_kolicina + kolicina_resursa;
END $$
DELIMITER ;

-- grupa 1, 1b
DELIMITER $$
CREATE PROCEDURE proc_duplo_dodavanje()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Nije uspelo' AS poruka;
    END;

    START TRANSACTION
        CALL proc_nabavi_resurs(1, 1, 50.00, 10000.00);
        CALL proc_nabavi_resurs(1, 1, 50.00, 10000.00);
        COMMIT;
        SELECT 'Uspelo' AS poruka;
END $$
DELIMITER ;

-- zad 2
SELECT
    ti.naziv,
    COUNT(DISTINCT inst.instrument_id),
    COUNT(inst.bolnica_id)
FROM tip_instrumenta ti
JOIN instrument inst ON ti.tip_id = inst.tip_id
GROUP BY ti.tip_id, ti.naziv;


DELIMITER $$
CREATE FUNCTION func_najbolji_izvodjac()
RETURNS INT DETERMINISTIC
BEGIN
    DECLARE top_id INT;
    DECLARE top_count INT;
    SELECT COUNT(*) INTO top_count
    FROM (
        SELECT ui.istrazivac_id,
               SUM(iz.status = 'uspesno') / COUNT(*) as uspesnost
            FROM ucesnik_izvodjenja ui
            JOIN izvodjenje iz ON iz.izvodjenje_id = ui.izvodjenje_id
            GROUP BY ui.istrazivac_id
         ) ranked
    WHERE uspesnost = (
        SELECT SUM(iz2.status = 'uspesno') / COUNT(*)
            FROM ucesnik_izvodjenja ui2
            JOIN izvodjenje iz2 ON ui2.izvodjenje_id = iz2.izvodjenje_id
            GROUP BY ui2.istrazivac_id
        );

    IF top_count > 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Vise izvodjaca je jednako dobro.';
    end if;

    SELECT ui1.istrazivac_id INTO top_id
        FROM ucesnik_izvodjenja ui1
        JOIN izvodjenje iz1 ON iz1.izvodjenje_id = ui1.izvodjenje_id
        GROUP BY ui1.istrazivac_id
        ORDER BY SUM(iz1.status = 'uspesno') / COUNT(*) DESC
        LIMIT 1;
    RETURN top_id;
    
END $$
DELIMITER ;

-- uspesnost izvodjaca
SELECT
    d.istrazivac_id,
    i.ime,
    i.prezime,
    COUNT(DISTINCT iz.izvodjenje_id)  AS broj_izvodjenja,
    COUNT(DISTINCT
          CASE WHEN ui.istrazivac_id <> d.istrazivac_id
                   THEN ui.istrazivac_id END
    )                                  AS broj_izvodjaca,
    COUNT(DISTINCT iz.izvodjenje_id) *
    COUNT(DISTINCT
          CASE WHEN ui.istrazivac_id <> d.istrazivac_id
                   THEN ui.istrazivac_id END
    )                                  AS uspesnost
FROM dizajner_istrazivanja d
         JOIN istrazivac i       ON d.istrazivac_id   = i.istrazivac_id
         JOIN izvodjenje iz      ON d.istrazivanje_id = iz.istrazivanje_id
         JOIN ucesnik_izvodjenja ui ON iz.izvodjenje_id = ui.izvodjenje_id
GROUP BY d.istrazivac_id, i.ime, i.prezime;

-- debagovano koriscenjem AI
-- noraboskovic je prvi istrazivac, ima autorizovano brisanje prvog eksperimenta (u listi i po id-u)

DELIMITER $$
CREATE PROCEDURE proc_obrisi_termin(
    IN p_termin_id INT,
    IN p_username VARCHAR(100)
)
BEGIN
    DECLARE v_izvodjenje_id INT;
    DECLARE v_ucesnik INT;

    SELECT izvodjenje_id INTO v_izvodjenje_id
    FROM termin
    WHERE termin_id = p_termin_id;

    -- Umesto username kolone, izvlacimo username iz emaila:
    -- 'simona.mecava@iov.rs' -> 'simona.mecava' -> 'simonamecava'
    SELECT COUNT(*) INTO v_ucesnik
    FROM ucesnik_izvodjenja ui
             JOIN istrazivac i ON ui.istrazivac_id = i.istrazivac_id
    WHERE ui.izvodjenje_id = v_izvodjenje_id
      AND REPLACE(SUBSTRING_INDEX(i.email, '@', 1), '.', '') = p_username;

    IF v_ucesnik = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Nemate pravo da obrisete ovaj termin.';
    END IF;

    START TRANSACTION;

    UPDATE bolnica_supstanca bs
        JOIN utrosak_supstance us ON bs.supstanca_id = us.supstanca_id
            AND bs.bolnica_id = us.bolnica_id
    SET bs.dostupna_kolicina = bs.dostupna_kolicina + us.kolicina
    WHERE us.termin_id = p_termin_id;

    DELETE FROM utrosak_supstance WHERE termin_id = p_termin_id;
    DELETE FROM utrosak_instrumenta WHERE termin_id = p_termin_id;
    DELETE FROM termin WHERE termin_id = p_termin_id;

    COMMIT;
END $$
DELIMITER ;

-- vraca broj aktivnih pacijenata u datoj bolnici
DELIMITER $$
CREATE FUNCTION func_broj_aktivnih_pacijenata(
    p_bolnica_id INT
) RETURNS INT DETERMINISTIC
BEGIN
    DECLARE v_broj INT;
SELECT COUNT(*) INTO v_broj
FROM bolnica_pacijent
WHERE bolnica_id = p_bolnica_id
  AND status_prisustva = 'aktivan';
RETURN v_broj;
END $$
DELIMITER ;

-- testira func_broj_aktivnih_pacijenata za 5 bolnica
DELIMITER $$
CREATE FUNCTION func_test_broj_aktivnih_pacijenata()
    RETURNS BOOLEAN DETERMINISTIC
BEGIN
    IF func_broj_aktivnih_pacijenata(1) >= 0
    AND func_broj_aktivnih_pacijenata(2) >= 0
    AND func_broj_aktivnih_pacijenata(3) >= 0
    AND func_broj_aktivnih_pacijenata(4) >= 0
    AND func_broj_aktivnih_pacijenata(5) >= 0
    THEN RETURN TRUE;
ELSE RETURN FALSE;
END IF;
END $$
DELIMITER ;

-- prikazuje koliko termina ima svako istrazivanje po bolnici
CREATE VIEW v_pregled_istrazivanja AS
SELECT
    i.naziv AS istrazivanje,
    b.naziv AS bolnica,
    COUNT(t.termin_id) AS broj_termina,
    SUM(CASE WHEN iz.status = 'uspesno' THEN 1 ELSE 0 END) AS uspesna_izvodjenja
FROM istrazivanje i
         JOIN izvodjenje iz ON i.istrazivanje_id = iz.istrazivanje_id
         JOIN bolnica b ON iz.bolnica_id = b.bolnica_id
         JOIN termin t ON iz.izvodjenje_id = t.izvodjenje_id
GROUP BY i.naziv, b.naziv
HAVING COUNT(t.termin_id) > 0;


-- inserte generisao claude
-- ─────────────────────────────────────────
-- bolnica (25 redova)
-- ─────────────────────────────────────────
INSERT INTO bolnica (naziv, adresa) VALUES
                                        ('Klinički centar Srbije', 'Pasterova 2, Beograd'),
                                        ('Institut za onkologiju Vojvodine', 'Put doktora Goldmana 4, Sremska Kamenica'),
                                        ('Klinički centar Vojvodine', 'Hajduk Veljkova 1, Novi Sad'),
                                        ('Opšta bolnica Subotica', 'Izvorska 3, Subotica'),
                                        ('Opšta bolnica Zrenjanin', 'Dr Vase Savića 5, Zrenjanin'),
                                        ('Institut za kardiovaskularne bolesti', 'Autoput 3, Sremska Kamenica'),
                                        ('Klinički centar Niš', 'Bulevar dr Zorana Đinđića 48, Niš'),
                                        ('Opšta bolnica Kragujevac', 'Zmaj Jovina 30, Kragujevac'),
                                        ('Institut za plućne bolesti Vojvodine', 'Put doktora Goldmana 4, Sremska Kamenica'),
                                        ('Opšta bolnica Čačak', 'Ljubićska 1, Čačak'),
                                        ('Opšta bolnica Šabac', 'Vojvode Putnika 45, Šabac'),
                                        ('Opšta bolnica Leskovac', 'Vojvode Mišića bb, Leskovac'),
                                        ('Institut za neurološke bolesti', 'Dr Subotića 6, Beograd'),
                                        ('Institut za reumatologiju', 'Resavska 69, Beograd'),
                                        ('Opšta bolnica Valjevo', 'Sinđelićeva 62, Valjevo'),
                                        ('Opšta bolnica Požarevac', 'Jovana Šerbanovića 2, Požarevac'),
                                        ('Institut za zdravlje majke i deteta', 'Radoja Dakića 6-8, Beograd'),
                                        ('Opšta bolnica Kikinda', 'Jovana Popovića 16, Kikinda'),
                                        ('Opšta bolnica Sombor', 'Vojvođanska 75, Sombor'),
                                        ('Opšta bolnica Pančevo', 'Miodraga Vlajkovića 5, Pančevo'),
                                        ('Institut za endokrinologiju', 'Dr Subotića 13, Beograd'),
                                        ('Opšta bolnica Vranje', 'Pana Đukića 1, Vranje'),
                                        ('Opšta bolnica Zaječar', 'Rasadnička bb, Zaječar'),
                                        ('Institut za transfuziju krvi', 'Svetog Save 39, Beograd'),
                                        ('Opšta bolnica Novi Pazar', 'Generala Živkovića 1, Novi Pazar');

-- ─────────────────────────────────────────
-- tip_instrumenta (18 redova)
-- ─────────────────────────────────────────
INSERT INTO tip_instrumenta (naziv, opis) VALUES
                                              ('EKG aparat', 'Elektrokardiograf za snimanje električne aktivnosti srca'),
                                              ('EEG aparat', 'Elektroencefalograf za snimanje moždane aktivnosti'),
                                              ('Ultrazvuk', 'Aparat za ultrasonografsko snimanje'),
                                              ('MRI skener', 'Magnetna rezonanca za snimanje mekih tkiva'),
                                              ('CT skener', 'Kompjuterizovana tomografija za presečne snimke'),
                                              ('Rendgen aparat', 'Aparat za radiografsko snimanje'),
                                              ('Holter monitor', 'Prenosni EKG za 24-satno praćenje'),
                                              ('Spirometar', 'Aparat za merenje plućne funkcije'),
                                              ('Mikroskop', 'Optički mikroskop za analizu uzoraka'),
                                              ('Centrifuga', 'Aparat za separaciju komponenti krvi i tkiva'),
                                              ('Inkubator', 'Aparat za inkubaciju ćelijskih kultura'),
                                              ('PCR aparat', 'Aparat za lančanu reakciju polimeraze'),
                                              ('Pipeta automatska', 'Automatska pipeta za precizno doziranje'),
                                              ('Hemoanalizator', 'Aparat za analizu krvne slike'),
                                              ('Biohemijski analizator', 'Aparat za biohemijske analize krvi i urina'),
                                              ('Aparat za merenje pritiska', 'Digitalni sfigmomanometar'),
                                              ('Oksimetar', 'Pulsni oksimetar za merenje saturacije kiseonika'),
                                              ('Elektroforeza', 'Aparat za elektroforetsku separaciju proteina');

-- ─────────────────────────────────────────
-- protokol (100 redova)
-- ─────────────────────────────────────────
INSERT INTO protokol (naziv, id_oznaka, opis) VALUES
                                                  ('Protokol ispitivanja antihipertenziva faze I', 'PROT-AH-001', 'Ispitivanje bezbednosti novih antihipertenzivnih lekova na zdravim dobrovoljcima'),
                                                  ('Protokol ispitivanja antihipertenziva faze II', 'PROT-AH-002', 'Ispitivanje efikasnosti antihipertenziva na pacijentima sa blagom hipertenzijom'),
                                                  ('Protokol kliničkog ispitivanja insulina', 'PROT-INS-001', 'Poređenje efikasnosti različitih formulacija insulina kod dijabetičara tipa 2'),
                                                  ('Protokol ispitivanja antikoagulansa', 'PROT-AK-001', 'Ispitivanje novih oralnih antikoagulanasa u prevenciji tromboembolije'),
                                                  ('Protokol onkološke imunoterapije faze I', 'PROT-ONK-001', 'Ispitivanje bezbednosti imunoterapeutskih agenasa kod solidnih tumora'),
                                                  ('Protokol onkološke imunoterapije faze II', 'PROT-ONK-002', 'Ispitivanje efikasnosti anti-PD1 terapije kod melanoma'),
                                                  ('Protokol ispitivanja antibiotika', 'PROT-ABX-001', 'Komparativno ispitivanje novih antibiotika kod respiratornih infekcija'),
                                                  ('Protokol neurološke rehabilitacije', 'PROT-NEU-001', 'Protokol za procenu efikasnosti rehabilitacionih intervencija posle moždanog udara'),
                                                  ('Protokol ispitivanja antidepresiva', 'PROT-PSY-001', 'Randomizovano kontrolisano ispitivanje novog SSRI antidepresiva'),
                                                  ('Protokol ispitivanja anksiolitika', 'PROT-PSY-002', 'Ispitivanje bezbednosti i efikasnosti novog anksiolitika'),
                                                  ('Protokol kardiološke intervencije', 'PROT-KAR-001', 'Ispitivanje perkutane koronarne intervencije vs. medikamentna terapija'),
                                                  ('Protokol ispitivanja statina', 'PROT-KAR-002', 'Poređenje efikasnosti različitih statina u snižavanju LDL holesterola'),
                                                  ('Protokol pedijatrijske vakcinacije', 'PROT-PED-001', 'Ispitivanje imunogenosti kombinovane vakcine kod dece'),
                                                  ('Protokol gerijatrijske intervencije', 'PROT-GER-001', 'Prevencija pada i fraktura kod starijih pacijenata'),
                                                  ('Protokol ispitivanja biologika', 'PROT-REU-001', 'Ispitivanje anti-TNF biologika kod reumatoidnog artritisa'),
                                                  ('Protokol ispitivanja DMARD lekova', 'PROT-REU-002', 'Poređenje DMARD kombinacija kod psorijatičnog artritisa'),
                                                  ('Protokol endokrinološke intervencije', 'PROT-END-001', 'Optimizacija terapije hipotireoze sa levotiroksinom'),
                                                  ('Protokol ispitivanja GLP-1 agonista', 'PROT-END-002', 'Ispitivanje GLP-1 agonista kod gojaznih pacijenata sa T2DM'),
                                                  ('Protokol plućne rehabilitacije', 'PROT-PUL-001', 'Efikasnost plućne rehabilitacije kod HOBP pacijenata'),
                                                  ('Protokol ispitivanja biologika u astmi', 'PROT-PUL-002', 'Anti-IL5 terapija kod teške eozinofilne astme'),
                                                  ('Protokol prevencije infekcija', 'PROT-INF-001', 'Prevencija bolničkih infekcija u JIL odeljenjima'),
                                                  ('Protokol antivirusne terapije', 'PROT-INF-002', 'Ispitivanje antivirusnih agenasa kod HCV infekcije'),
                                                  ('Protokol skrininga kolorektalnog karcinoma', 'PROT-SKR-001', 'Komparativna efikasnost metoda skrininga kolorektalnog karcinoma'),
                                                  ('Protokol skrininga karcinoma dojke', 'PROT-SKR-002', 'Procena dijagnostičke tačnosti novih biomarkera raka dojke'),
                                                  ('Protokol palijativne nege', 'PROT-PAL-001', 'Procena kvaliteta života pacijenata u palijativnoj nezi'),
                                                  ('Protokol ispitivanja analgetika', 'PROT-BOL-001', 'Ispitivanje opioidnih analgetika kod hroničnih bolova'),
                                                  ('Protokol intervencije kod bola u leđima', 'PROT-BOL-002', 'Minimalno invazivne intervencije vs. fizikalna terapija'),
                                                  ('Protokol transplantacije bubrega', 'PROT-TRANS-001', 'Praćenje ishoda transplantacije bubrega sa novim imunosupresivima'),
                                                  ('Protokol transplantacije jetre', 'PROT-TRANS-002', 'Protokol praćenja pacijenata posle transplantacije jetre'),
                                                  ('Protokol hemodijalize', 'PROT-NEF-001', 'Optimizacija režima hemodijalize kod terminalnog bubrežnog zatajenja'),
                                                  ('Protokol ishrane i KVB', 'PROT-NUT-001', 'Uticaj mediteranske dijete na kardiovaskularni rizik'),
                                                  ('Protokol fizičke aktivnosti i dijabetes', 'PROT-NUT-002', 'Uticaj strukturiranog programa vežbanja na glikemiju'),
                                                  ('Protokol ispitivanja antifungika', 'PROT-MIK-001', 'Ispitivanje novih ehinokandina kod invazivnih gljivičnih infekcija'),
                                                  ('Protokol imunološke terapije alergija', 'PROT-ALG-001', 'Subkutana imunoterapija kod alergijskog rinitisa'),
                                                  ('Protokol dijagnostike autoimunih bolesti', 'PROT-AUT-001', 'Procena novih biomarkera u dijagnostici SLE'),
                                                  ('Protokol farmakogenomike', 'PROT-GEN-001', 'Uticaj genetskih polimorfizama na metabolizam varfarina'),
                                                  ('Protokol telemedicine', 'PROT-TEL-001', 'Efikasnost telemonitoringa kod srčane insuficijencije'),
                                                  ('Protokol dermatološke intervencije', 'PROT-DER-001', 'Ispitivanje bioloških lekova kod psorijaze plak tipa'),
                                                  ('Protokol oftalmološke intervencije', 'PROT-OFT-001', 'Antiangiogena terapija kod vlažne AMD'),
                                                  ('Protokol ORL intervencije', 'PROT-ORL-001', 'Ispitivanje implantata kod perceptivnog oštećenja sluha'),
                                                  ('Protokol urologije', 'PROT-URO-001', 'Minimalno invazivna terapija benigne hiperplazije prostate'),
                                                  ('Protokol ginekologije', 'PROT-GIN-001', 'Hormonska terapija kod sindroma policističnih jajnika'),
                                                  ('Protokol neonatologije', 'PROT-NEO-001', 'Prevencija respiratornog distres sindroma kod prevremeno rođene dece'),
                                                  ('Protokol hepatologije', 'PROT-HEP-001', 'Direktno delujući antivirusi kod HBV infekcije'),
                                                  ('Protokol gastroenterologije', 'PROT-GAS-001', 'Biološka terapija kod Kronove bolesti'),
                                                  ('Protokol hematologije faze I', 'PROT-HEM-001', 'Ispitivanje CAR-T ćelijske terapije kod B-ćelijskog limfoma'),
                                                  ('Protokol hematologije faze II', 'PROT-HEM-002', 'Poređenje hemioterapijskih protokola kod AML'),
                                                  ('Protokol imunologije', 'PROT-IMU-001', 'Ispitivanje intravenskih imunoglobulina kod CIDP'),
                                                  ('Protokol kognitivnog poremećaja', 'PROT-KOG-001', 'Intervencije za usporavanje kognitivnog pada kod MCI'),
                                                  ('Protokol Parkinsonove bolesti', 'PROT-NEU-002', 'Duboka moždana stimulacija vs. farmakoterapija'),
                                                  ('Protokol multiple skleroze', 'PROT-NEU-003', 'Poređenje DMT kod relapsno-remitentne MS'),
                                                  ('Protokol epilepsije', 'PROT-NEU-004', 'Novi antiepileptici kod farmakoresistentne epilepsije'),
                                                  ('Protokol migrene', 'PROT-NEU-005', 'Anti-CGRP terapija kod hronične migrene'),
                                                  ('Protokol psihijatrije faze I', 'PROT-PSY-003', 'Ispitivanje atipičnih antipsihotika kod shizofrenije'),
                                                  ('Protokol psihijatrije faze II', 'PROT-PSY-004', 'Kognitivno-bihevioralna terapija uz farmakoterapiju kod PTSP'),
                                                  ('Protokol ortopedije', 'PROT-ORT-001', 'Totalna artroplastika kuka vs. konzervativna terapija'),
                                                  ('Protokol sportske medicine', 'PROT-SPO-001', 'PRP terapija kod tendinopatije Ahilove tetive'),
                                                  ('Protokol maksilofacijalne hirurgije', 'PROT-MFH-001', 'Implantološka terapija posle ablativne hirurgije usne duplje'),
                                                  ('Protokol plastične hirurgije', 'PROT-PLA-001', 'Primena tkivnih ekspandera u rekonstruktivnoj hirurgiji'),
                                                  ('Protokol vaskularne hirurgije', 'PROT-VAS-001', 'Endovaskularna vs. otvorena hirurgija aorte'),
                                                  ('Protokol torakalne hirurgije', 'PROT-TOR-001', 'VATS vs. otvorena resekcija pluća kod NSCLC'),
                                                  ('Protokol abdominalne hirurgije', 'PROT-ABD-001', 'Laparoskopska vs. robotska kolektomija'),
                                                  ('Protokol urgentne medicine', 'PROT-URG-001', 'Terapijski protokol kod sepse u urgentnoj medicini'),
                                                  ('Protokol intenzivne nege', 'PROT-JIL-001', 'Optimizacija sedacije u JIL-u'),
                                                  ('Protokol anestezije', 'PROT-ANE-001', 'Regionalna vs. opšta anestezija kod artroplastike'),
                                                  ('Protokol radijacione onkologije', 'PROT-RAD-001', 'Stereotaktička radioterapija vs. konvencionalna frakcionacija'),
                                                  ('Protokol nuklearne medicine', 'PROT-NUK-001', 'PSMA PET/CT u dijagnostici karcinoma prostate'),
                                                  ('Protokol intervencione radiologije', 'PROT-IVR-001', 'Radioembolizacija kod hepatocelularnog karcinoma'),
                                                  ('Protokol kliničke farmakologije', 'PROT-FAR-001', 'Populaciona farmakokinetika vankomicina'),
                                                  ('Protokol biomarkera', 'PROT-BIO-001', 'Validacija novih serumskih biomarkera srčane insuficijencije'),
                                                  ('Protokol genomike', 'PROT-GEN-002', 'Genomska analiza naslednih karcinoma dojke i jajnika'),
                                                  ('Protokol proteomike', 'PROT-GEN-003', 'Proteomska analiza cerebrospinalnog likvora kod neurodegenerativnih bolesti'),
                                                  ('Protokol mikrobioma', 'PROT-MIK-002', 'Uticaj crijevnog mikrobioma na terapijski odgovor immunoterapije'),
                                                  ('Protokol epigenetike', 'PROT-GEN-004', 'Epigenetske modifikacije kod T2DM'),
                                                  ('Protokol metabolomike', 'PROT-GEN-005', 'Metabolomički profil kod nealkoholne masne bolesti jetre'),
                                                  ('Protokol celularne terapije', 'PROT-CEL-001', 'Mezenhimske matične ćelije kod graft-versus-host bolesti'),
                                                  ('Protokol genske terapije', 'PROT-GEN-006', 'AAV genska terapija kod spinalnih mišićnih atrofija'),
                                                  ('Protokol tkivnog inžinjerstva', 'PROT-TKI-001', 'Biosintetski kalem krvnih sudova u vaskularnoj hirurgiji'),
                                                  ('Protokol nanomedicine', 'PROT-NAN-001', 'Nanopartikule kao nosači citostatika kod solidnih tumora'),
                                                  ('Protokol digitalne medicine', 'PROT-DIG-001', 'Veštačka inteligencija u dijagnostici dermatoloških lezija'),
                                                  ('Protokol rehabilitacione medicine', 'PROT-REH-001', 'Robotski asistirana rehabilitacija posle spinalnih povreda'),
                                                  ('Protokol sportske kardiologije', 'PROT-SPK-001', 'Skrining kardiomiopatija kod profesionalnih sportista'),
                                                  ('Protokol preventivne medicine', 'PROT-PRE-001', 'Intervencija za smanjenje kardiovaskularnog rizika u primarnoj zaštiti'),
                                                  ('Protokol medicine spavanja', 'PROT-SPA-001', 'CPAP vs. mandibularni aparat kod opstuktivne apneje'),
                                                  ('Protokol alergologije', 'PROT-ALG-002', 'Biološka terapija kod hronične spontane urtikarije'),
                                                  ('Protokol kliničke toksikologije', 'PROT-TOK-001', 'Protokol lečenja akutnih trovanja u urgentnoj medicini'),
                                                  ('Protokol transfuziologije', 'PROT-TRF-001', 'Restriktivna vs. liberalna transfuzijska strategija'),
                                                  ('Protokol perinatologije', 'PROT-PER-001', 'Prevencija preeklampsije kod visokorizičnih trudnica'),
                                                  ('Protokol asistirane reprodukcije', 'PROT-ART-001', 'Optimizacija protokola stimulacije jajnika u IVF'),
                                                  ('Protokol endoskopije', 'PROT-END-003', 'Endoskopska mukozna resekcija vs. ESD kod ranog karcinoma želuca'),
                                                  ('Protokol kliničke etike', 'PROT-ETI-001', 'Informisani pristanak u pedijatriji kod kliničkih ispitivanja'),
                                                  ('Protokol farmakovigilance', 'PROT-FVG-001', 'Spontano prijavljivanje neželjenih dejstava lekova'),
                                                  ('Protokol zdravstvene ekonomije', 'PROT-HTA-001', 'Analiza troškova i efikasnosti biologika u reumatologiji'),
                                                  ('Protokol kvaliteta života', 'PROT-QOL-001', 'Validacija PRO instrumenta kod karcinoma pluća'),
                                                  ('Protokol adherence', 'PROT-ADH-001', 'Interventni program poboljšanja adherence kod hipertenzivnih pacijenata'),
                                                  ('Protokol obrazovne intervencije', 'PROT-EDU-001', 'Edukacija pacijenata sa T2DM o samomonitoringu glikemije'),
                                                  ('Protokol psihoonkologije', 'PROT-PSO-001', 'Mindfulness-based intervencija kod onkoloških pacijenata'),
                                                  ('Protokol brige o ranama', 'PROT-WND-001', 'Negativni pritisak u lečenju hroničnih rana'),
                                                  ('Protokol infektivnih bolesti', 'PROT-INF-003', 'Optimizacija antibiotske terapije gram-negativnih sepsi'),
-- FIX: dodat 100. protokol (potreban za istrazivanje protokol_id=100)
                                                  ('Protokol kliničkih studija faze IV', 'PROT-FAZ-001', 'Postmarketinško praćenje bezbednosti lekova');

-- ─────────────────────────────────────────
-- istrazivac (97 redova)
-- ─────────────────────────────────────────
INSERT INTO istrazivac (ime, prezime, email, kvalifikacije, tip) VALUES
                                                                     ('Nora', 'Boskovic', 'nora.boskovic@kcs.ac.rs', 'MD, PhD, kardiolog', 'oba'),
                                                                     ('Simona', 'Mecava', 'simona.mecava@iov.rs', 'MD, onkolog', 'dizajner'),
                                                                     ('Stefan', 'Jovanović', 'stefan.jovanovic@kcv.rs', 'MD, internista', 'izvodjac'),
                                                                     ('Ana', 'Stojanović', 'ana.stojanovic@kcs.ac.rs', 'MD, PhD, neurolog', 'oba'),
                                                                     ('Nikola', 'Đorđević', 'nikola.djordjevic@ikb.rs', 'MD, kardiohirurg', 'dizajner'),
                                                                     ('Ivana', 'Popović', 'ivana.popovic@kcnis.rs', 'MD, PhD, pulmolog', 'oba'),
                                                                     ('Milica', 'Lazović', 'milica.lazovic@kcs.ac.rs', 'MD, endokrinolog', 'izvodjac'),
                                                                     ('Aleksandar', 'Vasić', 'aleksandar.vasic@iov.rs', 'MD, PhD, hematolog', 'oba'),
                                                                     ('Dragana', 'Ilić', 'dragana.ilic@kcv.rs', 'MD, reumatolog', 'izvodjac'),
                                                                     ('Nemanja', 'Stanković', 'nemanja.stankovic@kcs.ac.rs', 'MD, PhD, gastroenterolog', 'dizajner'),
                                                                     ('Bojana', 'Marinković', 'bojana.marinkovic@ipu.rs', 'MD, pneumoftizeolog', 'izvodjac'),
                                                                     ('Vladimir', 'Todorović', 'vladimir.todorovic@kcnis.rs', 'MD, urolog', 'dizajner'),
                                                                     ('Tatjana', 'Milošević', 'tatjana.milosevic@kcs.ac.rs', 'MD, PhD, infektolog', 'oba'),
                                                                     ('Goran', 'Stefanović', 'goran.stefanovic@kcv.rs', 'MD, neurohirurg', 'izvodjac'),
                                                                     ('Sonja', 'Bogdanović', 'sonja.bogdanovic@kcs.ac.rs', 'MD, PhD, nefrolog', 'dizajner'),
                                                                     ('Miloš', 'Ristić', 'milos.ristic@iov.rs', 'MD, radiolog', 'izvodjac'),
                                                                     ('Maja', 'Kovačević', 'maja.kovacevic@kcv.rs', 'MD, PhD, psihijatar', 'oba'),
                                                                     ('Dragan', 'Đukić', 'dragan.djukic@ikb.rs', 'MD, anestezijolog', 'izvodjac'),
                                                                     ('Slavica', 'Vuković', 'slavica.vukovic@kcs.ac.rs', 'MD, PhD, dermatolog', 'dizajner'),
                                                                     ('Predrag', 'Lukić', 'predrag.lukic@kcnis.rs', 'MD, oftalmolog', 'izvodjac'),
                                                                     ('Vesna', 'Đorđević', 'vesna.djordjevic@kcv.rs', 'MD, PhD, ginekolog', 'oba'),
                                                                     ('Zoran', 'Filipović', 'zoran.filipovic@kcs.ac.rs', 'MD, ortoped', 'dizajner'),
                                                                     ('Ivana', 'Nešić', 'ivana.nesic@iov.rs', 'MSc, klinički farmakolog', 'izvodjac'),
                                                                     ('Dejan', 'Spasić', 'dejan.spasic@kcv.rs', 'MD, PhD, hepatolog', 'oba'),
                                                                     ('Jelena', 'Marković', 'jelena.markovic@kcs.ac.rs', 'MD, pedijatar', 'izvodjac'),
                                                                     ('Bojan', 'Milovanović', 'bojan.milovanovic@ikb.rs', 'MD, PhD, elektrofiziolog', 'dizajner'),
                                                                     ('Nataša', 'Simić', 'natasa.simic@kcnis.rs', 'MD, alergolog', 'izvodjac'),
                                                                     ('Radovan', 'Đorđević', 'radovan.djordjevic@kcs.ac.rs', 'MD, PhD, hirurg', 'oba'),
                                                                     ('Snežana', 'Pavlović', 'snezana.pavlovic@kcv.rs', 'MD, ginekolog', 'izvodjac'),
                                                                     ('Miodrag', 'Antonić', 'miodrag.antonic@iov.rs', 'MD, PhD, onkolog', 'dizajner'),
                                                                     ('Aleksandra', 'Đurić', 'aleksandra.djuric@kcs.ac.rs', 'MD, internista', 'izvodjac'),
                                                                     ('Saša', 'Veličković', 'sasa.velickovic@kcnis.rs', 'MD, PhD, kardiolog', 'oba'),
                                                                     ('Biljana', 'Ivanović', 'biljana.ivanovic@kcv.rs', 'MD, neurolog', 'izvodjac'),
                                                                     ('Miroslav', 'Lazić', 'miroslav.lazic@kcs.ac.rs', 'MD, PhD, hematolog', 'dizajner'),
                                                                     ('Ljiljana', 'Stanojević', 'ljiljana.stanojevic@iov.rs', 'MD, patolog', 'izvodjac'),
                                                                     ('Nemanja', 'Zdravković', 'nemanja.zdravkovic@kcv.rs', 'MD, PhD, reumatolog', 'oba'),
                                                                     ('Gordana', 'Petrović', 'gordana.petrovic@kcs.ac.rs', 'PhD, klinički istraživač', 'dizajner'),
                                                                     ('Dragan', 'Nikolić', 'dragan.nikolic@ikb.rs', 'MD, kardiolog', 'izvodjac'),
                                                                     ('Valentina', 'Živković', 'valentina.zivkovic@kcnis.rs', 'MD, PhD, endokrinolog', 'oba'),
                                                                     ('Ivan', 'Đorđević', 'ivan.djordjevic@kcs.ac.rs', 'MD, gastroenterolog', 'izvodjac'),
                                                                     ('Milena', 'Radović', 'milena.radovic@kcv.rs', 'MD, PhD, pulmolog', 'dizajner'),
                                                                     ('Lazar', 'Stojković', 'lazar.stojkovic@iov.rs', 'MD, hirurg', 'izvodjac'),
                                                                     ('Katarina', 'Milić', 'katarina.milic@kcs.ac.rs', 'MD, PhD, nefrolog', 'oba'),
                                                                     ('Aleksandar', 'Popović', 'aleksandar.popovic@kcnis.rs', 'MD, psihijatar', 'izvodjac'),
                                                                     ('Marina', 'Antonijević', 'marina.antonijevic@kcv.rs', 'MD, PhD, infektolog', 'dizajner'),
                                                                     ('Nemanja', 'Pavić', 'nemanja.pavic@kcs.ac.rs', 'MD, anestezijolog', 'izvodjac'),
                                                                     ('Jelena', 'Đukić', 'jelena.djukic@iov.rs', 'MD, PhD, radiolog', 'oba'),
                                                                     ('Darko', 'Vasiljević', 'darko.vasiljevic@ikb.rs', 'MD, kardiolog', 'dizajner'),
                                                                     ('Sanja', 'Lukić', 'sanja.lukic@kcnis.rs', 'MD, dermatolog', 'izvodjac'),
                                                                     ('Marija', 'Stojanović', 'marija.stojanovic@kcs.ac.rs', 'MD, PhD, oftalmolog', 'oba'),
                                                                     ('Nikola', 'Vujović', 'nikola.vujovic@kcv.rs', 'MD, urolog', 'izvodjac'),
                                                                     ('Ana', 'Milanović', 'ana.milanovic@iov.rs', 'MD, PhD, onkolog', 'dizajner'),
                                                                     ('Bojan', 'Ristić', 'bojan.ristic@kcs.ac.rs', 'MD, ortoped', 'izvodjac'),
                                                                     ('Ivana', 'Đorđević', 'ivana.djordjevic2@kcnis.rs', 'MD, PhD, ginekolog', 'oba'),
                                                                     ('Stefan', 'Marković', 'stefan.markovic@kcv.rs', 'MD, neurolog', 'izvodjac'),
                                                                     ('Jelena', 'Bogdanović', 'jelena.bogdanovic@kcs.ac.rs', 'MD, PhD, hematolog', 'dizajner'),
                                                                     ('Miloš', 'Filipović', 'milos.filipovic@iov.rs', 'MD, internista', 'izvodjac'),
                                                                     ('Dragana', 'Paunović', 'dragana.paunovic@ikb.rs', 'MD, PhD, kardiolog', 'oba'),
                                                                     ('Aleksandra', 'Vukić', 'aleksandra.vukic@kcnis.rs', 'MD, pedijatar', 'izvodjac'),
                                                                     ('Nemanja', 'Tošić', 'nemanja.tosic@kcv.rs', 'MD, PhD, gastroenterolog', 'dizajner'),
                                                                     ('Bojana', 'Stanković', 'bojana.stankovic@kcs.ac.rs', 'MD, neurohirurg', 'izvodjac'),
                                                                     ('Marko', 'Đorđević', 'marko.djordjevic@iov.rs', 'MD, PhD, onkolog', 'oba'),
                                                                     ('Ivana', 'Milošević', 'ivana.milosevic@kcv.rs', 'MD, endokrinolog', 'izvodjac'),
                                                                     ('Goran', 'Živković', 'goran.zivkovic@kcs.ac.rs', 'MD, PhD, infektolog', 'dizajner'),
                                                                     ('Milica', 'Radojević', 'milica.radojevic@kcnis.rs', 'MD, pulmolog', 'izvodjac'),
                                                                     ('Aleksandar', 'Janković', 'aleksandar.jankovic@kcv.rs', 'MD, PhD, reumatolog', 'oba'),
                                                                     ('Nataša', 'Vučković', 'natasa.vuckovic@kcs.ac.rs', 'MD, dermatolog', 'izvodjac'),
                                                                     ('Stefan', 'Nikolić', 'stefan.nikolic@iov.rs', 'MD, PhD, hirurg', 'dizajner'),
                                                                     ('Maja', 'Petrović', 'maja.petrovic@ikb.rs', 'MD, anestezijolog', 'izvodjac'),
                                                                     ('Dragan', 'Jovičić', 'dragan.jovicic@kcnis.rs', 'MD, PhD, urolog', 'oba'),
                                                                     ('Vesna', 'Milovanović', 'vesna.milovanovic@kcv.rs', 'MD, ginekolog', 'izvodjac'),
                                                                     ('Predrag', 'Mitrović', 'predrag.mitrovic@kcs.ac.rs', 'MD, PhD, kardiolog', 'dizajner'),
                                                                     ('Sonja', 'Lazović', 'sonja.lazovic@iov.rs', 'MD, onkolog', 'izvodjac'),
                                                                     ('Nemanja', 'Đurić', 'nemanja.djuric@kcv.rs', 'MD, PhD, nefrolog', 'oba'),
                                                                     ('Biljana', 'Jović', 'biljana.jovic@kcs.ac.rs', 'MD, psihijatar', 'izvodjac'),
                                                                     ('Zoran', 'Avramović', 'zoran.avramovic@kcnis.rs', 'MD, PhD, gastroenterolog', 'dizajner'),
                                                                     ('Tatjana', 'Dimitrijević', 'tatjana.dimitrijevic@kcv.rs', 'MD, neurolog', 'izvodjac'),
                                                                     ('Miodrag', 'Cvetković', 'miodrag.cvetkovic@kcs.ac.rs', 'MD, PhD, hematolog', 'oba'),
                                                                     ('Dragana', 'Simić', 'dragana.simic@iov.rs', 'MD, patolog', 'izvodjac'),
                                                                     ('Bojan', 'Đorđević', 'bojan.djordjevic@ikb.rs', 'MD, PhD, kardiolog', 'dizajner'),
                                                                     ('Ana', 'Veličković', 'ana.velickovic@kcnis.rs', 'MD, endokrinolog', 'izvodjac'),
                                                                     ('Marko', 'Vasiljević', 'marko.vasiljevic@kcv.rs', 'MD, PhD, pulmolog', 'oba'),
                                                                     ('Jelena', 'Đorđević', 'jelena.djordjevic@kcs.ac.rs', 'MD, infektolog', 'izvodjac'),
                                                                     ('Ivan', 'Stefanović', 'ivan.stefanovic@iov.rs', 'MD, PhD, onkolog', 'dizajner'),
                                                                     ('Milena', 'Jovanović', 'milena.jovanovic@kcv.rs', 'MD, internista', 'izvodjac'),
                                                                     ('Nikola', 'Marković', 'nikola.markovic@kcs.ac.rs', 'MD, PhD, neurolog', 'oba'),
                                                                     ('Katarina', 'Stojanović', 'katarina.stojanovic@kcnis.rs', 'MD, hirurg', 'izvodjac'),
                                                                     ('Lazar', 'Milanović', 'lazar.milanovic@kcv.rs', 'MD, PhD, ortoped', 'dizajner'),
                                                                     ('Snežana', 'Ristić', 'snezana.ristic@kcs.ac.rs', 'MD, ginekolog', 'izvodjac'),
                                                                     ('Darko', 'Filipović', 'darko.filipovic@iov.rs', 'MD, PhD, dermatolog', 'oba'),
                                                                     ('Sanja', 'Nikolić', 'sanja.nikolic@ikb.rs', 'MD, kardiolog', 'izvodjac'),
                                                                     ('Vladimir', 'Pavlović', 'vladimir.pavlovic@kcnis.rs', 'MD, PhD, psihijatar', 'dizajner'),
                                                                     ('Marija', 'Đukić', 'marija.djukic@kcv.rs', 'MD, pedijatar', 'izvodjac'),
                                                                     ('Gordana', 'Avramović', 'gordana.avramovic@kcs.ac.rs', 'PhD, klinički farmakolog', 'oba'),
                                                                     ('Radovan', 'Petrović', 'radovan.petrovic2@iov.rs', 'MD, radiolog', 'izvodjac'),
                                                                     ('Valentina', 'Stošić', 'valentina.stosic@kcv.rs', 'MD, PhD, endokrinolog', 'dizajner'),
                                                                     ('Miloš', 'Jovanović', 'milos.jovanovic@kcs.ac.rs', 'MD, anestezijolog', 'izvodjac');

-- ─────────────────────────────────────────
-- supstanca (100 redova)
-- ─────────────────────────────────────────
INSERT INTO supstanca (naziv, hemijski_sastav, izvor, napomena) VALUES
                                                                    ('Aspirin', 'C9H8O4', 'Bayer', 'Antiagregacioni lek'),
                                                                    ('Metformin', 'C4H11N5', 'Generički', 'Oralni antidijabetik prve linije'),
                                                                    ('Atorvastatin', 'C33H34FN2O5', 'Pfizer', 'Statin za snižavanje holesterola'),
                                                                    ('Amoksicilin', 'C16H19N3O5S', 'Generički', 'Penicilinski antibiotik'),
                                                                    ('Omeprazol', 'C17H19N3O3S', 'AstraZeneca', 'Inhibitor protonske pumpe'),
                                                                    ('Lisinopril', 'C21H31N3O5', 'Generički', 'ACE inhibitor za hipertenziju'),
                                                                    ('Metoprolol', 'C15H25NO3', 'Generički', 'Beta blokator'),
                                                                    ('Furosemid', 'C12H11ClN2O5S', 'Generički', 'Diuretik Henleove petlje'),
                                                                    ('Varfarin', 'C19H16O4', 'Generički', 'Oralni antikoagulans'),
                                                                    ('Heparin', 'C12H19NO20S3', 'Životinjskog porekla', 'Parenteralni antikoagulans'),
                                                                    ('Insulin glargin', 'C267H404N72O78S6', 'Sanofi', 'Dugodejstvujući insulin analog'),
                                                                    ('Insulin aspart', 'C256H381N65O79S6', 'Novo Nordisk', 'Brzo dejstvujući insulin analog'),
                                                                    ('Adalimumab', 'Monoklonsko antitelo', 'AbbVie', 'Anti-TNF biološki lek'),
                                                                    ('Etanercept', 'Fuzijski protein', 'Pfizer', 'Anti-TNF fuzijski protein'),
                                                                    ('Infliksimab', 'Himerno antitelo', 'Janssen', 'Anti-TNF biološki lek'),
                                                                    ('Rituksimab', 'Himerno antitelo', 'Roche', 'Anti-CD20 monoklonsko antitelo'),
                                                                    ('Trastuzumab', 'Humanizovano antitelo', 'Roche', 'Anti-HER2 biološki lek'),
                                                                    ('Bevacizumab', 'Humanizovano antitelo', 'Roche', 'Anti-VEGF biološki lek'),
                                                                    ('Pembrolizumab', 'Humanizovano antitelo', 'MSD', 'Anti-PD1 imunoterapeutik'),
                                                                    ('Nivolumab', 'Humano antitelo', 'BMS', 'Anti-PD1 imunoterapeutik'),
                                                                    ('Paklitaksel', 'C47H51NO14', 'BMS', 'Citostatik iz grupe taksana'),
                                                                    ('Cisplatin', 'Cl2H6N2Pt', 'Generički', 'Platinski citostatik'),
                                                                    ('Doksorubicin', 'C27H29NO11', 'Generički', 'Antraciklinski citostatik'),
                                                                    ('Ciklofosfamid', 'C7H15Cl2N2O2P', 'Generički', 'Alkilujući citostatik'),
                                                                    ('Metotreksat', 'C20H22N8O5', 'Generički', 'Antimetabolit, DMARD'),
                                                                    ('Hidroksihlorokin', 'C18H26ClN3O', 'Generički', 'Antimalarijski DMARD'),
                                                                    ('Sulfasalazin', 'C18H14N4O5S', 'Generički', 'DMARD kod reumatoidnog artritisa'),
                                                                    ('Leflunomid', 'C12H9F3N2O2', 'Generički', 'DMARD, inhibitor dihidro-orotat-dehidrogenaze'),
                                                                    ('Prednizon', 'C21H26O5', 'Generički', 'Oralni kortikosteroid'),
                                                                    ('Metilprednizolon', 'C22H30O5', 'Generički', 'Parenteralni kortikosteroid'),
                                                                    ('Deksametazon', 'C22H29FO5', 'Generički', 'Potentni kortikosteroid'),
                                                                    ('Amiodaron', 'C25H29I2NO3', 'Generički', 'Antiaritmik klase III'),
                                                                    ('Digoksin', 'C41H64O14', 'Generički', 'Srčani glikozid'),
                                                                    ('Enalapril', 'C20H28N2O5', 'Generički', 'ACE inhibitor'),
                                                                    ('Ramipril', 'C23H32N2O5', 'Generički', 'ACE inhibitor dugog dejstva'),
                                                                    ('Losartan', 'C22H23ClN6O', 'Generički', 'ARB antihipertenziv'),
                                                                    ('Kandesartan', 'C24H20N6O3', 'AstraZeneca', 'ARB antihipertenziv'),
                                                                    ('Amlodipin', 'C20H25ClN2O5', 'Generički', 'Blokator kalcijumskih kanala'),
                                                                    ('Verapamil', 'C27H38N2O4', 'Generički', 'Blokator kalcijumskih kanala'),
                                                                    ('Felodipin', 'C18H19Cl2NO4', 'AstraZeneca', 'Blokator kalcijumskih kanala'),
                                                                    ('Simvastatin', 'C25H38O5', 'Generički', 'Statin'),
                                                                    ('Rosuvastatin', 'C22H28FN3O6S', 'AstraZeneca', 'Statin visokog intenziteta'),
                                                                    ('Ezetimib', 'C24H21F2NO3', 'MSD', 'Inhibitor apsorpcije holesterola'),
                                                                    ('Albuterol', 'C13H21NO3', 'Generički', 'Kratko dejstvujući beta-2 agonist'),
                                                                    ('Salmeterol', 'C25H37NO4', 'GSK', 'Dugo dejstvujući beta-2 agonist'),
                                                                    ('Flutikazon', 'C25H31F3O5S', 'GSK', 'Inhalacioni kortikosteroid'),
                                                                    ('Budezonid', 'C25H34O6', 'AstraZeneca', 'Inhalacioni kortikosteroid'),
                                                                    ('Ipratropijum', 'C20H30NO3', 'Boehringer', 'Kratko dejstvujući antiholinergik'),
                                                                    ('Tiotropijum', 'C19H22NO4S2', 'Boehringer', 'Dugo dejstvujući antiholinergik'),
                                                                    ('Montelukast', 'C35H36ClNO3S', 'MSD', 'Antagonist leukotrijenskih receptora'),
                                                                    ('Sertralin', 'C17H17Cl2N', 'Generički', 'SSRI antidepresiv'),
                                                                    ('Escitalopram', 'C20H21FN2O', 'Lundbeck', 'SSRI antidepresiv'),
                                                                    ('Venlafaksin', 'C17H27NO2', 'Generički', 'SNRI antidepresiv'),
                                                                    ('Duloksetin', 'C18H19NOS', 'Lilly', 'SNRI antidepresiv'),
                                                                    ('Olanzapin', 'C17H20N4S', 'Lilly', 'Atipični antipsihotik'),
                                                                    ('Risperidon', 'C23H27FN4O2', 'Janssen', 'Atipični antipsihotik'),
                                                                    ('Kvetiapin', 'C21H25N3O2S', 'AstraZeneca', 'Atipični antipsihotik'),
                                                                    ('Klonazepam', 'C15H10ClN3O3', 'Generički', 'Benzodiazepin, antiepileptik'),
                                                                    ('Lamotrigin', 'C9H7Cl2N5', 'Generički', 'Antiepileptik'),
                                                                    ('Levetiracetam', 'C8H14N2O2', 'Generički', 'Antiepileptik'),
                                                                    ('Karbamazepin', 'C15H12N2O', 'Generički', 'Antiepileptik i stabilizator raspoloženja'),
                                                                    ('Donepezil', 'C24H29NO3', 'Eisai', 'Inhibitor holinesteraze kod Alzhejmerove bolesti'),
                                                                    ('Memantine', 'C12H21N', 'Generički', 'NMDA antagonist kod Alzhejmerove bolesti'),
                                                                    ('Morfin', 'C17H19NO3', 'Generički', 'Opioidni analgetik'),
                                                                    ('Tramadol', 'C16H25NO2', 'Generički', 'Centralni analgetik'),
                                                                    ('Ibuprofen', 'C13H18O2', 'Generički', 'NSAID analgetik'),
                                                                    ('Diklofenak', 'C14H11Cl2NO2', 'Generički', 'NSAID antiinflamatorni'),
                                                                    ('Celekoksib', 'C17H14F3N3O2S', 'Pfizer', 'COX-2 selektivni NSAID'),
                                                                    ('Gabapentin', 'C9H17NO2', 'Generički', 'Antiepileptik, analgetik kod neuropatskog bola'),
                                                                    ('Pregabalin', 'C8H17NO2', 'Pfizer', 'Analgetik kod neuropatskog bola'),
                                                                    ('Ciprofloksacin', 'C17H18FN3O3', 'Generički', 'Fluorohinolonski antibiotik'),
                                                                    ('Azitromicin', 'C38H72N2O12', 'Generički', 'Makrolidni antibiotik'),
                                                                    ('Klaritromicin', 'C38H69NO13', 'Generički', 'Makrolidni antibiotik'),
                                                                    ('Vankomicin', 'C66H75Cl2N9O24', 'Generički', 'Glikopeptidni antibiotik'),
                                                                    ('Meropenem', 'C17H25N3O5S', 'AstraZeneca', 'Karbapenemski antibiotik'),
                                                                    ('Flukonazol', 'C13H12F2N6O', 'Generički', 'Triazolni antifungik'),
                                                                    ('Vorikonazol', 'C16H14F3N5O', 'Pfizer', 'Azolni antifungik'),
                                                                    ('Aciklovir', 'C8H11N5O3', 'Generički', 'Antivirusni lek za herpes'),
                                                                    ('Tenofovir', 'C9H14N5O4P', 'Gilead', 'NRTI antiretrovirusni lek'),
                                                                    ('Sofosbuvir', 'C22H29FN3O9P', 'Gilead', 'NS5B inhibitor za HCV'),
                                                                    ('Enoksaparin', 'Niskomolekularni heparin', 'Sanofi', 'LMWH antikoagulans'),
                                                                    ('Rivaroksaban', 'C19H18ClN3O5S', 'Bayer', 'Direktni anti-Xa inhibitor'),
                                                                    ('Apiksaban', 'C25H25N5O4', 'BMS/Pfizer', 'Direktni anti-Xa inhibitor'),
                                                                    ('Dabigatran', 'C25H25N7O3', 'Boehringer', 'Direktni inhibitor trombina'),
                                                                    ('Tiklopidin', 'C14H14ClNS', 'Generički', 'Antitrombocitni lek'),
                                                                    ('Klopidogrel', 'C16H16ClNO2S', 'Generički', 'P2Y12 inhibitor'),
                                                                    ('Tikagrelor', 'C23H28F2N6O4S', 'AstraZeneca', 'Reverzibilni P2Y12 inhibitor'),
                                                                    ('Levotroksin', 'C15H11I4NO4', 'Generički', 'Sintetski hormon štitaste žlezde'),
                                                                    ('Metilmerkaptoimidazol', 'C4H6N2S', 'Generički', 'Antitiroidni lek'),
                                                                    ('Lantus', 'C267H404N72O78S6', 'Sanofi', 'Dugodejstvujući insulin analog - biosimilar'),
                                                                    ('Epinefrin', 'C9H13NO3', 'Generički', 'Simpatomimetik, lek prve linije u anafilaksiji'),
                                                                    ('Norepinefrin', 'C8H11NO3', 'Generički', 'Vazopresor kod septičnog šoka'),
                                                                    ('Dopamin', 'C8H11NO2', 'Generički', 'Inotropik i vazopresor'),
                                                                    ('Dobutamin', 'C18H23NO3', 'Generički', 'Selektivni beta-1 agonist'),
                                                                    ('Natrijum hlorid 0.9%', 'NaCl', 'Generički', 'Izotonični rastvor za parenteralnu primenu'),
                                                                    ('Glukoza 5%', 'C6H12O6', 'Generički', 'Kalorijski rastvor za i.v. primenu'),
                                                                    ('Albumin 20%', 'Humani albumin', 'Octapharma', 'Koloidni rastvor za nadoknadu volumena'),
                                                                    ('Imunoglobulin i.v.', 'Polivalentni IgG', 'Octapharma', 'Imunomodulatorni lek'),
                                                                    ('Eritropoetin alfa', 'Glikozilisani protein', 'Roche', 'Stimulator eritropoeze'),
-- FIX: dodat 100. red (potreban za istrazivanje_supstanca supstanca_id=100)
                                                                    ('Trombopoietin alfa', 'Rekombinantni protein', 'Amgen', 'Stimulator trombocitopoeze');

-- ─────────────────────────────────────────
-- pacijent (100 redova)
-- ─────────────────────────────────────────
INSERT INTO pacijent (ime, prezime, datum_rodjenja, medicinska_istorija, napomena) VALUES
                                                                                       ('Petar', 'Kovačević', '1965-03-12', 'Hipertenzija, dijabetes tip 2', NULL),
                                                                                       ('Marta', 'Jovanović', '1978-07-25', 'Reumatoidni artritis', 'Alergija na penicilin'),
                                                                                       ('Dragan', 'Petrović', '1955-11-08', 'Koronarna bolest srca, hiperlipidemia', NULL),
                                                                                       ('Vesna', 'Nikolić', '1982-04-17', 'Astma, alergijski rinitis', NULL),
                                                                                       ('Mladen', 'Stojanović', '1970-09-30', 'HOBP, bivši pušač', 'Korisnik kiseonika'),
                                                                                       ('Slavica', 'Đorđević', '1990-02-14', 'Sistemski lupus eritematozus', NULL),
                                                                                       ('Miroslav', 'Lazović', '1948-06-22', 'Parkinsonova bolest', 'Živi sam'),
                                                                                       ('Gordana', 'Marinković', '1975-12-05', 'Dijabetes tip 1', 'Pump insulin terapija'),
                                                                                       ('Nikola', 'Filipović', '1988-08-19', 'Epilepsija', NULL),
                                                                                       ('Jelena', 'Vasić', '1963-01-28', 'Hronična bubrežna insuficijencija stadium 3', NULL),
                                                                                       ('Zoran', 'Ilić', '1957-05-16', 'Karcinom prostate, hormonska terapija', NULL),
                                                                                       ('Tatjana', 'Stanković', '1985-10-07', 'Multipla skleroza, relapsno-remitentni tip', NULL),
                                                                                       ('Borislav', 'Popović', '1942-03-31', 'Srčana insuficijencija EF 35%', 'ICD ugrajen 2018'),
                                                                                       ('Milena', 'Bogdanović', '1995-07-12', 'Crohnova bolest', NULL),
                                                                                       ('Aleksandar', 'Todorović', '1967-09-23', 'Reumatoidni artritis, seronegativni', NULL),
                                                                                       ('Snežana', 'Milošević', '1979-04-04', 'Hipotireoza', NULL),
                                                                                       ('Radoslav', 'Stefanović', '1953-12-17', 'Karcinom pluća NSCLC stadijum IIIa', NULL),
                                                                                       ('Biljana', 'Đukić', '1986-02-28', 'Anksiozni poremećaj, depresija', NULL),
                                                                                       ('Ivan', 'Vuković', '1971-08-11', 'Hronični hepatitis C genotip 1b', NULL),
                                                                                       ('Nataša', 'Kovačević', '1960-06-02', 'Osteoporoza, postmenopauza', NULL),
                                                                                       ('Siniša', 'Lukić', '1945-04-19', 'Alzhajmerova demencija blago-umeren stadijum', 'Staratelj supruga'),
                                                                                       ('Valentina', 'Marković', '1993-11-30', 'PCOS, infertilitet', NULL),
                                                                                       ('Marijan', 'Ristić', '1938-07-08', 'Hronična limfocitna leukemija', NULL),
                                                                                       ('Zorana', 'Simić', '1988-03-25', 'Ulcerozni kolitis', NULL),
                                                                                       ('Branimir', 'Pavlović', '1965-10-14', 'Dijabetes tip 2, nefropatija', NULL),
                                                                                       ('Mirjana', 'Ivanović', '1974-05-06', 'Karcinom dojke HER2+, hormonski receptor negativan', NULL),
                                                                                       ('Stevan', 'Đorđević', '1959-01-22', 'Atrijalna fibrilacija, antikoagulantna terapija', NULL),
                                                                                       ('Aleksandra', 'Vasiljević', '1997-08-09', 'Juvenilni idiopatski artritis', NULL),
                                                                                       ('Dejan', 'Živković', '1982-12-03', 'Hipertenzija, hipertrofija leve komore', NULL),
                                                                                       ('Lidija', 'Avramović', '1956-06-28', 'Kolorektalni karcinom stadijum II', NULL),
                                                                                       ('Vladan', 'Cvetković', '1969-03-15', 'Ishemična kardiomiopatija EF 40%', NULL),
                                                                                       ('Marija', 'Stošić', '1991-09-27', 'Psorijaza plak tipa, umeren stepen', NULL),
                                                                                       ('Nebojša', 'Lukić', '1948-11-10', 'Dijabetes tip 2, retinopatija', NULL),
                                                                                       ('Dragica', 'Mitrović', '1977-04-22', 'Sistemska skleroza', NULL),
                                                                                       ('Srdjan', 'Filipović', '1984-07-17', 'Ankylozantni spondilitis', NULL),
                                                                                       ('Jelena', 'Đurić', '1999-02-08', 'Inflamatorna bolest creva, Crohn', NULL),
                                                                                       ('Branko', 'Nešić', '1953-10-30', 'Benigna hiperplazija prostate, stadijum II', NULL),
                                                                                       ('Violeta', 'Vujović', '1968-05-13', 'Karcinom grlića materice, HPV+', NULL),
                                                                                       ('Radomir', 'Antić', '1944-08-25', 'Hronična opstruktivna plućna bolest IV stadijum', 'O2 terapija kući'),
                                                                                       ('Zorica', 'Radović', '1975-03-09', 'Migrena sa aurom, hronična forma', NULL),
                                                                                       ('Mirko', 'Spasić', '1962-11-20', 'Dijabetes tip 2, periferna neuropatija', NULL),
                                                                                       ('Tatjana', 'Jovanović', '1987-06-04', 'Hashimotov tiroiditis', NULL),
                                                                                       ('Slobodan', 'Marković', '1958-09-16', 'Karcinom mokraćnog mehura, stadijum I', NULL),
                                                                                       ('Vesna', 'Nikolić', '1979-01-31', 'Fibromialgija', NULL),
                                                                                       ('Goran', 'Stevanović', '1946-07-22', 'Aortna stenoza, umerena', NULL),
                                                                                       ('Ivana', 'Jokić', '1994-04-14', 'Sistemski lupus eritematozus sa nefritisom', NULL),
                                                                                       ('Radoslav', 'Tašić', '1971-10-05', 'Hepatocelularni karcinom, HCV pozitivan', NULL),
                                                                                       ('Milanka', 'Vučić', '1950-03-18', 'Reumatoidni artritis, pozitivna na anti-CCP', NULL),
                                                                                       ('Aleksandar', 'Milošević', '1989-08-29', 'Psorijatični artritis', NULL),
                                                                                       ('Dragana', 'Savić', '1963-12-10', 'Karcinom jajnika stadijum IIIc', NULL),
                                                                                       ('Tomislav', 'Đorđević', '1937-05-03', 'Hronična limfocitna leukemija stadijum III', NULL),
                                                                                       ('Nina', 'Petrović', '1996-07-16', 'Dijabetes tip 1, ketoacidoza u anamnezi', NULL),
                                                                                       ('Nenad', 'Stanojević', '1955-02-27', 'Karcinom pankrensa stadijum II', NULL),
                                                                                       ('Maja', 'Bogosavljević', '1980-09-21', 'Depresija, bipolarni poremećaj tip II', NULL),
                                                                                       ('Vladimir', 'Krstić', '1973-04-08', 'Hronično bubrežno zatajenje stadium 4, dijabetična nefropatija', NULL),
                                                                                       ('Branka', 'Milić', '1961-11-15', 'Karcinom štitaste žlezde, papilarni', NULL),
                                                                                       ('Predrag', 'Janković', '1986-06-30', 'Ulcerozni kolitis, pankolitis', NULL),
                                                                                       ('Ljiljana', 'Simović', '1949-01-24', 'Osteoartritis kolena bilateralno', NULL),
                                                                                       ('Radovan', 'Veselinović', '1976-08-12', 'Hipertenzija stadijum 2, dijabetes tip 2', NULL),
                                                                                       ('Miroslava', 'Đorđević', '1990-03-05', 'Multipla skleroza, primarno progresivna', NULL),
                                                                                       ('Dragoljub', 'Stanković', '1944-10-18', 'Hronična srčana insuficijencija NYHA III', NULL),
                                                                                       ('Sanja', 'Vuković', '1983-07-09', 'Karcinom dojke ER+/PR+, luminal A', NULL),
                                                                                       ('Stanislav', 'Popović', '1968-02-22', 'Dijabetes tip 2, makroangiopatija', NULL),
                                                                                       ('Daliborka', 'Radojičić', '1952-09-14', 'Atrijalna fibrilacija, hronična forma', NULL),
                                                                                       ('Nemanja', 'Avramović', '1992-05-27', 'Crohnova bolest, ileocolitis', NULL),
                                                                                       ('Mileva', 'Nikolić', '1947-12-31', 'Kongestivna srčana insuficijencija', NULL),
                                                                                       ('Aleksandar', 'Zdravković', '1978-04-16', 'Karcinom bubrežnih ćelija, stadijum II', NULL),
                                                                                       ('Desanka', 'Lukić', '1956-08-03', 'Reumatoidni artritis sa vanartikularnim manifestacijama', NULL),
                                                                                       ('Mihailo', 'Stojanović', '1985-11-08', 'Epilepsija, generalizovani tonično-klonični napadi', NULL),
                                                                                       ('Tijana', 'Đukić', '1998-03-21', 'PCOS, insulinska rezistencija', NULL),
                                                                                       ('Slobodanka', 'Živanović', '1963-06-15', 'Karcinom materice, endometrioidni tip', NULL),
                                                                                       ('Borivoje', 'Nikolić', '1940-10-28', 'Demencija Lewijevih telešaca', NULL),
                                                                                       ('Milunka', 'Šušić', '1957-01-09', 'Hronični hepatitis B, HBeAg negativan', NULL),
                                                                                       ('Radica', 'Lazarević', '1971-07-22', 'Dijabetes tip 2, dijabetično stopalo', NULL),
                                                                                       ('Milorad', 'Janković', '1948-04-05', 'Karcinom prostate metastatski', NULL),
                                                                                       ('Jadranka', 'Milovanović', '1980-09-18', 'Sistemska skleroza, difuzna forma', NULL),
                                                                                       ('Stevan', 'Vuković', '1965-12-01', 'Ishemični moždani udar u anamnezi', NULL),
                                                                                       ('Slavoljub', 'Petrović', '1953-03-14', 'Hronična opstruktivna plućna bolest III stadijum', NULL),
                                                                                       ('Vesna', 'Đorđević', '1988-06-27', 'Psorijaza, eritrodermički tip', NULL),
                                                                                       ('Milutin', 'Stanković', '1945-11-10', 'Aortna insuficijencija umerena', NULL),
                                                                                       ('Zorana', 'Filipović', '1973-04-23', 'Karcinom debelog creva stadijum III', NULL),
                                                                                       ('Dragoljub', 'Milošević', '1960-09-06', 'Dijabetes tip 2, kardiomiopatija', NULL),
                                                                                       ('Slavica', 'Bogdanović', '1991-01-19', 'Hashimotov tiroiditis, hipotireoza', NULL),
                                                                                       ('Ranko', 'Stevanović', '1958-08-02', 'Aterosklerotska bolest koronarnih arterija', NULL),
                                                                                       ('Vesna', 'Milenković', '1976-05-15', 'Ankilozantni spondilitis, HLA-B27 pozitivan', NULL),
                                                                                       ('Dragan', 'Cvetanović', '1943-12-28', 'Hronična limfocitna leukemija stadijum IV', NULL),
                                                                                       ('Gordana', 'Filipović', '1969-03-11', 'Osteoporoza, niska trauma fraktura', NULL),
                                                                                       ('Mladen', 'Radovanović', '1984-07-24', 'Charcot-Marie-Tooth bolest', NULL),
                                                                                       ('Biljana', 'Stanojević', '1997-10-07', 'Dijabetes tip 1, juvenilni onset', NULL),
                                                                                       ('Milorad', 'Avramović', '1951-01-20', 'Karcinom jednjaka stadijum IIb', NULL),
                                                                                       ('Svetlana', 'Đurđević', '1979-06-03', 'Celjakija, refraktorna forma', NULL),
                                                                                       ('Bogdan', 'Marković', '1966-11-16', 'Hronična srčana insuficijencija EF 25%', 'Kandidat za transplantaciju'),
                                                                                       ('Jagoda', 'Paunović', '1955-04-29', 'Karcinom jetre, HCC', NULL),
                                                                                       ('Drago', 'Milijić', '1939-09-12', 'Arterioskleroza donjih ekstremiteta stadijum III', NULL),
                                                                                       ('Milunka', 'Dimitrijević', '1982-02-25', 'Sistemski vaskulitis, ANCA asocirani', NULL),
                                                                                       ('Saša', 'Cvetković', '1947-07-08', 'Multipli mijelom, IgG kappa tip', NULL),
                                                                                       ('Tamara', 'Jović', '1995-12-21', 'Crohnova bolest, fistulizantna forma', NULL),
                                                                                       ('Radenko', 'Savić', '1974-05-14', 'Dijabetes tip 2, stadijum 3 HBB', NULL),
                                                                                       ('Zorica', 'Petrović', '1961-10-27', 'Postmenopauza, osteoporoza', NULL),
-- FIX: dodat 100. pacijent (potreban za bolnica_pacijent pacijent_id=100)
                                                                                       ('Dragan', 'Cvetanović', '1980-05-15', 'Dijabetes tip 2', NULL);

-- ─────────────────────────────────────────
-- instrument (96 redova)
-- ─────────────────────────────────────────
INSERT INTO instrument (bolnica_id, tip_id, datum_nabavke, datum_proizvodnje) VALUES
                                                                                  (1,1,'2018-03-15','2017-11-20'),(1,2,'2019-06-10','2019-01-05'),(1,3,'2020-01-22','2019-08-14'),
                                                                                  (1,4,'2017-09-30','2016-12-01'),(1,5,'2021-04-18','2020-10-22'),(1,6,'2016-07-25','2015-11-30'),
                                                                                  (1,9,'2022-02-14','2021-09-10'),(1,10,'2019-11-08','2019-05-20'),(1,14,'2020-08-30','2020-03-15'),
                                                                                  (1,15,'2021-07-12','2021-02-28'),(2,1,'2019-05-20','2018-12-10'),(2,3,'2020-09-14','2020-04-22'),
                                                                                  (2,4,'2018-11-05','2018-03-18'),(2,7,'2021-03-28','2020-09-15'),(2,9,'2017-12-18','2017-06-25'),
                                                                                  (2,11,'2022-01-15','2021-07-08'),(2,12,'2020-06-22','2020-01-10'),(2,14,'2019-08-10','2019-03-20'),
                                                                                  (3,1,'2020-04-08','2019-10-15'),(3,2,'2021-08-25','2021-03-12'),(3,3,'2019-03-17','2018-09-22'),
                                                                                  (3,5,'2022-06-30','2022-01-18'),(3,8,'2018-10-22','2018-05-05'),(3,10,'2020-12-14','2020-07-28'),
                                                                                  (3,13,'2021-05-18','2021-01-02'),(3,16,'2019-07-25','2019-02-10'),(4,1,'2021-02-10','2020-08-22'),
                                                                                  (4,3,'2019-09-18','2019-04-05'),(4,6,'2020-05-27','2019-11-14'),(4,9,'2022-03-08','2021-10-20'),
                                                                                  (4,14,'2018-07-15','2018-01-28'),(5,1,'2020-11-22','2020-06-08'),(5,3,'2021-07-14','2021-02-25'),
                                                                                  (5,8,'2019-04-05','2018-10-18'),(5,15,'2022-08-20','2022-03-07'),(6,1,'2017-06-18','2017-01-05'),
                                                                                  (6,2,'2019-10-28','2019-05-15'),(6,4,'2021-09-12','2021-04-25'),(6,7,'2018-03-22','2017-09-08'),
                                                                                  (6,10,'2020-07-08','2020-02-20'),(7,1,'2019-01-15','2018-07-28'),(7,3,'2020-10-20','2020-05-07'),
                                                                                  (7,5,'2021-11-28','2021-06-14'),(7,9,'2018-08-25','2018-03-12'),(7,12,'2022-04-15','2021-11-28'),
                                                                                  (8,1,'2020-03-28','2019-10-10'),(8,3,'2019-12-14','2019-07-01'),(8,6,'2021-06-08','2021-01-22'),
                                                                                  (8,9,'2018-05-20','2017-12-07'),(8,14,'2022-09-25','2022-04-12'),(9,1,'2019-08-12','2019-03-25'),
                                                                                  (9,2,'2021-01-28','2020-08-15'),(9,8,'2018-11-18','2018-06-05'),(9,11,'2020-05-15','2019-12-28'),
                                                                                  (9,15,'2022-07-22','2022-02-08'),(10,1,'2021-04-05','2020-10-18'),(10,3,'2020-02-18','2019-09-05'),
                                                                                  (10,9,'2019-06-28','2019-01-14'),(10,14,'2022-10-12','2022-05-28'),(11,1,'2020-09-15','2020-04-02'),
                                                                                  (11,3,'2021-12-22','2021-07-08'),(11,6,'2019-05-08','2018-11-22'),(11,9,'2022-06-18','2022-01-05'),
                                                                                  (12,1,'2018-12-10','2018-06-22'),(12,3,'2020-08-25','2020-03-12'),(12,8,'2021-10-18','2021-05-05'),
                                                                                  (12,14,'2019-04-15','2018-10-28'),(13,2,'2022-02-28','2021-09-14'),(13,4,'2020-07-12','2020-02-25'),
                                                                                  (13,9,'2018-09-22','2018-04-08'),(13,12,'2021-11-08','2021-06-22'),(14,1,'2019-11-18','2019-06-05'),
                                                                                  (14,3,'2021-03-15','2020-10-28'),(14,9,'2018-06-25','2018-01-12'),(14,15,'2022-08-08','2022-03-22'),
                                                                                  (15,1,'2020-06-22','2020-01-08'),(15,3,'2019-02-08','2018-08-22'),(15,8,'2021-09-28','2021-04-14'),
                                                                                  (16,1,'2021-07-18','2021-02-05'),(16,6,'2019-10-05','2019-04-18'),(16,9,'2020-04-25','2019-11-08'),
                                                                                  (17,1,'2018-08-15','2018-03-02'),(17,3,'2020-11-28','2020-06-14'),(17,9,'2022-05-12','2021-12-25'),
                                                                                  (18,1,'2021-05-25','2020-12-12'),(18,3,'2019-07-15','2019-02-28'),(18,8,'2022-09-08','2022-04-22'),
                                                                                  (19,1,'2020-02-12','2019-08-25'),(19,3,'2021-06-28','2021-01-14'),(19,9,'2018-10-15','2018-05-01'),
                                                                                  (20,1,'2019-03-22','2018-09-08'),(20,3,'2021-08-12','2021-03-25'),(20,6,'2020-05-08','2019-11-22'),
                                                                                  (21,1,'2022-01-25','2021-08-12'),(21,4,'2020-09-08','2020-04-22'),(21,9,'2018-04-15','2017-10-28');

-- ─────────────────────────────────────────
-- bolnica_pacijent
-- ─────────────────────────────────────────
INSERT INTO bolnica_pacijent (bolnica_id, pacijent_id, status_prisustva, datum_prijema, iskljucivo) VALUES
                                                                                                        (1,1,'aktivan','2024-01-15',FALSE),(1,2,'aktivan','2024-02-10',FALSE),(1,3,'aktivan','2024-03-05',TRUE),
                                                                                                        (1,4,'aktivan','2024-01-20',FALSE),(1,5,'otpušten','2023-11-15',FALSE),(1,6,'aktivan','2024-04-01',TRUE),
                                                                                                        (1,7,'aktivan','2024-02-28',FALSE),(1,8,'aktivan','2024-03-12',FALSE),(1,9,'aktivan','2024-01-08',TRUE),
                                                                                                        (1,10,'aktivan','2024-04-15',FALSE),(2,11,'aktivan','2024-01-22',FALSE),(2,12,'aktivan','2024-02-15',TRUE),
                                                                                                        (2,13,'aktivan','2024-03-18',FALSE),(2,14,'aktivan','2024-01-05',FALSE),(2,15,'otpušten','2023-12-20',FALSE),
                                                                                                        (2,16,'aktivan','2024-04-08',FALSE),(2,17,'aktivan','2024-02-22',TRUE),(2,18,'aktivan','2024-03-25',FALSE),
                                                                                                        (3,19,'aktivan','2024-01-18',FALSE),(3,20,'aktivan','2024-02-05',FALSE),(3,21,'aktivan','2024-03-22',FALSE),
                                                                                                        (3,22,'aktivan','2024-04-12',FALSE),(3,23,'otpušten','2023-10-15',FALSE),(3,24,'aktivan','2024-01-28',TRUE),
                                                                                                        (3,25,'aktivan','2024-02-18',FALSE),(3,26,'aktivan','2024-03-08',TRUE),(3,27,'aktivan','2024-04-22',FALSE),
                                                                                                        (4,28,'aktivan','2024-01-12',FALSE),(4,29,'aktivan','2024-02-25',FALSE),(4,30,'aktivan','2024-03-15',FALSE),
                                                                                                        (4,31,'otpušten','2023-09-20',FALSE),(4,32,'aktivan','2024-04-05',FALSE),(4,33,'aktivan','2024-01-30',FALSE),
                                                                                                        (5,34,'aktivan','2024-02-08',FALSE),(5,35,'aktivan','2024-03-28',FALSE),(5,36,'aktivan','2024-01-25',TRUE),
                                                                                                        (5,37,'aktivan','2024-04-18',FALSE),(5,38,'aktivan','2024-02-12',FALSE),(5,39,'otpušten','2023-11-08',FALSE),
                                                                                                        (6,40,'aktivan','2024-01-10',FALSE),(6,41,'aktivan','2024-03-02',FALSE),(6,42,'aktivan','2024-04-25',FALSE),
                                                                                                        (6,43,'aktivan','2024-02-20',TRUE),(6,44,'otpušten','2023-08-15',FALSE),(6,45,'aktivan','2024-03-10',FALSE),
                                                                                                        (7,46,'aktivan','2024-01-05',FALSE),(7,47,'aktivan','2024-02-28',FALSE),(7,48,'aktivan','2024-04-02',TRUE),
                                                                                                        (7,49,'aktivan','2024-03-20',FALSE),(7,50,'aktivan','2024-01-22',FALSE),(7,51,'otpušten','2023-07-10',FALSE),
                                                                                                        (8,52,'aktivan','2024-02-15',FALSE),(8,53,'aktivan','2024-03-05',FALSE),(8,54,'aktivan','2024-01-18',TRUE),
                                                                                                        (8,55,'aktivan','2024-04-10',FALSE),(8,56,'otpušten','2023-06-25',FALSE),(8,57,'aktivan','2024-02-22',FALSE),
                                                                                                        (9,58,'aktivan','2024-03-28',FALSE),(9,59,'aktivan','2024-01-08',FALSE),(9,60,'aktivan','2024-04-15',FALSE),
                                                                                                        (9,61,'aktivan','2024-02-05',TRUE),(9,62,'otpušten','2023-05-18',FALSE),(9,63,'aktivan','2024-03-12',FALSE),
                                                                                                        (10,64,'aktivan','2024-01-28',FALSE),(10,65,'aktivan','2024-02-18',FALSE),(10,66,'aktivan','2024-04-08',FALSE),
                                                                                                        (10,67,'aktivan','2024-03-25',TRUE),(10,68,'otpušten','2023-04-22',FALSE),(10,69,'aktivan','2024-01-15',FALSE),
                                                                                                        (11,70,'aktivan','2024-02-08',FALSE),(11,71,'aktivan','2024-03-18',FALSE),(11,72,'aktivan','2024-04-28',FALSE),
                                                                                                        (11,73,'aktivan','2024-01-25',FALSE),(11,74,'otpušten','2023-03-15',FALSE),(12,75,'aktivan','2024-02-28',FALSE),
                                                                                                        (12,76,'aktivan','2024-03-08',TRUE),(12,77,'aktivan','2024-01-12',FALSE),(12,78,'aktivan','2024-04-20',FALSE),
                                                                                                        (13,79,'aktivan','2024-02-22',FALSE),(13,80,'aktivan','2024-03-15',FALSE),(13,81,'aktivan','2024-01-05',TRUE),
                                                                                                        (13,82,'aktivan','2024-04-12',FALSE),(14,83,'aktivan','2024-02-10',FALSE),(14,84,'aktivan','2024-03-22',FALSE),
                                                                                                        (14,85,'aktivan','2024-01-20',FALSE),(14,86,'otpušten','2023-02-10',FALSE),(15,87,'aktivan','2024-04-05',FALSE),
                                                                                                        (15,88,'aktivan','2024-02-15',TRUE),(15,89,'aktivan','2024-03-28',FALSE),(15,90,'aktivan','2024-01-08',FALSE),
                                                                                                        (16,91,'aktivan','2024-04-18',FALSE),(16,92,'aktivan','2024-02-25',FALSE),(16,93,'otpušten','2023-01-20',FALSE),
                                                                                                        (17,94,'aktivan','2024-03-12',FALSE),(17,95,'aktivan','2024-01-28',FALSE),(17,96,'aktivan','2024-04-22',FALSE),
                                                                                                        (18,97,'aktivan','2024-02-05',TRUE),(18,98,'aktivan','2024-03-18',FALSE),(19,99,'aktivan','2024-01-15',FALSE),
                                                                                                        (19,100,'aktivan','2024-04-08',FALSE),(20,1,'na_čekanju','2024-05-01',FALSE),(20,2,'na_čekanju','2024-05-05',FALSE),
                                                                                                        (21,3,'aktivan','2024-03-01',FALSE),(21,4,'aktivan','2024-04-10',FALSE),(22,5,'aktivan','2024-02-20',FALSE),
                                                                                                        (22,6,'na_čekanju','2024-05-10',FALSE),(23,7,'aktivan','2024-01-25',FALSE),(23,8,'aktivan','2024-03-05',FALSE),
                                                                                                        (24,9,'na_čekanju','2024-05-15',FALSE),(24,10,'aktivan','2024-02-12',FALSE),(25,11,'aktivan','2024-04-28',FALSE),
                                                                                                        (25,12,'aktivan','2024-03-15',FALSE);

-- ─────────────────────────────────────────
-- bolnica_supstanca
-- FIX: dodati svi parovi potrebni za utrosak_supstance
-- ─────────────────────────────────────────
INSERT INTO bolnica_supstanca (bolnica_id, supstanca_id, dostupna_kolicina, status) VALUES
                                                                                        (1,1,500.00,'dostupna'),(1,2,300.00,'dostupna'),(1,3,200.00,'dostupna'),(1,4,1000.00,'dostupna'),
                                                                                        (1,5,400.00,'dostupna'),(1,6,350.00,'dostupna'),(1,7,250.00,'dostupna'),(1,8,150.00,'dostupna'),
                                                                                        (1,9,80.00,'dostupna'),(1,10,120.00,'dostupna'),(1,11,90.00,'dostupna'),(1,12,85.00,'dostupna'),
                                                                                        (1,13,100.00,'dostupna'),(1,14,100.00,'dostupna'),(1,21,60.00,'dostupna'),(1,22,45.00,'dostupna'),
                                                                                        (1,25,100.00,'dostupna'),(1,30,100.00,'dostupna'),(1,36,100.00,'dostupna'),(1,37,100.00,'dostupna'),
                                                                                        (1,38,100.00,'dostupna'),(1,42,100.00,'dostupna'),(1,71,100.00,'dostupna'),(1,73,100.00,'dostupna'),
                                                                                        (1,74,100.00,'dostupna'),(1,79,100.00,'dostupna'),(1,84,100.00,'dostupna'),(1,85,100.00,'dostupna'),
                                                                                        (1,88,100.00,'dostupna'),(1,89,100.00,'dostupna'),(1,90,500.00,'dostupna'),(1,91,100.00,'dostupna'),
                                                                                        (1,96,100.00,'dostupna'),(1,97,100.00,'dostupna'),(1,98,100.00,'dostupna'),
                                                                                        (2,13,30.00,'dostupna'),(2,14,25.00,'dostupna'),(2,15,20.00,'dostupna'),(2,16,15.00,'dostupna'),
                                                                                        (2,17,12.00,'dostupna'),(2,18,10.00,'dostupna'),(2,19,8.00,'dostupna'),(2,20,7.00,'dostupna'),
                                                                                        (2,21,50.00,'dostupna'),(2,22,40.00,'dostupna'),(2,23,35.00,'dostupna'),(2,24,30.00,'dostupna'),
                                                                                        (3,1,400.00,'dostupna'),(3,2,250.00,'dostupna'),(3,5,300.00,'dostupna'),(3,8,100.00,'dostupna'),
                                                                                        (3,9,60.00,'dostupna'),(3,15,100.00,'dostupna'),(3,25,200.00,'dostupna'),(3,26,150.00,'dostupna'),
                                                                                        (3,29,500.00,'dostupna'),(3,30,400.00,'dostupna'),(3,81,100.00,'dostupna'),
                                                                                        (4,1,300.00,'dostupna'),(4,4,800.00,'dostupna'),(4,7,200.00,'dostupna'),(4,31,100.00,'dostupna'),
                                                                                        (4,32,80.00,'dostupna'),(4,43,500.00,'dostupna'),(4,44,300.00,'dostupna'),(4,58,100.00,'dostupna'),
                                                                                        (4,59,100.00,'dostupna'),
                                                                                        (5,1,200.00,'dostupna'),(5,45,150.00,'dostupna'),(5,46,120.00,'dostupna'),(5,47,100.00,'dostupna'),
                                                                                        (5,48,80.00,'dostupna'),(5,49,60.00,'dostupna'),(5,50,40.00,'dostupna'),
                                                                                        (6,1,600.00,'dostupna'),(6,6,400.00,'dostupna'),(6,7,300.00,'dostupna'),(6,9,100.00,'dostupna'),
                                                                                        (6,10,80.00,'dostupna'),(6,82,200.00,'dostupna'),(6,83,150.00,'dostupna'),(6,84,100.00,'dostupna'),
                                                                                        (7,1,350.00,'dostupna'),(7,2,200.00,'dostupna'),(7,4,600.00,'dostupna'),(7,51,80.00,'dostupna'),
                                                                                        (7,52,60.00,'dostupna'),(7,53,40.00,'dostupna'),(7,54,30.00,'dostupna'),(7,55,100.00,'dostupna'),
                                                                                        (7,57,100.00,'dostupna'),(7,76,100.00,'dostupna'),
                                                                                        (8,1,250.00,'dostupna'),(8,3,150.00,'dostupna'),(8,55,100.00,'dostupna'),(8,56,80.00,'dostupna'),
                                                                                        (8,57,60.00,'dostupna'),(8,58,40.00,'dostupna'),(8,59,30.00,'dostupna'),
                                                                                        (9,1,180.00,'dostupna'),(9,4,700.00,'dostupna'),(9,45,200.00,'dostupna'),(9,46,150.00,'dostupna'),
                                                                                        (9,47,100.00,'dostupna'),(9,48,80.00,'dostupna'),(9,50,100.00,'dostupna'),
                                                                                        (10,1,150.00,'dostupna'),(10,2,100.00,'dostupna'),(10,60,50.00,'dostupna'),(10,61,40.00,'dostupna'),
                                                                                        (10,62,30.00,'dostupna'),(10,63,20.00,'dostupna'),
                                                                                        (11,1,200.00,'dostupna'),(11,4,500.00,'dostupna'),(11,64,80.00,'dostupna'),(11,65,60.00,'dostupna'),
                                                                                        (11,66,40.00,'dostupna'),
                                                                                        (12,1,250.00,'dostupna'),(12,67,100.00,'dostupna'),(12,68,80.00,'dostupna'),(12,69,60.00,'dostupna'),
                                                                                        (13,1,300.00,'dostupna'),(13,70,50.00,'dostupna'),(13,71,40.00,'dostupna'),(13,72,30.00,'dostupna'),
                                                                                        (14,1,350.00,'dostupna'),(14,25,200.00,'dostupna'),(14,26,150.00,'dostupna'),(14,27,100.00,'dostupna'),
                                                                                        (15,1,200.00,'dostupna'),(15,73,80.00,'dostupna'),(15,74,60.00,'dostupna'),
                                                                                        (16,1,150.00,'dostupna'),(16,75,100.00,'dostupna'),(16,76,80.00,'dostupna'),
                                                                                        (17,1,400.00,'dostupna'),(17,11,200.00,'dostupna'),(17,12,150.00,'dostupna'),(17,87,100.00,'dostupna'),
                                                                                        (17,90,300.00,'dostupna'),(17,92,100.00,'dostupna'),
                                                                                        (18,1,180.00,'dostupna'),(18,77,60.00,'dostupna'),(18,78,40.00,'dostupna'),
                                                                                        (19,1,160.00,'dostupna'),(19,79,50.00,'dostupna'),(19,80,40.00,'dostupna'),
                                                                                        (20,1,140.00,'dostupna'),(20,81,70.00,'dostupna'),(20,85,50.00,'dostupna');

-- ─────────────────────────────────────────
-- istrazivanje (100 redova)
-- ─────────────────────────────────────────
INSERT INTO istrazivanje (naziv, protokol_id) VALUES
                                                  ('Ispitivanje amlodipina vs. lisinoprilа kod esencijalne hipertenzije', 1),
                                                  ('Metformin vs. empagliflozin kod T2DM sa KVB', 3),
                                                  ('Anti-PD1 terapija kod uznapredovalog melanoma', 6),
                                                  ('Azitromicin vs. amoksicilin kod vanbolničke pneumonije', 7),
                                                  ('Efikasnost rituksimaba kod ne-Hodgkinovog limfoma', 16),
                                                  ('Adalimumab kod aktivnog reumatoidnog artritisa', 15),
                                                  ('Levetiracetam vs. karbamazepin kod novootkrivene epilepsije', 52),
                                                  ('Duloksetin kod hroničnog bola u leđima', 27),
                                                  ('Pembrolizumab kod NSCLC sa PD-L1 ekspresijom', 5),
                                                  ('Rosuvastatin vs. atorvastatin u sekundarnoj prevenciji', 12),
                                                  ('Rivaroksaban u prevenciji moždanog udara kod AF', 4),
                                                  ('Esomeprazol vs. omeprazol kod GERB', 5),
                                                  ('Infliksimab kod umereno-teške Crohnove bolesti', 45),
                                                  ('Salmeterol/flutikazon vs. tiotropijum kod HOBP', 19),
                                                  ('Trastuzumab uz hemioterapiju kod HER2+ karcinoma dojke', 17),
                                                  ('Metilprednizolon vs. deksametazon kod multiple skleroze', 51),
                                                  ('GLP-1 agonisti kod gojaznih pacijenata sa T2DM', 18),
                                                  ('CAR-T terapija kod refraktornog B-ćelijskog limfoma', 46),
                                                  ('Celekoksib vs. ibuprofen kod osteoartritisa kolena', 26),
                                                  ('Enoksaparin u prevenciji DVT posle elektivne hirurgije', 85),
                                                  ('Pembrolizumab + hemioterapija kod metastatskog NSCLC', 5),
                                                  ('Vorikonazol kod invazivne aspergiloze', 33),
                                                  ('Mepolizumab kod teške eozinofilne astme', 20),
                                                  ('Sofosbuvir/ledipasvir kod HCV genotip 1', 22),
                                                  ('Denosumab vs. zolendronska kiselina kod osteoporoze', 14),
                                                  ('Ipilimumab + nivolumab kod metastatskog melanoma', 6),
                                                  ('Karbamazepin vs. okskarbazepin kod parcijalne epilepsije', 52),
                                                  ('Sertralin kod velikog depresivnog poremećaja', 9),
                                                  ('Escitalopram vs. venlafaksin kod depresije', 9),
                                                  ('Kvetiapin kod bipolarnog poremećaja I', 54),
                                                  ('Donepezil kod blage Alzhajmerove bolesti', 49),
                                                  ('Pregabalin kod dijabetične neuropatije', 68),
                                                  ('Tiklopidin vs. klopidogrel kod ACS', 4),
                                                  ('Adalimumab kod psorijaze plak tipa', 37),
                                                  ('Etanercept kod ankilozantnog spondilitisa', 14),
                                                  ('Biološka terapija kod ulceroznog kolitisa', 44),
                                                  ('Amlodipin vs. verapamil kod stabilne angine', 11),
                                                  ('Losartan vs. kandesartan kod hipertenzije sa DM', 1),
                                                  ('Furosemid vs. torasemid kod srčane insuficijencije', 36),
                                                  ('Heparin vs. enoksaparin u lečenju plućne embolije', 4),
                                                  ('Aciklovir kod herpes simplex encefalitisa', 34),
                                                  ('Ciprofloksacin vs. meropenem kod gram-negativne sepse', 100),
                                                  ('Vankomicin kod MRSA infekcija', 74),
                                                  ('Metotreksat kao sidro DMARD kod RA', 15),
                                                  ('Leflunomid vs. sulfasalazin kod RA', 16),
                                                  ('Tikagrelor vs. klopidogrel kod NSTEMI', 4),
                                                  ('Metformin + sitagliptin kod T2DM', 3),
                                                  ('Insulin glargin vs. insulin detemir kod T1DM', 3),
                                                  ('Levotroksin optimizacija kod hipotireoze', 17),
                                                  ('Dabigatran vs. varfarin kod AF niskog rizika', 4),
                                                  ('Nalokson u lečenju opioidne zavisnosti', 26),
                                                  ('Amoksicilin/klavulanska kiselina kod sinusitisa', 7),
                                                  ('Prednizon kod akutnog egzacerbacije HOBP', 19),
                                                  ('Metilmerkaptoimidazol kod Graves-Basedowljeve bolesti', 17),
                                                  ('Omeprazol u prevenciji NSAID gastropatije', 5),
                                                  ('Enalapril kod asimptomatske disfunkcije LK', 11),
                                                  ('Dobutamin test kod koronarne bolesti srca', 11),
                                                  ('Norepinefrin vs. dopamin kod septičnog šoka', 63),
                                                  ('Epinefrin kod anafilaksije', 91),
                                                  ('Albumin infuzija kod spontanog bakterijskog peritonitisa', 96),
                                                  ('Imunoglobulin i.v. kod Guillain-Barre sindroma', 97),
                                                  ('Eritropoetin alfa kod anemije hroničnih bolesti', 100),
                                                  ('Flukonazol kod kandidijaze jednjaka', 75),
                                                  ('Tenofovir kod HBV infekcije sa cirozom', 43),
                                                  ('Rituksimab kod sistemskog lupusa sa nefritisom', 35),
                                                  ('Bevacizumab kod metastatskog kolorektalnog karcinoma', 18),
                                                  ('Paklitaksel kod karcinoma jajnika', 18),
                                                  ('Cisplatin/pemetreksed kod pleuralnog mezotelioma', 18),
                                                  ('Doksorubicin kod sarkoma mekih tkiva', 18),
                                                  ('Ciklofosfamid kod nefrotskog sindroma', 30),
                                                  ('Morfin vs. oksimorfon kod kancerskog bola', 26),
                                                  ('Tramadol kod postoperativnog bola', 26),
                                                  ('Gabapentin kod postherpetičke neuralgije', 26),
                                                  ('Epoetin alfa kod anemije u hemodijalizi', 30),
                                                  ('Vankomicin terapijsko praćenje', 67),
                                                  ('Tiotropijum kod teške HOBP', 19),
                                                  ('Olanzapin vs. risperidon kod shizofrenije', 55),
                                                  ('Klonazepam kod paničnog poremećaja', 58),
                                                  ('Lamotrigin kod bipolarnog poremećaja II', 10),
                                                  ('Meropenem kod bolničke pneumonije', 21),
                                                  ('Klaritromicin kod H. pylori eradikacije', 72),
                                                  ('Hidroksihlorokin kod SLE', 26),
                                                  ('Sulfasalazin + metotreksat kod RA', 44),
                                                  ('Deksametazon kod cerebralnog edema', 31),
                                                  ('Heparin kod akutnog STEMI', 11),
                                                  ('Nivolumab kod uznapredovalog bubrežnoćelijskog karcinoma', 5),
                                                  ('Pembrolizumab kod karcinoma mokraćnog mehura', 5),
                                                  ('Atezolizumab kod trostruko negativnog karcinoma dojke', 5),
                                                  ('Erlotinib kod NSCLC sa EGFR mutacijom', 5),
                                                  ('Krizotinib kod ALK pozitivnog NSCLC', 5),
                                                  ('Imatinib kod hronične mijeloidne leukemije', 47),
                                                  ('Azacitadin kod mijelodisplastičnog sindroma', 47),
                                                  ('Bortezomib kod multiploga mijeloma', 47),
                                                  ('Lenalidomid kod multiploga mijeloma', 47),
                                                  ('Rituksimab + CHOP kod DLBCL', 46),
                                                  ('Kladribin kod leukemije vlasastih ćelija', 47),
                                                  ('Merkaptopurin kod akutne limfoblastne leukemije', 47),
                                                  ('Idarubicin + citarabin kod AML', 47),
                                                  ('Dasatinib kod Ph+ ALL', 47),
                                                  ('Sorafenib kod hepatocelularnog karcinoma', 43);

-- ─────────────────────────────────────────
-- dizajner_istrazivanja
-- ─────────────────────────────────────────
INSERT INTO dizajner_istrazivanja (istrazivanje_id, istrazivac_id) VALUES
                                                                       (1,1),(1,32),(2,7),(2,39),(3,2),(3,30),(4,13),(4,45),(5,8),(5,34),
                                                                       (6,9),(6,36),(7,4),(7,33),(8,17),(8,44),(9,2),(9,30),(10,1),(10,48),
                                                                       (11,26),(11,32),(12,10),(12,40),(13,24),(13,59),(14,6),(14,41),(15,2),(15,30),
                                                                       (16,4),(16,33),(17,7),(17,39),(18,8),(18,34),(19,9),(19,36),(20,26),(20,48),
                                                                       (21,2),(21,52),(22,45),(22,13),(23,6),(23,41),(24,19),(24,10),(25,14),(25,36),
                                                                       (26,2),(26,30),(27,4),(27,33),(28,17),(28,44),(29,17),(29,44),(30,17),(30,44),
                                                                       (31,31),(31,62),(32,4),(32,33),(33,1),(33,32),(34,19),(34,49),(35,36),(35,9),
                                                                       (36,24),(36,59),(37,1),(37,32),(38,7),(38,39),(39,26),(39,48),(40,26),(40,48),
                                                                       (41,13),(41,45),(42,13),(42,45),(43,13),(43,45),(44,9),(44,36),(45,9),(45,36),
                                                                       (46,1),(46,32),(47,7),(47,39),(48,7),(48,39),(49,7),(49,39),(50,26),(50,48),
                                                                       (51,4),(51,33),(52,13),(52,45),(53,7),(53,39),(54,10),(54,40),(55,1),(55,32),
                                                                       (56,1),(56,32),(57,1),(57,32),(58,13),(58,45),(59,26),(59,48),(60,8),(60,34),
                                                                       (61,45),(61,13),(62,19),(62,10),(63,2),(63,30),(64,2),(64,30),(65,2),(65,30),
                                                                       (66,2),(66,30),(67,2),(67,30),(68,2),(68,30),(69,4),(69,33),(70,4),(70,33),
                                                                       (71,4),(71,33),(72,26),(72,48),(73,4),(73,33),(74,6),(74,41),(75,4),(75,33),
                                                                       (76,4),(76,33),(77,17),(77,44),(78,9),(78,36),(79,9),(79,36),(80,1),(80,32),
                                                                       (81,26),(81,48),(82,2),(82,30),(83,2),(83,30),(84,1),(84,32),(85,2),(85,30),
                                                                       (86,2),(86,30),(87,2),(87,30),(88,2),(88,30),(89,8),(89,34),(90,8),(90,34),
                                                                       (91,8),(91,34),(92,8),(92,34),(93,8),(93,34),(94,8),(94,34),(95,8),(95,34),
                                                                       (96,8),(96,34),(97,8),(97,34),(98,8),(98,34),(99,8),(99,34),(100,24),(100,47);

-- ─────────────────────────────────────────
-- istrazivanje_supstanca
-- ─────────────────────────────────────────
INSERT INTO istrazivanje_supstanca (istrazivanje_id, supstanca_id, potrebna_kolicina) VALUES
                                                                                          (1,38,100.00),(1,6,150.00),(2,2,200.00),(3,19,15.00),(4,71,500.00),
                                                                                          (5,16,20.00),(6,13,25.00),(7,59,100.00),(8,53,80.00),(9,19,12.00),
                                                                                          (10,3,200.00),(10,42,150.00),(11,82,50.00),(12,5,300.00),(13,15,18.00),
                                                                                          (14,45,120.00),(14,46,100.00),(15,17,10.00),(16,30,200.00),(17,2,300.00),
                                                                                          (18,16,8.00),(19,65,200.00),(19,64,150.00),(20,10,80.00),(21,19,10.00),
                                                                                          (21,20,8.00),(22,76,30.00),(23,50,40.00),(24,81,25.00),(25,25,100.00),
                                                                                          (26,19,12.00),(26,20,10.00),(27,58,80.00),(28,51,60.00),(29,52,60.00),
                                                                                          (30,55,40.00),(31,62,30.00),(32,69,80.00),(33,84,100.00),(33,85,80.00),
                                                                                          (34,13,20.00),(35,14,18.00),(36,15,15.00),(37,38,120.00),(37,7,200.00),
                                                                                          (38,36,150.00),(38,37,100.00),(39,8,100.00),(40,10,80.00),(40,82,50.00),
                                                                                          (41,79,40.00),(42,73,60.00),(43,74,30.00),(44,25,150.00),(45,27,120.00),
                                                                                          (45,25,100.00),(46,86,80.00),(47,2,200.00),(48,11,60.00),(48,12,50.00),
                                                                                          (49,88,100.00),(50,83,60.00),(51,4,400.00),(52,71,300.00),(53,30,150.00),
                                                                                          (54,5,250.00),(55,34,200.00),(56,35,180.00),(57,39,150.00),(58,91,10.00),
                                                                                          (59,63,20.00),(59,92,15.00),(60,96,50.00),(61,75,40.00),(62,79,30.00),
                                                                                          (63,16,15.00),(64,18,12.00),(65,21,50.00),(66,22,40.00),(67,23,35.00),
                                                                                          (68,24,30.00),(69,63,25.00),(70,32,150.00),(71,33,120.00),(72,71,400.00),
                                                                                          (73,1,500.00),(74,74,25.00),(75,46,100.00),(76,49,60.00),(77,54,40.00),
                                                                                          (78,25,120.00),(78,27,100.00),(79,25,100.00),(79,26,80.00),(80,30,300.00),
                                                                                          (81,10,60.00),(82,19,10.00),(83,19,8.00),(84,19,12.00),(85,87,50.00),
                                                                                          (86,88,40.00),(87,89,30.00),(88,90,200.00),(89,91,8.00),(90,92,15.00),
                                                                                          (91,93,20.00),(92,94,25.00),(93,95,30.00),(94,96,40.00),(95,97,50.00),
                                                                                          (96,98,60.00),(97,99,70.00),(98,100,80.00),(99,21,45.00),(100,79,35.00);

-- ─────────────────────────────────────────
-- istrazivanje_tip_instrumenta
-- ─────────────────────────────────────────
INSERT INTO istrazivanje_tip_instrumenta (istrazivanje_id, tip_id) VALUES
                                                                       (1,1),(1,16),(2,1),(2,16),(3,9),(3,10),(4,1),(4,8),(5,9),(5,12),
                                                                       (6,1),(6,9),(7,2),(7,16),(8,1),(9,1),(9,8),(10,1),(10,16),(11,1),
                                                                       (12,1),(13,9),(14,1),(14,8),(15,9),(15,12),(16,2),(17,1),(17,16),(18,9),
                                                                       (18,12),(19,1),(20,1),(21,1),(21,8),(22,9),(23,1),(23,8),(24,9),(25,1),
                                                                       (26,9),(27,2),(28,1),(29,1),(30,1),(31,2),(32,1),(33,1),(34,9),(35,1),
                                                                       (36,9),(37,1),(38,1),(39,1),(40,1),(41,9),(42,1),(43,1),(44,9),(45,9);

-- ─────────────────────────────────────────
-- izvodjenje (100 redova)
-- ─────────────────────────────────────────
INSERT INTO izvodjenje (istrazivanje_id, bolnica_id, datum, status) VALUES
                                                                        (1,1,'2024-01-10','uspesno'),(1,3,'2024-02-15','uspesno'),(2,1,'2024-01-20','zapoceto'),
                                                                        (2,2,'2024-02-05','planirano'),(3,2,'2024-01-15','zapoceto'),(3,7,'2024-03-01','planirano'),
                                                                        (4,1,'2024-02-10','uspesno'),(4,3,'2024-03-05','uspesno'),(5,2,'2024-01-25','zapoceto'),
                                                                        (5,8,'2024-02-20','planirano'),(6,1,'2024-01-05','uspesno'),(6,14,'2024-02-15','zapoceto'),
                                                                        (7,4,'2024-01-18','zapoceto'),(7,13,'2024-02-25','planirano'),(8,7,'2024-01-22','zapoceto'),
                                                                        (8,10,'2024-02-28','planirano'),(9,2,'2024-01-08','zapoceto'),(9,1,'2024-02-10','planirano'),
                                                                        (10,1,'2024-01-12','uspesno'),(10,6,'2024-02-18','uspesno'),(11,6,'2024-01-15','zapoceto'),
                                                                        (11,1,'2024-03-01','planirano'),(12,1,'2024-01-20','uspesno'),(12,3,'2024-02-25','uspesno'),
                                                                        (13,3,'2024-01-25','zapoceto'),(13,9,'2024-02-20','planirano'),(14,9,'2024-01-10','zapoceto'),
                                                                        (14,5,'2024-02-15','planirano'),(15,2,'2024-01-05','zapoceto'),(15,8,'2024-03-05','planirano'),
                                                                        (16,4,'2024-01-18','uspesno'),(16,13,'2024-02-22','zapoceto'),(17,1,'2024-01-22','zapoceto'),
                                                                        (17,17,'2024-02-28','planirano'),(18,2,'2024-01-08','zapoceto'),(18,8,'2024-03-10','planirano'),
                                                                        (19,1,'2024-01-12','uspesno'),(19,14,'2024-02-15','zapoceto'),(20,1,'2024-02-01','uspesno'),
                                                                        (20,6,'2024-03-01','planirano'),(21,2,'2024-01-20','zapoceto'),(21,7,'2024-02-20','planirano'),
                                                                        (22,7,'2024-01-15','uspesno'),(22,2,'2024-02-25','zapoceto'),(23,9,'2024-01-25','zapoceto'),
                                                                        (23,5,'2024-03-05','planirano'),(24,3,'2024-01-10','uspesno'),(24,19,'2024-02-15','uspesno'),
                                                                        (25,1,'2024-01-05','zapoceto'),(25,14,'2024-03-01','planirano'),(26,2,'2024-01-18','zapoceto'),
                                                                        (26,7,'2024-02-22','planirano'),(27,4,'2024-01-22','uspesno'),(27,13,'2024-02-28','uspesno'),
                                                                        (28,7,'2024-01-08','zapoceto'),(28,10,'2024-03-10','planirano'),(29,7,'2024-01-12','zapoceto'),
                                                                        (29,10,'2024-02-15','planirano'),(30,7,'2024-02-01','zapoceto'),(30,13,'2024-03-01','planirano'),
                                                                        (31,13,'2024-01-20','zapoceto'),(31,4,'2024-02-20','planirano'),(32,4,'2024-01-15','zapoceto'),
                                                                        (32,7,'2024-02-25','planirano'),(33,1,'2024-01-25','uspesno'),(33,6,'2024-03-05','uspesno'),
                                                                        (34,1,'2024-01-10','zapoceto'),(34,19,'2024-02-15','planirano'),(35,14,'2024-01-05','zapoceto'),
                                                                        (35,1,'2024-03-01','planirano'),(36,3,'2024-01-18','zapoceto'),(36,9,'2024-02-22','planirano'),
                                                                        (37,1,'2024-01-22','uspesno'),(37,6,'2024-02-28','uspesno'),(38,1,'2024-01-08','zapoceto'),
                                                                        (38,3,'2024-03-10','planirano'),(39,1,'2024-01-12','zapoceto'),(39,6,'2024-02-15','planirano'),
                                                                        (40,1,'2024-02-01','uspesno'),(40,6,'2024-03-01','planirano'),(41,1,'2024-01-20','uspesno'),
                                                                        (41,13,'2024-02-20','uspesno'),(42,1,'2024-01-15','zapoceto'),(42,7,'2024-02-25','planirano'),
                                                                        (43,1,'2024-01-25','zapoceto'),(43,7,'2024-03-05','planirano'),(44,1,'2024-01-10','uspesno'),
                                                                        (44,14,'2024-02-15','uspesno'),(45,1,'2024-01-05','zapoceto'),(45,14,'2024-03-01','planirano'),
                                                                        (46,1,'2024-01-18','uspesno'),(46,6,'2024-02-22','uspesno'),(47,1,'2024-01-22','zapoceto'),
                                                                        (47,17,'2024-02-28','planirano'),(48,17,'2024-01-08','zapoceto'),(48,1,'2024-03-10','planirano'),
                                                                        (49,1,'2024-01-12','uspesno'),(49,17,'2024-02-15','uspesno'),(50,6,'2024-02-01','zapoceto'),
                                                                        (50,1,'2024-03-01','planirano');

-- ─────────────────────────────────────────
-- ucesnik_izvodjenja
-- ─────────────────────────────────────────
INSERT INTO ucesnik_izvodjenja (izvodjenje_id, istrazivac_id, uloga, putanja_beleske) VALUES
                                                                                          (1,1,'Glavni izvođač','/beleske/izv1_stefan.pdf'),(1,31,'Asistent',NULL),
                                                                                          (2,2,'Glavni izvođač','/beleske/izv2_stefan.pdf'),(2,9,'Asistent',NULL),
                                                                                          (3,7,'Koordinator','/beleske/izv3_milica.pdf'),(3,16,'Asistent',NULL),
                                                                                          (4,16,'Glavni izvođač',NULL),(4,3,'Asistent',NULL),
                                                                                          (5,11,'Koordinator','/beleske/izv5.pdf'),(5,41,'Asistent',NULL),
                                                                                          (6,11,'Glavni izvođač',NULL),(6,41,'Asistent',NULL),
                                                                                          (7,3,'Koordinator',NULL),(7,9,'Asistent',NULL),
                                                                                          (8,14,'Glavni izvođač','/beleske/izv8.pdf'),(8,33,'Asistent',NULL),
                                                                                          (9,11,'Koordinator','/beleske/izv9.pdf'),(9,41,'Asistent',NULL),
                                                                                          (10,3,'Glavni izvođač',NULL),(10,31,'Asistent',NULL),
                                                                                          (11,38,'Koordinator','/beleske/izv11.pdf'),(11,74,'Asistent',NULL),
                                                                                          (12,38,'Glavni izvođač',NULL),(12,74,'Asistent',NULL),
                                                                                          (13,3,'Koordinator',NULL),(13,9,'Asistent',NULL),
                                                                                          (14,3,'Glavni izvođač',NULL),(14,9,'Asistent',NULL),
                                                                                          (15,11,'Koordinator','/beleske/izv15.pdf'),(15,41,'Asistent',NULL),
                                                                                          (16,11,'Glavni izvođač',NULL),(16,41,'Asistent',NULL),
                                                                                          (17,7,'Koordinator',NULL),(17,16,'Asistent',NULL),
                                                                                          (18,23,'Glavni izvođač','/beleske/izv18.pdf'),(18,46,'Asistent',NULL),
                                                                                          (19,3,'Koordinator',NULL),(19,31,'Asistent',NULL),
                                                                                          (20,3,'Glavni izvođač',NULL),(20,31,'Asistent',NULL),
                                                                                          (21,11,'Koordinator',NULL),(21,41,'Asistent',NULL),
                                                                                          (22,14,'Glavni izvođač',NULL),(22,33,'Asistent',NULL),
                                                                                          (23,57,'Koordinator','/beleske/izv23.pdf'),(23,27,'Asistent',NULL),
                                                                                          (24,3,'Glavni izvođač',NULL),(24,9,'Asistent',NULL),
                                                                                          (25,38,'Koordinator',NULL),(25,74,'Asistent',NULL),
                                                                                          (26,11,'Glavni izvođač',NULL),(26,41,'Asistent',NULL),
                                                                                          (27,3,'Koordinator',NULL),(27,9,'Asistent',NULL),
                                                                                          (28,57,'Glavni izvođač',NULL),(28,27,'Asistent',NULL),
                                                                                          (29,57,'Koordinator',NULL),(29,27,'Asistent',NULL),
                                                                                          (30,57,'Glavni izvođač',NULL),(30,27,'Asistent',NULL),
                                                                                          (31,46,'Koordinator','/beleske/izv31.pdf'),(31,23,'Asistent',NULL),
                                                                                          (32,3,'Glavni izvođač',NULL),(32,9,'Asistent',NULL),
                                                                                          (33,3,'Koordinator',NULL),(33,31,'Asistent',NULL),
                                                                                          (34,49,'Glavni izvođač','/beleske/izv34.pdf'),(34,20,'Asistent',NULL),
                                                                                          (35,38,'Koordinator',NULL),(35,74,'Asistent',NULL),
                                                                                          (36,57,'Glavni izvođač',NULL),(36,27,'Asistent',NULL),
                                                                                          (37,3,'Koordinator',NULL),(37,31,'Asistent',NULL),
                                                                                          (38,3,'Glavni izvođač',NULL),(38,9,'Asistent',NULL),
                                                                                          (39,3,'Koordinator',NULL),(39,31,'Asistent',NULL),
                                                                                          (40,3,'Glavni izvođač',NULL),(40,31,'Asistent',NULL),
                                                                                          (41,3,'Koordinator',NULL),(41,9,'Asistent',NULL),
                                                                                          (42,3,'Glavni izvođač',NULL),(42,9,'Asistent',NULL),
                                                                                          (43,13,'Koordinator','/beleske/izv43.pdf'),(43,31,'Asistent',NULL),
                                                                                          (44,3,'Glavni izvođač',NULL),(44,9,'Asistent',NULL),
                                                                                          (45,38,'Koordinator',NULL),(45,74,'Asistent',NULL),
                                                                                          (46,3,'Glavni izvođač',NULL),(46,31,'Asistent',NULL),
                                                                                          (47,7,'Koordinator',NULL),(47,16,'Asistent',NULL),
                                                                                          (48,7,'Glavni izvođač',NULL),(48,16,'Asistent',NULL),
                                                                                          (49,3,'Koordinator',NULL),(49,31,'Asistent',NULL),
                                                                                          (50,38,'Glavni izvođač',NULL),(50,74,'Asistent',NULL);

-- ─────────────────────────────────────────
-- termin (100 redova)
-- FIX: dodata 2 reda da bi termin_id dostigao 100
-- ─────────────────────────────────────────
INSERT INTO termin (izvodjenje_id, datum, vreme_pocetka, vreme_zavrsetka) VALUES
                                                                              (1,'2024-01-10','08:00:00','10:00:00'),(1,'2024-01-17','08:00:00','10:00:00'),
                                                                              (2,'2024-02-15','09:00:00','11:00:00'),(2,'2024-02-22','09:00:00','11:00:00'),
                                                                              (3,'2024-01-20','10:00:00','12:00:00'),(3,'2024-01-27','10:00:00','12:00:00'),
                                                                              (4,'2024-02-05','11:00:00','13:00:00'),(4,'2024-02-12','11:00:00','13:00:00'),
                                                                              (5,'2024-01-15','08:30:00','10:30:00'),(5,'2024-01-22','08:30:00','10:30:00'),
                                                                              (6,'2024-03-01','09:30:00','11:30:00'),(7,'2024-02-10','08:00:00','10:00:00'),
                                                                              (7,'2024-02-17','08:00:00','10:00:00'),(8,'2024-03-05','09:00:00','11:00:00'),
                                                                              (9,'2024-01-25','10:00:00','12:00:00'),(9,'2024-02-01','10:00:00','12:00:00'),
                                                                              (10,'2024-02-20','11:00:00','13:00:00'),(11,'2024-01-05','08:30:00','10:30:00'),
                                                                              (11,'2024-01-12','08:30:00','10:30:00'),(12,'2024-02-15','09:30:00','11:30:00'),
                                                                              (13,'2024-01-18','08:00:00','10:00:00'),(13,'2024-01-25','08:00:00','10:00:00'),
                                                                              (14,'2024-02-25','09:00:00','11:00:00'),(15,'2024-01-22','10:00:00','12:00:00'),
                                                                              (15,'2024-01-29','10:00:00','12:00:00'),(16,'2024-02-28','11:00:00','13:00:00'),
                                                                              (17,'2024-01-08','08:30:00','10:30:00'),(17,'2024-01-15','08:30:00','10:30:00'),
                                                                              (18,'2024-02-10','09:30:00','11:30:00'),(19,'2024-01-12','08:00:00','10:00:00'),
                                                                              (19,'2024-01-19','08:00:00','10:00:00'),(20,'2024-02-18','09:00:00','11:00:00'),
                                                                              (21,'2024-01-15','10:00:00','12:00:00'),(21,'2024-01-22','10:00:00','12:00:00'),
                                                                              (22,'2024-03-01','11:00:00','13:00:00'),(23,'2024-01-20','08:30:00','10:30:00'),
                                                                              (23,'2024-01-27','08:30:00','10:30:00'),(24,'2024-02-05','09:30:00','11:30:00'),
                                                                              (25,'2024-01-25','08:00:00','10:00:00'),(25,'2024-02-01','08:00:00','10:00:00'),
                                                                              (26,'2024-02-20','09:00:00','11:00:00'),(27,'2024-01-10','10:00:00','12:00:00'),
                                                                              (27,'2024-01-17','10:00:00','12:00:00'),(28,'2024-02-15','11:00:00','13:00:00'),
                                                                              (29,'2024-01-05','08:30:00','10:30:00'),(29,'2024-01-12','08:30:00','10:30:00'),
                                                                              (30,'2024-03-01','09:30:00','11:30:00'),(31,'2024-01-18','08:00:00','10:00:00'),
                                                                              (31,'2024-01-25','08:00:00','10:00:00'),(32,'2024-02-25','09:00:00','11:00:00'),
                                                                              (33,'2024-01-22','10:00:00','12:00:00'),(33,'2024-01-29','10:00:00','12:00:00'),
                                                                              (34,'2024-02-28','11:00:00','13:00:00'),(35,'2024-01-08','08:30:00','10:30:00'),
                                                                              (35,'2024-01-15','08:30:00','10:30:00'),(36,'2024-02-10','09:30:00','11:30:00'),
                                                                              (37,'2024-01-12','08:00:00','10:00:00'),(37,'2024-01-19','08:00:00','10:00:00'),
                                                                              (38,'2024-02-18','09:00:00','11:00:00'),(39,'2024-01-15','10:00:00','12:00:00'),
                                                                              (39,'2024-01-22','10:00:00','12:00:00'),(40,'2024-03-01','11:00:00','13:00:00'),
                                                                              (41,'2024-01-20','08:30:00','10:30:00'),(41,'2024-01-27','08:30:00','10:30:00'),
                                                                              (42,'2024-02-05','09:30:00','11:30:00'),(43,'2024-01-25','08:00:00','10:00:00'),
                                                                              (43,'2024-02-01','08:00:00','10:00:00'),(44,'2024-02-20','09:00:00','11:00:00'),
                                                                              (45,'2024-01-10','10:00:00','12:00:00'),(45,'2024-01-17','10:00:00','12:00:00'),
                                                                              (46,'2024-02-15','11:00:00','13:00:00'),(47,'2024-01-05','08:30:00','10:30:00'),
                                                                              (47,'2024-01-12','08:30:00','10:30:00'),(48,'2024-03-01','09:30:00','11:30:00'),
                                                                              (49,'2024-01-18','08:00:00','10:00:00'),(49,'2024-01-25','08:00:00','10:00:00'),
                                                                              (50,'2024-02-25','09:00:00','11:00:00'),(50,'2024-03-04','10:00:00','12:00:00'),
                                                                              (1,'2024-01-24','13:00:00','15:00:00'),(3,'2024-02-03','13:00:00','15:00:00'),
                                                                              (5,'2024-01-29','13:00:00','15:00:00'),(9,'2024-02-08','13:00:00','15:00:00'),
                                                                              (11,'2024-01-19','13:00:00','15:00:00'),(13,'2024-02-01','13:00:00','15:00:00'),
                                                                              (17,'2024-01-22','13:00:00','15:00:00'),(19,'2024-01-26','13:00:00','15:00:00'),
                                                                              (21,'2024-01-29','13:00:00','15:00:00'),(25,'2024-02-08','13:00:00','15:00:00'),
                                                                              (27,'2024-01-24','13:00:00','15:00:00'),(29,'2024-01-19','13:00:00','15:00:00'),
                                                                              (31,'2024-02-01','13:00:00','15:00:00'),(33,'2024-02-05','13:00:00','15:00:00'),
                                                                              (37,'2024-01-26','13:00:00','15:00:00'),(39,'2024-01-29','13:00:00','15:00:00'),
                                                                              (41,'2024-02-03','13:00:00','15:00:00'),(45,'2024-01-24','13:00:00','15:00:00'),
                                                                              (47,'2024-01-19','13:00:00','15:00:00'),(49,'2024-02-01','13:00:00','15:00:00'),
-- FIX: dodana 2 reda da termin_id dostigne 100 (potrebno za utrosak_supstance)
                                                                              (2,'2024-03-01','14:00:00','16:00:00'),(4,'2024-03-08','14:00:00','16:00:00');

-- ─────────────────────────────────────────
-- utrosak_supstance
-- ─────────────────────────────────────────
INSERT INTO utrosak_supstance (termin_id, supstanca_id, bolnica_id, kolicina) VALUES
                                                                                  (1,38,1,5.00),(1,6,1,8.00),(2,38,1,5.00),(2,6,1,8.00),
                                                                                  (3,38,1,5.00),(3,6,1,8.00),(4,38,1,5.00),(4,6,1,8.00),
                                                                                  (5,19,2,1.00),(6,19,2,1.00),(7,71,1,25.00),(8,71,1,25.00),
                                                                                  (9,19,2,1.00),(10,19,2,1.00),(11,16,2,2.00),(12,16,2,2.00),
                                                                                  (13,13,1,2.50),(14,13,1,2.50),(15,59,4,8.00),(16,59,4,8.00),
                                                                                  (17,51,7,6.00),(18,52,7,6.00),(19,19,2,1.00),(20,19,2,1.00),
                                                                                  (21,3,1,20.00),(21,42,1,15.00),(22,3,1,20.00),(22,42,1,15.00),
                                                                                  (23,82,6,5.00),(24,82,6,5.00),(25,71,1,25.00),(26,71,1,25.00),
                                                                                  (27,15,3,2.00),(28,15,3,2.00),(29,45,9,12.00),(29,46,9,10.00),
                                                                                  (30,46,9,10.00),(31,17,2,1.00),(32,17,2,1.00),(33,30,1,20.00),
                                                                                  (34,30,1,20.00),(35,19,2,1.00),(35,20,2,0.80),(36,19,2,1.00),
                                                                                  (37,76,7,3.00),(38,76,7,3.00),(39,50,9,4.00),(40,50,9,4.00),
                                                                                  (41,81,3,2.50),(42,81,3,2.50),(43,10,1,8.00),(44,10,1,8.00),
                                                                                  (45,82,6,5.00),(46,82,6,5.00),(47,84,1,10.00),(47,85,1,8.00),
                                                                                  (48,84,1,10.00),(49,13,1,2.00),(50,13,1,2.00),(51,14,1,1.80),
                                                                                  (52,14,1,1.80),(53,73,1,6.00),(54,74,1,3.00),(55,25,1,15.00),
                                                                                  (56,25,1,15.00),(57,27,14,10.00),(58,58,4,8.00),(59,51,7,6.00),
                                                                                  (60,52,7,6.00),(61,55,7,4.00),(62,57,7,6.00),(63,59,4,8.00),
                                                                                  (64,62,10,3.00),(65,2,1,20.00),(66,38,1,12.00),(67,36,1,15.00),
                                                                                  (68,37,1,10.00),(69,8,1,10.00),(70,10,1,8.00),(70,82,6,5.00),
                                                                                  (71,10,1,8.00),(72,79,1,4.00),(73,71,1,30.00),(74,4,1,40.00),
                                                                                  (75,71,1,30.00),(76,71,1,30.00),(77,71,1,30.00),(78,4,1,40.00),
                                                                                  (79,25,1,12.00),(80,25,1,12.00),(81,30,1,30.00),(82,30,1,30.00),
                                                                                  (83,19,2,1.00),(84,20,2,0.80),(85,87,17,5.00),(86,88,1,4.00),
                                                                                  (87,89,1,3.00),(88,90,1,20.00),(89,91,1,0.80),(90,92,17,1.50),
                                                                                  (91,96,1,5.00),(92,97,1,7.00),(93,98,1,8.00),(94,19,2,1.00),
                                                                                  (95,19,2,1.00),(96,16,2,2.00),(97,16,2,2.00),(98,21,2,5.00),
                                                                                  (99,21,2,5.00),(100,79,1,3.50);

-- ─────────────────────────────────────────
-- utrosak_instrumenta
-- ─────────────────────────────────────────
INSERT INTO utrosak_instrumenta (termin_id, instrument_id) VALUES
                                                               (1,1),(1,8),(2,1),(2,8),(3,2),(3,7),(4,2),(4,7),(5,11),(5,14),
                                                               (6,11),(7,12),(7,13),(8,12),(9,11),(9,15),(10,11),(11,1),(11,8),(12,1),
                                                               (13,35),(13,36),(14,35),(15,19),(15,24),(16,19),(17,27),(17,30),(18,27),(19,1),
                                                               (19,9),(20,1),(21,1),(21,8),(22,1),(23,40),(23,44),(24,40),(25,1),(25,8),
                                                               (26,1),(27,1),(27,8),(28,1),(29,1),(29,45),(30,1),(31,50),(31,53),(32,50),
                                                               (33,1),(33,8),(34,1),(35,1),(35,60),(36,1),(37,1),(37,8),(38,1),(39,1);