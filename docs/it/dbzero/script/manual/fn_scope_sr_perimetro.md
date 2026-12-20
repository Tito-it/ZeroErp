## 📘 Documentazione Concettuale – Funzione `script.fn_scope_sr_perimetro`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [acquisti.ordini](/dbzero/acquisti/tabelle/ordini) — gli ordini che il fornitore vede
> * [acquisti.ddt](/dbzero/acquisti/tabelle/ddt) — i DDT che il fornitore vede
>
> Approfondimento funzioni:
>
> * [script.fn_get_identita_sr_perimetro](/dbzero/script/funzioni/fn_get_identita_sr_perimetro) — il perimetro della veste del fornitore, che la policy le passa
> * [script.fn_scope_ba_perimetro](/dbzero/script/funzioni/fn_scope_ba_perimetro) — lo stesso confronto per il cliente, sui conti
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — lo stesso confronto per l'operatore, sull'azienda
>
> Guide:
>
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — le vesti e i loro perimetri
> * [Linee guida SQL — §10 RLS](/linee-guida-sql#10-row-level-security-rls)

---

### 🎯 Scopo Principale

Il confronto delle policy del fornitore: il soggetto della riga è quello della veste che guarda?

È la metà per riga della regola del fornitore. L'altra metà, il perimetro, la calcola
`script.fn_get_identita_sr_perimetro` una volta per istruzione, e la policy la passa qui come primo argomento. Questa
funzione non legge niente: confronta due soggetti, e il pianificatore la incorpora nel piano.

---

### Il soggetto della riga è una sua colonna

Le tabelle del fornitore portano il soggetto in colonna: il fornitore dell'ordine d'acquisto, il mittente del DDT
d'acquisto. La policy passa quella colonna; non c'è un risolutore.

---

### Il risultato non è mai `NULL`

Un perimetro `NULL` (la veste non è del fornitore, o non è utilizzabile) e un soggetto mancante sulla riga rispondono
«no». Per il fornitore `NULL` vuol dire nessuno, al contrario del perimetro dell'operatore, dove vuol dire tutte le
aziende.

---

### Test

* `db/pgtap/script/test-fn-get-identita-sr-perimetro-v1.sql` — il perimetro del fornitore e il confronto, nella veste
  giusta e nelle altre.
* `db/pgtap/rls/test-rls-policies-structure.sql` — la forma delle policy del fornitore.
* `db/pgtap/script/test-policy-funzioni-cost-v1.sql` — fra le funzioni economiche: non legge tabelle.
* `db/pgtap/script/test-scope-ef-perimetro-una-volta-per-istruzione-v1.sql` — il perimetro arriva in sottoquery,
  calcolato una volta per istruzione.

---

### Note di migrazione

* 2026-10-21 — nasce col perimetro delle controparti calcolato una volta per istruzione.
* 2026-12-04 — la veste `CLIENTE` passa al perimetro sui conti: il confronto sul soggetto resta al fornitore.

---

{% include-markdown "signature-core.md" %}
