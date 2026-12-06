## 📘 Documentazione Concettuale – Funzione `magazzino.fn_libera_blocco`

> **Ultimo aggiornamento**: 6 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.movimenti_attesi](/dbzero/magazzino/tabelle/movimenti_attesi) — dove il blocco si chiude
>
> Approfondimento viste:
>
> * [magazzino.vw_disponibilita](/dbzero/magazzino/views/vw_disponibilita) — un blocco liberato non conta più
>
> Approfondimento funzioni:
>
> * [magazzino.fn_apri_blocco](/dbzero/magazzino/funzioni/fn_apri_blocco) — il verbo che lo apre

---

### 🎯 Scopo Principale

**Libera un blocco manuale**: porta l'attesa a `CHIUSA`, con la data di chiusura, e scrive chi l'ha
liberata, quando e perché. È l'unico modo di chiudere un'attesa.

È il verbo dell'applicazione: la prima cosa che fa è chiedere il permesso *Blocca merce*
(`blocca_merce`), lo stesso dell'apertura.

---

### Solo i blocchi manuali, nel perimetro

Il verbo gira con i permessi del proprietario e cerca il blocco con due condizioni: che sia un
blocco **manuale** (un'attesa senza sorgente) e che il suo magazzino sia nel **perimetro** di chi
agisce. Se una delle due manca, la risposta è la stessa del blocco che non esiste
(`E_MAG_BLOCCO_NON_TROVATO`): chi è fuori perimetro non scopre che il blocco c'è.

Il blocco si legge con il lucchetto della riga: due liberazioni insieme non si sovrappongono, e la
seconda trova il blocco già chiuso (`E_MAG_BLOCCO_GIA_CHIUSO`).

---

### Si chiude, non si cancella

La liberazione cambia lo stato e aggiunge a `meta` `liberato_da`, `liberato_il` e
`nota_liberazione` (vuota se la nota è vuota o di soli spazi), accanto all'`aperto_da` scritto
all'apertura. La riga resta: la storia di chi ha promesso che cosa a chi non si perde.

Nient'altro chiude un blocco: l'uscita della merce non lo consuma, e un blocco resta aperto finché
qualcuno non lo libera.

---

### ⚠️ Che cosa oggi non copre

* **L'uscita non consuma il blocco.** Quando la merce esce verso il soggetto per cui era bloccata,
  il blocco resta aperto e continua a contare finché non lo si libera con questo verbo. È deciso
  che l'uscita verso il soggetto del blocco lo consumi.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non ha l'azione `blocca_merce`;
* `E_MAG_CHIAMATA_NON_VALIDA` — il blocco manca o non è un identificativo valido;
* `E_MAG_BLOCCO_NON_TROVATO` — il blocco non esiste, è fuori perimetro o non è un blocco manuale;
* `E_MAG_BLOCCO_GIA_CHIUSO` — il blocco è già stato liberato.

---

### Test

* `db/pgtap/magazzino/test-blocco-manuale-e-porta-lotto3-v1.sql` — la chiusura con data e nota,
  la seconda liberazione, il blocco che non c'è, l'app che esegue il verbo;
* `db/pgtap/magazzino/test-vw-disponibilita-v1.sql` — un blocco liberato non conta più.

---

### Note di migrazione

* 2026-09-28 — nasce con `brief-db-magazzino-lotto-3-scarico-da-ddt`, insieme a
  `fn_apri_blocco`.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
