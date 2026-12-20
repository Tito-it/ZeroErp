## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.tipi_ruoli](/dbzero/config/tabelle/tipi_ruoli) — il flag `privato_ammesso`
> * [config.tipi_ruoli_nature_ammesse](/dbzero/config/tabelle/tipi_ruoli_nature_ammesse) — la matrice per macro-tipologia
> * [config.tipi_soggetto_dettaglio](/dbzero/config/tabelle/tipi_soggetto_dettaglio) — le nature di dettaglio, una riga ciascuna
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_nature_ammesse_per_ruolo](/dbzero/anagrafiche/funzioni/fn_nature_ammesse_per_ruolo) — la matrice, che questa funzione chiede e non rilegge
> * [anagrafiche.fn_natura_e_privato](/dbzero/anagrafiche/funzioni/fn_natura_e_privato) — chi è un privato
> * [anagrafiche.trgfn_soggetti_ruoli_guard_natura_ammessa](/dbzero/anagrafiche/funzioni/trgfn_soggetti_ruoli_guard_natura_ammessa) · [anagrafiche.fn_check_cambio_natura_soggetto](/dbzero/anagrafiche/funzioni/fn_check_cambio_natura_soggetto) · [anagrafiche.fn_registra_iscrizione](/dbzero/anagrafiche/funzioni/fn_registra_iscrizione) — chi la chiede
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici#la-compatibilita-natura-ruolo) — la compatibilità natura ↔ ruolo

---

### 🎯 Scopo Principale

`anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo` dice quali **nature di dettaglio** (privato, ditta
individuale, società di capitali, …) un tipo di ruolo ammette in un dato giorno. È la sede unica della regola
«natura ↔ ruolo»: la chiede chi fa nascere un ruolo, chi cambia la natura di un soggetto che ha già dei ruoli e
chi propone le nature prima che il ruolo esista. Tutti ricevono la stessa risposta.

---

### Due regole, composte in un posto

La regola ha due sedi, ognuna per la sua cosa:

* **la macro-tipologia**, dalla matrice `config.tipi_ruoli_nature_ammesse`, che la funzione chiede ad
  `anagrafiche.fn_nature_ammesse_per_ruolo` senza rileggerla;
* **il privato**, dal flag `config.tipi_ruoli.privato_ammesso`. Un ruolo che non lo ammette non si dà a una
  natura di privato (`anagrafiche.fn_natura_e_privato`). Si dà invece alla ditta individuale, che è una persona
  fisica con la partita IVA. Oggi il flag è spento solo per il reseller.

Una natura di dettaglio è ammessa se la sua macro-tipologia è ammessa **e** se non è un privato oppure il ruolo
ammette il privato.

---

### Un elenco, non un sì o un no

Rende una riga per ogni natura di dettaglio, con la sua macro-tipologia e due colonne:

* **`ammessa`**: la natura passa tutte e due le regole;
* **`vincolato`**: il ruolo pone un vincolo, perché ha almeno una riga di matrice (anche spenta o scaduta) oppure
  perché non ammette il privato. È uguale su tutte le righe.

Chi propone le nature prende quelle con `ammessa`. Chi giudica un soggetto senza natura guarda `vincolato`: un
soggetto senza natura non può avere un ruolo vincolato.

Il tipo di ruolo vuoto, o inesistente, è libero come per la matrice: il flag vale `true`, e ogni natura è
ammessa. Il giorno lo passa il chiamante; tutti i lettori passano il giorno operativo.

---

### Chi la legge

* il guard dei ruoli (`anagrafiche.trgfn_soggetti_ruoli_guard_natura_ammessa`), quando il ruolo nasce, da
  qualunque strada;
* la regola del cambio di natura (`anagrafiche.fn_check_cambio_natura_soggetto`), per ogni ruolo del soggetto:
  la ditta individuale che è reseller non diventa privato (`E_CAMBIO_NATURA_RUOLI_NON_AMMESSI`);
* la domanda d'iscrizione (`anagrafiche.fn_registra_iscrizione`), per la natura dichiarata e il ruolo cliente;
* il backend, per le nature che il modulo della nascita del ruolo propone.

---

### ⚠️ La configurazione vale alla scrittura

Un flag spento dopo, o una riga della matrice che si spegne, non tocca i ruoli che esistono: vale quando un ruolo
nasce e quando la natura cambia. Quando il flag del reseller si è spento, la migrazione ha controllato che nessun
reseller fosse già nato su un privato. Se ne avesse trovato uno, si sarebbe fermata con l'elenco.

---

### Test

* `db/pgtap/anagrafiche/test-reseller-non-privato-v1.sql` — la colonna e il seed; la forma della funzione; su un
  ruolo costruito, il flag acceso e spento, con e senza matrice; il ruolo vuoto; la nascita del reseller su un
  privato rifiutata da ogni strada e quella sulla ditta individuale ammessa; il cambio della ditta reseller a
  privato rifiutato, anche nelle nature proponibili; i tre lettori e le due funzioni che compone.
* `db/pgtap/anagrafiche/test-nature-ammesse-per-ruolo-v1.sql` (9) — la matrice la chiede solo questa funzione.

---

### Note di migrazione

* 2026-12-20 — nasce (`20261219-67`), quando il privato smette di poter essere reseller. Prende il posto di
  `anagrafiche.fn_nature_ammesse_per_ruolo` nei suoi lettori, che rileggevano la sola macro-tipologia.

---

{% include-markdown "signature-core.md" %}
