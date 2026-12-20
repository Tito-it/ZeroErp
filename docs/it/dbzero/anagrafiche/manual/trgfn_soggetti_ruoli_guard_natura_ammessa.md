## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_soggetti_ruoli_guard_natura_ammessa`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — la tabella su cui è montato
> * [config.tipi_ruoli_nature_ammesse](/dbzero/config/tabelle/tipi_ruoli_nature_ammesse) — la matrice dei tipi di ruolo per macro-tipologia
> * [config.tipi_ruoli](/dbzero/config/tabelle/tipi_ruoli) — il flag `privato_ammesso`
> * [config.tipi_soggetto_dettaglio](/dbzero/config/tabelle/tipi_soggetto_dettaglio) — da cui si risale alla macro-tipologia del soggetto
> * [config.tipi_soggetto](/dbzero/config/tabelle/tipi_soggetto) — le macro-tipologie
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo](/dbzero/anagrafiche/funzioni/fn_nature_dettaglio_ammesse_per_ruolo) — la regola letta in un posto solo, da cui il guard prende la risposta
> * [anagrafiche.fn_check_cambio_natura_soggetto](/dbzero/anagrafiche/funzioni/fn_check_cambio_natura_soggetto) — la stessa regola, quando la natura del soggetto cambia
> * [anagrafiche.trgfn_indirizzi_guard_tipo_ruolo_tipi_indirizzo](/dbzero/anagrafiche/funzioni/trgfn_indirizzi_guard_tipo_ruolo_tipi_indirizzo) — lo stesso schema «matrice assente, nessun vincolo» per gli indirizzi del ruolo

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_soggetti_ruoli_guard_natura_ammessa` rifiuta un ruolo che la natura del soggetto non
ammette: un ruolo che vale solo per le persone giuridiche non si dà a un privato, quello della risorsa umana
non si dà a una società, il reseller non si dà a un privato (la ditta individuale sì).

---

### La matrice e il privato

La regola ha due sedi: la matrice `config.tipi_ruoli_nature_ammesse` lega i tipi di ruolo alle
**macro-tipologie** (persona fisica, persona giuridica, ente); il flag `config.tipi_ruoli.privato_ammesso` dice
se il ruolo si dà a un privato. Le compone `anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo`, una riga per
natura di dettaglio: il guard le chiede la riga della natura del soggetto, e non legge né la matrice né il
flag da sé. La stessa funzione la leggono la regola del cambio di natura, la domanda d'iscrizione e il
backend.

* **Un tipo di ruolo senza righe nella matrice è libero**: lo può avere qualunque soggetto, anche senza
  natura.
* **Un tipo di ruolo con righe nella matrice** ammette solo le macro-tipologie che hanno una riga attiva e
  valida nel giorno operativo. Basta una riga qualunque, anche spenta o scaduta, perché il tipo non sia più
  libero: un tipo le cui righe sono tutte spente non lo ammette più nessuno.
* **Un tipo di ruolo che non ammette il privato** è vincolato anche senza righe di matrice: ammette ogni
  natura tranne il privato.
* **Un soggetto senza natura** non può avere un ruolo vincolato: non c'è niente da confrontare.

---

### Quando scatta

Prima della nascita del ruolo (`BEFORE INSERT`). Il tipo del ruolo non si cambia
(`E_SOGGETTO_RUOLO_TIPO_IMMUTABILE`) e il soggetto nemmeno (`E_SOGGETTO_RUOLO_SOGGETTO_IMMUTABILE`), quindi
non c'è un'altra strada dalla parte del ruolo.

Dalla parte del soggetto, il cambio di natura lo giudica `anagrafiche.fn_check_cambio_natura_soggetto`, con
la stessa funzione e per ogni ruolo del soggetto (`E_CAMBIO_NATURA_RUOLI_NON_AMMESSI`): la ditta individuale
che è reseller non diventa privato. Il guard non ha bisogno di rigirare.

---

### ⚠️ Che cosa oggi non copre

* **La natura vuota come passaggio.** Un soggetto portato a nessuna natura e poi a una natura di un'altra
  macro-tipologia tiene i suoi ruoli senza che nessuno li ricontrolli: il guard scatta solo quando si scrive
  il ruolo.
* **Una riga della matrice che si spegne o scade**, o il flag del privato che si spegne, non tocca i ruoli
  che già ci sono: vale per i ruoli che nascono dopo, e per i cambi di natura.

---

### Codici errore

* `E_RUOLO_NATURA_NON_AMMESSA` — la natura del soggetto non è ammessa dal tipo di ruolo: la macro-tipologia
  non è nella matrice, o il soggetto è un privato e il ruolo non lo ammette (campo `tipo_ruolo_id`; nella frase
  il ruolo e la natura di dettaglio).
* `E_RUOLO_NATURA_TIPO_DET_NULL` — il tipo di ruolo è vincolato e il soggetto non ha natura (campo
  `tipo_soggetto_dettaglio_id`).

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-ruoli-guard-natura-ammessa.sql` — persona giuridica ammessa e persona
  fisica rifiutata per il gestore, il contrario per la risorsa umana, persona fisica ed ente ammessi per il
  cliente, il soggetto senza natura rifiutato.
* `db/pgtap/anagrafiche/test-nature-ammesse-per-ruolo-v1.sql` (8-12) — il guard chiede alla funzione e non
  legge la matrice; col ruolo vincolato dalla sola riga spenta rifiuta, senza righe passa.
* `db/pgtap/anagrafiche/test-reseller-non-privato-v1.sql` (9-13) — il reseller su un privato rifiutato da ogni
  strada (l'`INSERT` diretto, la madre, `script.fn_get_or_create_soggetto_ruolo`), con la natura di dettaglio
  nella frase; sulla ditta individuale ammesso.

---

### Note di migrazione

* 2026-12-20 — il guard chiede `anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo` (`20261219-68`): entra il
  privato, e la frase dice la natura di dettaglio invece della macro-tipologia.

---

{% include-markdown "signature-core.md" %}
