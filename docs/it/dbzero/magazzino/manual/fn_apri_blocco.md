## 📘 Documentazione Concettuale – Funzione `magazzino.fn_apri_blocco`

> **Ultimo aggiornamento**: 10 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.movimenti_attesi](/dbzero/magazzino/tabelle/movimenti_attesi) — dove nasce il blocco
> * [magazzino.causali](/dbzero/magazzino/tabelle/causali) — la causale fissa del blocco
>
> Approfondimento viste:
>
> * [magazzino.vw_disponibilita](/dbzero/magazzino/views/vw_disponibilita) — dove il blocco si vede
>
> Approfondimento funzioni:
>
> * [magazzino.fn_libera_blocco](/dbzero/magazzino/funzioni/fn_libera_blocco) — lo chiude chi rinuncia alla riserva
> * [magazzino.fn_consuma_blocchi](/dbzero/magazzino/funzioni/fn_consuma_blocchi) — lo chiude l'uscita verso il suo beneficiario
> * [script.fn_check_disponibilita_uscita](/dbzero/script/funzioni/fn_check_disponibilita_uscita) — il controllo che il blocco ferma
> * [script.fn_check_riga_magazzino](/dbzero/script/funzioni/fn_check_riga_magazzino) — se l'articolo si tiene a magazzino

---

### 🎯 Scopo Principale

**Apre un blocco manuale**: riserva una quantità di un articolo in un magazzino per qualcuno o per
un motivo, senza un documento dietro. Ritorna l'id dell'attesa aperta.

È il verbo dell'applicazione: la prima cosa che fa è chiedere il permesso *Blocca merce*
(`blocca_merce`), poi scrive un'attesa in [movimenti_attesi](/dbzero/magazzino/tabelle/movimenti_attesi).

---

### La quantità si passa positiva, il blocco la scrive negativa

Chi chiama dice **quanti pezzi** bloccare, con un numero maggiore di zero. Il verbo scrive
un'attesa in uscita: quantità negativa, causale fissa `SCARICO_VEN`, stato `APERTA`, nessuna
sorgente. Se la causale manca o è spenta, il blocco non nasce (`E_CONFIG_MANCANTE`).

Il blocco dice **per chi** con il soggetto (`p_soggetto_ruolo_id`) o **perché** con la nota: almeno
uno dei due serve, e lo pretende il vincolo della tabella (`chk_mag_movimenti_attesi_per_chi`). Chi
lo apre resta scritto in `meta` (`aperto_da`).

---

### Il magazzino e l'articolo, niente di più fine

Il verbo gira con i permessi del proprietario, quindi rimette a mano il perimetro: il magazzino
deve esistere, essere attivo ed essere nel perimetro di chi agisce
(`E_MAG_MAGAZZINO_NON_VALIDO` altrimenti), e non essere ritirato (`E_MAG_MAGAZZINO_RITIRATO`): da un
posto vuoto non c'è niente da riservare.

Dell'articolo chiede solo che si tenga a magazzino, con la stessa check dei movimenti
([fn_check_riga_magazzino](/dbzero/script/funzioni/fn_check_riga_magazzino)). Un articolo per lotti o
per seriali si blocca **senza** dire quale.

⛔ **Lotto, seriale e ubicazione si rifiutano** (`E_MAG_BLOCCO_SOLO_ARTICOLO`). Un blocco riserva una
quantità dell'articolo nel magazzino, perché è a quella grana che il controllo di uscita lo conta:
uno scaffale scritto sul blocco prometterebbe una riserva che nessuno fa rispettare. Chi vuole
ricordarlo lo scrive nella nota.

---

### Chi ferma e chi no

* **Intestato a un soggetto**: ferma le uscite verso tutti gli altri, e non quelle verso di lui. La
  bolla per quel soggetto passa e **consuma** il blocco. Conta il soggetto **nel suo ruolo**: un
  blocco per Rossi fornitore ferma la bolla per Rossi cliente.
* **Con la sola nota**: non è di nessuno, quindi ferma **tutti**, e nessuna uscita lo consuma. Si
  chiude solo a mano.

Un blocco **non guarda la disponibilità**: si può bloccare più merce di quella che c'è, e la vista
della disponibilità mostra allora un disponibile negativo.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non ha l'azione `blocca_merce`;
* `E_MAG_CHIAMATA_NON_VALIDA` — manca il magazzino o l'articolo, o la quantità non è positiva;
* `E_MAG_MAGAZZINO_NON_VALIDO` — il magazzino non esiste, è spento o è fuori perimetro;
* `E_MAG_MAGAZZINO_RITIRATO` — il magazzino è ritirato;
* `E_MAG_BLOCCO_SOLO_ARTICOLO` — è stato passato un lotto, un seriale o un'ubicazione;
* `E_MAG_ARTICOLO_NON_GESTITO` — l'articolo non si tiene a magazzino;
* `E_CONFIG_MANCANTE` — la causale `SCARICO_VEN` manca o è spenta.

---

### Test

* `db/pgtap/magazzino/test-blocco-manuale-e-porta-lotto3-v1.sql` — l'attesa aperta con la
  quantità firmata, il permesso, l'app che esegue il verbo;
* `db/pgtap/magazzino/test-blocco-beneficiario-v1.sql` — il lotto rifiutato, l'articolo per lotti
  bloccato senza lotto, chi il blocco ferma e chi no;
* `db/pgtap/magazzino/test-vw-disponibilita-v1.sql` e
  `db/pgtap/magazzino/test-fn-scrivi-movimento-disponibilita-v1.sql` — il blocco nella
  disponibilità e nel controllo di uscita.

---

### Note di migrazione

* 2026-09-28 — nasce con `brief-db-magazzino-lotto-3-scarico-da-ddt`: il blocco manuale diventa
  un atto con un verbo, e l'app perde la scrittura diretta sugli attesi.
* 2026-12-10 — `brief-db-revisione-magazzino`: il blocco vale solo per articolo, ed è del suo beneficiario.
* 2026-12-10 — `brief-db-revisione-magazzino`: un magazzino ritirato non si blocca.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
