## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_get_righe_in_lavorazione`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — le righe
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — quali stati sono postabili
> * [pagamenti.vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati) — quali stati della distinta sono finali
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_get_importi_fatture](/dbzero/pagamenti/funzioni/fn_get_importi_fatture) — le somma per fattura e rata
> * [pagamenti.fn_get_saldo_fattura_contabili](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura_contabili) — il dichiarato di un documento
> * [pagamenti.fn_get_eccedenze_fatture](/dbzero/pagamenti/funzioni/fn_get_eccedenze_fatture) — che cosa è già impegnato
> * [vendite.fn_saldo_sorgente_fondo](/dbzero/vendite/funzioni/fn_saldo_sorgente_fondo) — la quota di un fondo
> * [script.fn_get_contabile_stato_origine](/dbzero/script/funzioni/fn_get_contabile_stato_origine) — lo stato della distinta
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — la regola dei saldi, per chi non è tecnico

---

### 🎯 Scopo Principale

Restituisce, una per una, le righe contabili **in lavorazione** di un insieme di fatture: dichiarate
e non ancora registrate. È la sede unica di questa definizione.

---

### Che cosa è in lavorazione

Una riga conta se ha insieme tre cose:

* è **attiva**;
* il suo stato è **postabile**;
* la sua distinta è in uno stato **non finale**.

Una riga sotto una distinta registrata o annullata non è in lavorazione: o è già un movimento, o non
lo sarà.

---

### ⭐ Lo stato della distinta si legge fuori dalla row security

Una riga si vede anche dall'azienda della fattura che paga, la distinta no. Letta sotto la row
security, quella riga sparirebbe dal dichiarato e lo spazio sembrerebbe libero: lo stato lo dice
`script.fn_get_contabile_stato_origine`. Le **righe** invece restano filtrate: si contano quelle che
chi legge vede.

---

### Come si usa

* `p_fattura_ids` è obbligatorio: nullo dà zero righe, non «tutte».
* Ogni riga porta la sua rata (anche nulla) e il suo `fondo_source_id`: chi vuole una parte filtra
  il risultato, non riscrive la definizione.
* È `STABLE`, `LANGUAGE sql`, gira con i privilegi di chi la chiama e non solleva errori.

---

### Test

* `db/pgtap/pagamenti/test-saldi-nucleo-unico-v1.sql` — attraverso i saldi e l'eccedenza.
* `db/pgtap/pagamenti/test-vendite-contabili-stato-obbligatorio.sql` — la riga esce dal conto quando
  la distinta diventa finale.
* `db/pgtap/pagamenti/test-righe-guard-distinta-vista-dalla-fattura-v1.sql` — la riga vista dalla
  sola fattura conta.

---

### Note di migrazione

* 2026-12-15 — nasce con la revisione pagamenti, giro 4.

---

{% include-markdown "signature-core.md" %}
