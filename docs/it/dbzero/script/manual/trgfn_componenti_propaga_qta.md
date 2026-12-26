## 📘 Documentazione Concettuale – Trigger function `script.trgfn_componenti_propaga_qta`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) — una delle cinque tabelle di righe su cui è montata
> * [vendite.preventivi_righe_componenti](/dbzero/vendite/tabelle/preventivi_righe_componenti) — i componenti che riscrive
>
> Approfondimento funzioni:
>
> * [script.trgfn_componenti_calcola_quantita](/dbzero/script/funzioni/trgfn_componenti_calcola_quantita) — l'altra metà: la quantità del componente che nasce o cambia
> * [script.trgfn_qta_from_operativa](/dbzero/script/funzioni/trgfn_qta_from_operativa) — riscrive la quantità della riga da quella operativa, prima di questo trigger
>
> Guide:
>
> * [La distinta dei kit](/guide/distinta-dei-kit) — come la distinta arriva nei documenti

---

### 🎯 Scopo Principale

Quando cambia la quantità della riga di un kit, riscrive la quantità di tutti i suoi componenti attivi come
coefficiente della distinta per la nuova quantità della riga. Tiene i componenti allineati alla riga anche dopo che
sono stati scritti.

---

### Scatta sulla quantità finale della riga, non sulla colonna nominata

Il trigger è montato sulla tabella delle righe, `AFTER UPDATE`, con la condizione che la quantità della riga sia
diversa da prima. La condizione guarda la riga **finale**, dopo i trigger `BEFORE`: la quantità di queste righe la
calcola `script.trgfn_qta_from_operativa` dalla quantità operativa, e chi cambia solo quella cambia anche la
quantità. Il corpo ripete il confronto, per una chiamata diretta.

È montato su preventivi, ordini, DDT, contratti ed eccezioni d'offerta; gli argomenti del montaggio gli dicono lo
schema, la tabella dei componenti e la colonna che li lega alla riga.

---

### Solo i componenti attivi

Un componente spento tiene la quantità che aveva. Ogni componente riscritto passa a sua volta dai trigger della sua
tabella: il calcolo della quantità e il ricalcolo del prezzo del kit, che non cambia perché il prezzo del kit dipende
dal coefficiente, non dalla quantità.

---

### Test

* `db/pgtap/vendite/test-componenti-propaga-qta-da-operativa-v1.sql` — i cinque montaggi sono `AFTER UPDATE` con la
  condizione sulla quantità, e cambiare solo la quantità operativa riscrive i componenti.
* `db/pgtap/script/test-componenti-helpers-v1.sql` — la propagazione ai componenti attivi.

---

### Note di migrazione

* 2026-10-04 — i montaggi erano `AFTER UPDATE OF quantita`, che non scatta quando la quantità la riscrive un trigger
  `BEFORE`: cambiare solo la quantità operativa lasciava i componenti con la quantità vecchia. Ora la condizione
  guarda la riga finale.

---

{% include-markdown "signature-core.md" %}
