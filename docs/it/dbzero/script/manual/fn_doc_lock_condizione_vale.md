## 📘 Documentazione Concettuale – Funzione `script.fn_doc_lock_condizione_vale`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_doc_lock_regola](/dbzero/script/funzioni/fn_doc_lock_regola) — la grammatica del lucchetto, con la colonna della condizione
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — il lucchetto delle righe e delle note fuori bozza
> * [vendite.trgfn_fattura_satellite_guard_congelamento](/dbzero/vendite/funzioni/trgfn_fattura_satellite_guard_congelamento) — il lucchetto della fattura congelata
>
> Guide:
>
> * [Le righe del documento di vendita](/guide/righe-del-documento) — le note e le righe fuori dalla bozza

---

### 🎯 Scopo Principale

Dice se un lucchetto «si tocca solo in bozza» vale per la riga che si sta scrivendo, quando il lucchetto dipende da una colonna sì/no della riga.

Il caso è quello delle note: fuori dalla bozza quelle **da stampare** sono ferme, perché sono parte del documento; quelle interne
si scrivono sempre.

---

### ⭐ Si guarda la riga prima e la riga dopo

Il lucchetto vale se la colonna è vera **prima** o **dopo** la modifica. Guardando solo il dopo, una nota da stampare
diventerebbe interna e poi si cancellerebbe; guardando solo il prima, una nota interna finirebbe stampata su un documento
già chiuso.

| Prima | Dopo | Il lucchetto vale |
| --- | --- | --- |
| interna | interna | no |
| interna | da stampare | sì |
| da stampare | interna | sì |
| da stampare | da stampare | sì |

Un lucchetto senza condizione vale sempre.

---

### Che la colonna esista lo controlla chi chiama

Una colonna che sulla riga non c'è varrebbe come falsa, e il lucchetto resterebbe aperto. Per questo i due lucchetti
controllano il montaggio prima di chiedere.

---

### Test

* `db/pgtap/vendite/test-note-lock-in-stampa-v1.sql` — le note da stampare ferme, quelle interne no, e il passaggio
  dall'una all'altra.

---

{% include-markdown "signature-core.md" %}
