## 📘 Documentazione Concettuale – Funzione `magazzino.fn_apri_blocco`

> **Ultimo aggiornamento**: 6 dicembre 2026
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
> * [magazzino.fn_libera_blocco](/dbzero/magazzino/funzioni/fn_libera_blocco) — l'unico modo di chiuderlo
> * [script.fn_check_disponibilita_uscita](/dbzero/script/funzioni/fn_check_disponibilita_uscita) — il controllo che il blocco ferma
> * [script.fn_check_riga_magazzino](/dbzero/script/funzioni/fn_check_riga_magazzino) — la posizione, giudicata come per un movimento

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

### Il magazzino e la posizione

Il verbo gira con i permessi del proprietario, quindi rimette a mano il perimetro: il magazzino
deve esistere, essere attivo ed essere nel perimetro di chi agisce
(`E_MAG_MAGAZZINO_NON_VALIDO` altrimenti).

Lotto, seriale e ubicazione li giudica
[fn_check_riga_magazzino](/dbzero/script/funzioni/fn_check_riga_magazzino), la stessa regola dei
movimenti: obbligatori dove l'articolo o il magazzino li pretendono, vietati dove non servono,
dell'articolo, del magazzino e della sua azienda. Il primo motivo di rifiuto è l'errore.

---

### Che cosa il blocco non fa

* **Non guarda la disponibilità**: si può bloccare più merce di quella che c'è. La vista della
  disponibilità mostra allora un disponibile negativo.
* **Non si consuma uscendo**: il blocco resta aperto finché qualcuno non lo libera con
  [fn_libera_blocco](/dbzero/magazzino/funzioni/fn_libera_blocco).
* **Conta per articolo**: il controllo di disponibilità somma i blocchi per magazzino e articolo,
  qualunque lotto, seriale o ubicazione portino.

---

### ⚠️ Che cosa oggi non copre

* **Il blocco ferma anche il suo beneficiario.** Il controllo di disponibilità non legge il
  soggetto: ogni blocco manuale conta come blocco di altri, anche per la bolla verso il soggetto per
  cui è stato aperto. È deciso che il blocco non fermi l'uscita verso il suo soggetto, e che
  quell'uscita lo consumi.
* **La grana fine è decorativa.** Il verbo accetta e valida lotto, seriale e ubicazione, ma il
  blocco ferma solo alla grana dell'articolo: un blocco sul seriale S non impedisce che S esca. È
  deciso che il blocco valga solo per articolo: il verbo rifiuterà lotto, seriale e ubicazione.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non ha l'azione `blocca_merce`;
* `E_MAG_CHIAMATA_NON_VALIDA` — manca il magazzino o l'articolo, o la quantità non è positiva;
* `E_MAG_MAGAZZINO_NON_VALIDO` — il magazzino non esiste, è spento o è fuori perimetro;
* il primo motivo di [fn_check_riga_magazzino](/dbzero/script/funzioni/fn_check_riga_magazzino)
  (`E_MAG_LOTTO_OBBLIGATORIO`, `E_MAG_UBICAZIONE_DI_ALTRO_MAGAZZINO`, …);
* `E_CONFIG_MANCANTE` — la causale `SCARICO_VEN` manca o è spenta.

---

### Test

* `db/pgtap/magazzino/test-blocco-manuale-e-porta-lotto3-v1.sql` — l'attesa aperta con la
  quantità firmata, il permesso, l'app che esegue il verbo;
* `db/pgtap/magazzino/test-vw-disponibilita-v1.sql` e
  `db/pgtap/magazzino/test-fn-scrivi-movimento-disponibilita-v1.sql` — il blocco nella
  disponibilità e nel controllo di uscita.

---

### Note di migrazione

* 2026-09-28 — nasce con `brief-db-magazzino-lotto-3-scarico-da-ddt`: il blocco manuale diventa
  un atto con un verbo, e l'app perde la scrittura diretta sugli attesi.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
