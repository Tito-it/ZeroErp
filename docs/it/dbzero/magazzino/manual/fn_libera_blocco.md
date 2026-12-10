## 📘 Documentazione Concettuale – Funzione `magazzino.fn_libera_blocco`

> **Ultimo aggiornamento**: 10 dicembre 2026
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
> * [magazzino.fn_consuma_blocchi](/dbzero/magazzino/funzioni/fn_consuma_blocchi) — l'altro modo di chiuderlo

---

### 🎯 Scopo Principale

**Libera un blocco manuale**: porta l'attesa a `CHIUSA`, con la data di chiusura, e scrive chi l'ha
liberata, quando e perché. È la rinuncia a una riserva: l'altro modo di chiudere un blocco è
l'uscita verso il suo beneficiario, che lo consuma
([fn_consuma_blocchi](/dbzero/magazzino/funzioni/fn_consuma_blocchi)).

È il verbo dell'applicazione: la prima cosa che fa è chiedere il permesso *Blocca merce*
(`blocca_merce`), lo stesso dell'apertura.

---

### Solo i blocchi manuali, nel perimetro

Il verbo gira con i permessi del proprietario e cerca il blocco con due condizioni: che sia un
blocco **manuale** (un'attesa senza sorgente) e che il suo magazzino sia nel **perimetro** di chi
agisce. Se una delle due manca, la risposta è la stessa del blocco che non esiste
(`E_MAG_BLOCCO_NON_TROVATO`): chi è fuori perimetro non scopre che il blocco c'è.

Il blocco si legge con il lucchetto della riga: due liberazioni insieme non si sovrappongono, e la
seconda trova il blocco già chiuso (`E_MAG_BLOCCO_GIA_CHIUSO`). Lo stesso fra una liberazione e una
bolla che lo consuma: passa chi arriva primo, e l'altro trova il blocco chiuso.

---

### Si chiude, non si cancella

La liberazione cambia lo stato e aggiunge a `meta` `liberato_da`, `liberato_il` e
`nota_liberazione` (vuota se la nota è vuota o di soli spazi), accanto all'`aperto_da` scritto
all'apertura. La riga resta: la storia di chi ha promesso che cosa a chi non si perde.

`meta` distingue i due modi di chiudere: un blocco **liberato** porta `liberato_da`, uno **consumato**
porta il movimento che l'ha preso (`consumato_da_movimento_id`, `consumo_qta`).

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non ha l'azione `blocca_merce`;
* `E_MAG_CHIAMATA_NON_VALIDA` — il blocco manca o non è un identificativo valido;
* `E_MAG_BLOCCO_NON_TROVATO` — il blocco non esiste, è fuori perimetro o non è un blocco manuale;
* `E_MAG_BLOCCO_GIA_CHIUSO` — il blocco è già stato liberato, o l'ha consumato un'uscita.

---

### Test

* `db/pgtap/magazzino/test-blocco-manuale-e-porta-lotto3-v1.sql` — la chiusura con data e nota,
  la seconda liberazione, il blocco che non c'è, l'app che esegue il verbo;
* `db/pgtap/magazzino/test-blocco-beneficiario-v1.sql` — il blocco già consumato non si libera;
* `db/pgtap/magazzino/test-vw-disponibilita-v1.sql` — un blocco liberato non conta più.

---

### Note di migrazione

* 2026-09-28 — nasce con `brief-db-magazzino-lotto-3-scarico-da-ddt`, insieme a
  `fn_apri_blocco`.
* 2026-12-10 — `brief-db-revisione-magazzino`: un blocco si chiude anche uscendo, e qui si trova già chiuso.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
