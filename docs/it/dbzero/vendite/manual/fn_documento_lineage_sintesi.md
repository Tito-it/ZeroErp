## 📘 Documentazione Concettuale – Funzione `vendite.fn_documento_lineage_sintesi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento viste:
>
> * [vendite.vw_documento_lineage_sintesi_colonne](/dbzero/vendite/views/vw_documento_lineage_sintesi_colonne) — le colonne che la funzione restituisce
>
> Approfondimento funzioni:
>
> * [vendite.fn_documento_lineage_archi](/dbzero/vendite/funzioni/fn_documento_lineage_archi) — gli archi, per chiave
> * [vendite.fn_documento_lineage_nodi](/dbzero/vendite/funzioni/fn_documento_lineage_nodi) — stato, fase e codice dei documenti
> * [vendite.fn_documento_lineage_legami](/dbzero/vendite/funzioni/fn_documento_lineage_legami) — quali legami sono ritirati
> * [vendite.fn_documento_lineage](/dbzero/vendite/funzioni/fn_documento_lineage) — il pannello «Passaggi»
> * [pratiche.fn_pratica_del_documento](/dbzero/pratiche/funzioni/fn_pratica_del_documento) — la pratica
>
> Guide:
>
> * [I legami della fattura e i passaggi fra documenti](/guide/legami-della-fattura) — da dove viene un documento e dove è arrivato

---

### 🎯 Scopo Principale

Per ogni documento chiesto dice dove è arrivato e da dove viene: la pratica, il documento più a valle ancora attivo, quanti documenti ne
sono nati, quante sorgenti ha e qual è la prima.

Sono le colonne che le liste e il drawer mostrano accanto a ogni documento.

---

### Si chiede per i documenti che servono

La funzione segue il grafo un livello alla volta partendo dai documenti chiesti, e il costo segue la pagina, non il numero di documenti
nel sistema. Per questo l'elenco è **obbligatorio**: senza, rifiuta. Un documento si nomina col suo tipo e con la sua chiave resa a testo, come
negli archi.

Un documento che chi legge non vede non compare. Un suo vicino che non vede si conta, ma coi dati vuoti.

---

### La regola, in breve

| Colonna | Come si decide |
| --- | --- |
| frontiera | fra il documento e quelli che raggiunge **in avanti**, senza i rami di ritorno (il reso che torna, la nota che rettifica): prima un documento **attivo**, a parità il più lontano, poi il più avanzato nella pipeline |
| discendenti | i documenti raggiunti al primo passo, e quanti sono attivi |
| sorgenti e radice | i passaggi **entranti**; la radice è la sorgente principale, poi la più a monte |
| pratica | la pratica del documento: la prima, se sono più d'una, e quante sono |

Il cammino si ferma dopo dieci livelli, e non ripassa da un documento già attraversato.

⭐ **È la sede unica.** Liste, esportazioni e drawer leggono queste colonne da qui. La pratica viene dalla stessa funzione che usano le
liste.

---

### Un legame ritirato non è una destinazione

Un passaggio il cui legame è ritirato si scarta appena letto, a ogni livello. Non conta per niente di ciò che ne deriva: né per la
frontiera, né per i discendenti, né per «transitato», né per le sorgenti e la radice. Altrimenti un preventivo annullato, e ritirato da una
commessa che resta viva, risulterebbe fermo in quella commessa.

Un preventivo evaso il cui ordine è stato annullato torna «non transitato», ed è giusto: si può smistare di nuovo.

Il pannello «Passaggi» quei passaggi li mostra ancora, come storia.

---

### La revisione di un'offerta non è un passaggio

Una revisione superata non è «transitata» nella sua figlia, e la figlia non ha la madre per sorgente. Anche questo passaggio lo mostra solo
il pannello.

---

### Codici errore

* `E_ERRORE_PARAMETRI` — manca l'elenco dei documenti.

---

### Test

* `db/pgtap/vendite/test-documento-lineage-seminata-v1.sql` — la sintesi per chiave.
* `db/pgtap/vendite/test-lineage-legame-ritirato-v1.sql` — il legame ritirato non conta.
* `db/pgtap/vendite/test-colonne-lineage-liste-v1.sql` — le colonne nelle liste.

---

### Note di migrazione

* 2026-10-11 — prende il posto della vista `vw_documento_lineage`, che calcolava la stessa cosa per ogni documento del sistema, ritirata.
* 2026-10-13 — un legame ritirato si scarta.
* 2026-10-31 — si scarta anche la revisione dell'offerta.
* 2026-11-20 — la pratica si calcola una volta per documento: prima il database poteva rifarla per ogni riga della pagina.

---

{% include-markdown "signature-core.md" %}
