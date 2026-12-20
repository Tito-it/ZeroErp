## 📘 Documentazione Concettuale – Funzione `script.fn_check_riga_magazzino`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — `gestito_a_magazzino`, `requires_lotto`, `requires_serial`
> * [magazzino.magazzini](/dbzero/magazzino/tabelle/magazzini) — `usa_ubicazioni`, il ritiro, l'azienda
> * [magazzino.lotti](/dbzero/magazzino/tabelle/lotti) — la partita, dell'articolo e dell'azienda
> * [magazzino.assets](/dbzero/magazzino/tabelle/assets) — il pezzo col seriale
> * [magazzino.ubicazioni](/dbzero/magazzino/tabelle/ubicazioni) — il posto nel magazzino
>
> Approfondimento funzioni:
>
> * [magazzino.fn_scrivi_movimento](/dbzero/magazzino/funzioni/fn_scrivi_movimento) — la primitiva: ne solleva il primo motivo
> * [magazzino.fn_inventario_piano](/dbzero/magazzino/funzioni/fn_inventario_piano) — la mostra come esito `NON_POSTABILE`
> * [script.fn_check_disponibilita_uscita](/dbzero/script/funzioni/fn_check_disponibilita_uscita) — la disponibilità, che qui non si guarda
> * [script.trgfn_guard_riferimento_stesso_emittente](/dbzero/script/funzioni/trgfn_guard_riferimento_stesso_emittente) — la stessa regola dell'azienda, sulle tabelle
>
> Guide:
>
> * [Gestione del magazzino](/guide/gestione-magazzino) — il registro e i suoi documenti
> * [Linee guida SQL](/linee-guida-sql) — la madre chiama la check (§12.5.2)

---

### 🎯 Scopo Principale

Dice se una riga (magazzino, articolo e, se ci sono, lotto, seriale e ubicazione) si può scrivere a registro:
risponde l'elenco ordinato dei motivi per cui no, vuoto se sì. Non scrive e non solleva.

---

### ⭐ Una sede sola per gli errori che si correggono sulla riga

Sono i passi 5-8 della primitiva del registro, più il ritiro del magazzino. Stanno qui e non dentro la primitiva
perché sono errori che una persona corregge sulla riga: marcare l'articolo, indicare il lotto, scegliere
l'ubicazione. Se li facesse solo la primitiva, il piano dell'inventario mostrerebbe come «da postare» righe che il
posting rifiuterà, e i pulsanti dei documenti si accenderebbero su righe che il registro non prende.

Così la leggono, con la stessa frase:

* la primitiva `magazzino.fn_scrivi_movimento`, che solleva il primo motivo;
* il piano e il posting dell'inventario, e l'apertura di un blocco;
* le check dei documenti che muovono merce: bolla, reso, documento interno.

---

### I motivi, nell'ordine dei passi

| Passo | Regola | Codici · `campo` |
| --- | --- | --- |
| 0 | il magazzino non è **ritirato** alla data operativa; se lo è, ci si ferma | `E_MAG_MAGAZZINO_RITIRATO` · `magazzino_id` |
| 5 | l'articolo è attivo e **gestito a magazzino**; se no, ci si ferma: il resto seguirebbe da un dato che non c'è | `E_MAG_ARTICOLO_NON_GESTITO` · `articolo_id` |
| 6 | **decide l'articolo**: se si movimenta per lotti il lotto è obbligatorio, altrimenti vietato; se c'è, è dell'articolo, attivo, e dell'azienda del magazzino | `E_MAG_LOTTO_OBBLIGATORIO` · `E_MAG_LOTTO_NON_AMMESSO` · `E_MAG_LOTTO_DI_ALTRO_ARTICOLO` · `E_MAG_LOTTO_DI_ALTRO_EMITTENTE` · `lotto_id` |
| 7 | **decide l'articolo**: lo stesso per il seriale | `E_MAG_SERIALE_OBBLIGATORIO` · `E_MAG_SERIALE_NON_AMMESSO` · `E_MAG_ASSET_DI_ALTRO_ARTICOLO` · `E_MAG_ASSET_DI_ALTRO_EMITTENTE` · `asset_id` |
| 8 | **decide il magazzino**: se usa le ubicazioni l'ubicazione è obbligatoria, altrimenti vietata; se c'è, è del magazzino, attiva e non ritirata | `E_MAG_UBICAZIONE_OBBLIGATORIA` · `E_MAG_UBICAZIONE_NON_AMMESSA` · `E_MAG_UBICAZIONE_DI_ALTRO_MAGAZZINO` · `E_MAG_UBICAZIONE_RITIRATA` · `ubicazione_id` |

Ogni motivo porta `campo` nel dettaglio: il frontend accende il campo giusto. Le chiavi i18n sono
`magazzino.riga.blocco.*`.

---

### ⚠️ Che cosa si vede dipende da chi chiede

La funzione legge coi diritti di chi la chiama. Il lotto o il seriale di un'altra azienda si vedono solo da chi
legge da proprietario (i verbi che scrivono), e lì rispondono «di un altro emittente». Sotto la sicurezza per riga
non si vedono, e la funzione risponde «di un altro articolo», senza dire che esistono.

Un magazzino che non si vede non decide niente, né sul ritiro né sull'ubicazione: a fermarlo è il passo 4 della
primitiva (il magazzino esiste ed è attivo), che qui non si guarda. Non si guarda neppure la disponibilità.

---

### Codici errore

* `E_MAG_CHIAMATA_NON_VALIDA` — magazzino o articolo mancanti, o un id passato non positivo: forme che nessuna
  interfaccia produce.

---

### Test

* `db/pgtap/magazzino/test-fn-scrivi-movimento-controlli-v1.sql` — i passi 5-8 dalla primitiva.
* `db/pgtap/magazzino/test-fn-posta-inventario-v1.sql` — l'esito `NON_POSTABILE` del piano.
* `db/pgtap/magazzino/test-ritiro-magazzini-ubicazioni-v1.sql` — magazzino e ubicazione ritirati.
* `db/pgtap/magazzino/test-lotto-dell-azienda-v1.sql` — lotto e seriale di un'altra azienda.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — chi la chiama solleva il primo motivo.

---

### Note di migrazione

* 2026-09-18 — nasce col motore del magazzino, per dare al piano dell'inventario gli stessi motivi della primitiva.
* 2026-11-22 — lotto e seriale devono essere dell'azienda del magazzino.
* 2026-12-10 — il magazzino e l'ubicazione ritirati diventano motivi della riga.

---

{% include-markdown "signature-core.md" %}
