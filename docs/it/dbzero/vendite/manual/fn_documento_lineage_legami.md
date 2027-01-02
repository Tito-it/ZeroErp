## 📘 Documentazione Concettuale – Funzione `vendite.fn_documento_lineage_legami`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [vendite.fn_documento_lineage](/dbzero/vendite/funzioni/fn_documento_lineage) — il pannello «Passaggi», che mostra l'arco ritirato come storia
> * [vendite.fn_documento_lineage_sintesi](/dbzero/vendite/funzioni/fn_documento_lineage_sintesi) — la sintesi delle liste e della barra, che lo scarta
> * [vendite.fn_documento_lineage_nodi](/dbzero/vendite/funzioni/fn_documento_lineage_nodi) — la gemella: i nodi danno lo stato, questa il legame
> * [vendite.fn_documento_lineage_archi](/dbzero/vendite/funzioni/fn_documento_lineage_archi) — la grammatica degli archi, da cui vengono le lettere
> * [script.fn_sorgente_documento_da_chiave](/dbzero/script/funzioni/fn_sorgente_documento_da_chiave) — dalla chiave del nodo al documento
>
> Guide:
>
> * [I legami della fattura e i passaggi fra documenti](/guide/legami-della-fattura) — da dove viene un documento e dove è arrivato

---

### 🎯 Scopo Principale

Dice se il legame di un passaggio fra due documenti è ancora vivo, cioè se quello che il primo ha portato nel secondo è ancora lì.

Un passaggio dice due cose diverse:

* «il documento dall'altra parte è vivo?»: lo dice il **nodo**, col suo stato;
* «ciò che **questo** documento ci ha portato è ancora lì?»: lo dice questa funzione.

Coincidono quando un documento si annulla. Divergono quando si ritira un documento da una commessa che resta viva: il preventivo è
annullato, le sue righe di commessa sono annullate, e la commessa continua per gli altri.

La risposta è sì, no, oppure vuota per una lettera che la funzione non conosce: vuol dire «non so», mai «vivo».

---

### Il censimento, arco per arco

| Arco | Da → a | Ritirato quando | Con i due nodi vivi? |
| --- | --- | --- | --- |
| B, E, F, U | preventivo, ordine, contratto, bolla → commessa | nella commessa non resta nessuna riga del documento che non sia annullata | sì: il ritiro all'annullo del documento |
| A | preventivo → ordine | nessuna riga **attiva** dell'ordine viene da una riga del preventivo | sì: l'ordine in bozza perde quelle righe |
| R | bolla → reso | nessuna riga **attiva** del reso viene da una riga della bolla | sì: il reso in bozza perde le righe |
| H | ordine → bolla | nessuna riga **attiva** della bolla evade una riga dell'ordine | calcolato, ma oggi solo col ritiro della bolla: una riga evasa non si spegne né si cancella |
| C, D | offerta → contratto, ordine | mai | no: il legame è solo di testata |
| V | offerta → la sua revisione | mai | no: il legame è solo di testata |
| G, N, S, T | commessa → fattura, fattura → nota di credito, reso → fattura, reso → riconsegna | mai | no: l'arco nasce dalle righe di legame e sparisce con loro |

⚠️ **Una riga di commessa emessa è viva.** Lì il documento è avviato alla fattura, e quella è storia viva, non ritirata.

---

### La chiave del nodo e quella della riga

Un nodo porta la chiave del documento come testo; le righe di commessa portano la provenienza, con l'id o con l'uid del documento secondo il
suo tipo. La funzione risolve prima il documento dalla chiave del nodo, poi cerca le righe con l'uno **o** con l'altro. Vale per ogni tipo
allo stesso modo.

---

### Che cosa ne fa chi la legge

| Chi | Con un legame ritirato |
| --- | --- |
| il pannello «Passaggi» | l'arco **resta**, come storia, e si mostra come ritirato |
| la sintesi delle liste e della barra | l'arco **si scarta**: non è una destinazione né una sorgente |
| la barra dei collegamenti | la voce non conta, come per un documento annullato |

---

### ⛔ Perché guarda oltre il perimetro di chi legge

Le righe di commessa, ordine, bolla e reso sono divise per azienda. Con gli occhi di chi legge, le righe fuori perimetro sparirebbero e
l'arco risulterebbe «ritirato» a torto. La funzione le vede tutte, e restituisce solo un sì o un no su un arco che chi chiede ha già: non
rivela nessun dato in più.

---

### Test

* `db/pgtap/vendite/test-lineage-legame-ritirato-v1.sql` — i casi, e che ogni lettera della grammatica degli archi abbia il suo ramo: un
  arco nuovo che qui manca diventa rosso.

---

### Note di migrazione

* 2026-11-06 — le righe di commessa si cercano con la provenienza, per id o per uid; prima solo con l'uid della testata.
* 2026-10-31 — entra la revisione dell'offerta.
* 2026-10-13 — nasce: prima un arco diceva una cosa sola.

---

{% include-markdown "signature-core.md" %}
