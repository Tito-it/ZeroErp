## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_famiglie_documento_guard_struttura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — la tabella su cui è montato
>
> Approfondimento funzioni:
>
> * [script.fn_check_famiglia_documento_struttura_modificabile](/dbzero/script/funzioni/fn_check_famiglia_documento_struttura_modificabile) — la regola, che questo guard chiama
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — solleva il primo motivo
> * [vendite.trgfn_famiglie_documento_guard_riferimenti](/dbzero/vendite/funzioni/trgfn_famiglie_documento_guard_riferimenti) — il guard che parla subito dopo

---

### 🎯 Scopo Principale

Impedisce di cambiare la colonna del numero, quella del billing account e quella della serie su una famiglia di documento che ha già dei
registri.

La regola non è scritta qui: la dà `script.fn_check_famiglia_documento_struttura_modificabile`, la stessa che la maschera legge
per tenere quei campi in sola lettura. Il rifiuto e la maschera non possono divergere.

---

### ⛔ Perché quelle tre colonne non si toccano

Non descrivono la famiglia, la fanno funzionare. Il caso peggiore è la colonna della serie portata a vuoto: i registri che una
serie ce l'hanno restano con un contatore che il documento non sa più distinguere, e nessun vincolo se ne accorge.

Basta un registro, anche spento, e non serve un documento numerato: il registro appena nato ha già copiato dentro di sé la forma
della famiglia, e uno spento si riaccende con la forma che aveva.

La tabella dei documenti non è fra queste colonne perché non è della famiglia: è quella della sorgente.

---

### ⭐ Prima l'immutabilità, poi la validità del valore nuovo

Il trigger contiene nel nome la parola «chiave», e non è un dettaglio estetico: i trigger dello stesso momento scattano in ordine
alfabetico, e così questo viene prima del guard dei riferimenti.

Al contrario, chi cambia una colonna su una famiglia con registri si sentirebbe dire «quella colonna non esiste»: vero, ma non è il
punto. Correggerebbe il nome per andare a sbattere un attimo dopo contro il muro vero. Se una cosa non si può cambiare, non ha senso
dire se il valore nuovo era buono.

---

### Il campo da accendere è il primo che è cambiato davvero

Il rifiuto porta nel contesto il nome della prima delle tre colonne il cui valore è cambiato, non un nome fisso: mandare
l'operatore a correggere un campo che non ha toccato è peggio che non dirgli niente.

---

### ⭐ Riscrivere lo stesso valore non è un cambio

Il seed riscrive queste colonne a ogni migrazione con gli stessi valori, e il trigger scatta comunque perché l'istruzione le nomina.
Senza il confronto fra vecchio e nuovo ogni migrazione fallirebbe.

---

### ⛔ Il codice interno non si presidia qui

Lo ferma il blocco automatico di colonna, col suo messaggio. Metterlo anche qui darebbe due rifiuti diversi per la stessa colonna, a
seconda di quale trigger scatta per primo.

Il guard lavora solo sulle modifiche: una famiglia che nasce non ha registri, e non c'è niente da proteggere.

---

### Codici errore

* `E_FAMIGLIA_DOCUMENTO_CHIAVE_IMMUTABILE` — la famiglia ha già dei registri.

---

### Test

* `db/pgtap/vendite/test-famiglie-documento-crud-v1.sql` — la struttura bloccata, e la frase che arriva da questo guard e non da
  quello dei riferimenti: un cambio di nome del trigger lo fa diventare rosso.

---

### Note di migrazione

* 2026-10-20 — schema e tabella escono dalla famiglia, e dalle colonne protette: la tabella è quella della sorgente.
* 2026-09-01 — nasce con l'amministrazione delle famiglie.

---

{% include-markdown "signature-core.md" %}
