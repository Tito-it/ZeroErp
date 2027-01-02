## 📘 Documentazione Concettuale – Funzione `vendite.fn_clona_versione_listino`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — la versione copiata e quella nuova
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — i prezzi copiati
> * [vendite.listini_righe_componenti](/dbzero/vendite/tabelle/listini_righe_componenti) — i prezzi dei kit, col periodo del legame
> * [vendite.listini_kit](/dbzero/vendite/tabelle/listini_kit) — la periodicità dei kit
>
> Approfondimento funzioni:
>
> * [script.fn_check_versione_listino_clonabile](/dbzero/script/funzioni/fn_check_versione_listino_clonabile) — che cosa vieta la copia
> * [script.fn_e_obsoleto](/dbzero/script/funzioni/fn_e_obsoleto) — quando un articolo è ritirato
> * [vendite.fn_attiva_versione_listino](/dbzero/vendite/funzioni/fn_attiva_versione_listino) — il passo dopo
> * [vendite.fn_elimina_versione_listino](/dbzero/vendite/funzioni/fn_elimina_versione_listino) — per buttare la copia
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — cambiare i prezzi di un listino in uso
> * [Mandare in pensione una voce di catalogo](/guide/uso-di-obsoleto) — l'articolo ritirato

---

### 🎯 Scopo Principale

È il verbo «Clona» di una versione di listino: copia la versione, coi suoi prezzi e i suoi kit, in una versione nuova in bozza dello stesso
listino.

È il modo di cambiare i prezzi di un listino in uso: si copia la versione, si cambiano i prezzi che cambiano, si attiva la nuova. Restituisce
la versione nuova, quante righe e quanti componenti ha copiato e quanti ne ha saltati.

---

### Il percorso

1. **La versione da copiare**, da qualunque stato, anche finita. Non trovata o fuori perimetro: `E_VENDITE_LISTINO_VERSIONE_NOT_FOUND`.
2. **Ciò che vieta**: la copia non può cominciare prima della sorgente. L'errore è sul campo dell'inizio.
3. **La versione nuova**, con codice e date scelti da chi copia. Nasce in bozza, e può convivere con quella in uso.
4. **Le righe accese**, con prezzo e periodicità.
5. **I componenti accesi dei kit**, uno per legame di distinta.
6. **I kit**, con la loro periodicità.

Le righe spente non si copiano, e nella copia tutto nasce acceso.

---

### ⭐ L'articolo ritirato non si ricopia

Si saltano la sua riga, e se è un kit anche i suoi componenti e la sua periodicità. La copia non si ferma: conta ciò che ha saltato e lo dice.
Una versione nuova è un impegno nuovo a vendere, e il guard delle righe quell'articolo lo rifiuterebbe. La domanda «è ritirato?» è la stessa
per la copia, il guard e la ricerca dell'articolo: la copia scrive solo ciò che passa.

Per i componenti conta il ritiro del **kit**: un componente ritirato dentro un kit ancora in vendita si copia.

---

### ⭐ I componenti portano il periodo del legame

Il prezzo di un componente vale quando il componente sta nel kit, non quando vale la versione. Per questo la copia scrive il periodo del legame,
e non le date della versione nuova.

* Un legame che non ha giorni in comune con la versione nuova si salta: la distinta lo ha tolto prima che la copia cominci.
* Se la sorgente ha più periodi per lo stesso legame, vale l'ultimo prezzo.
* Il conteggio dei componenti saltati conta i legami, e comprende quelli dell'articolo ritirato.

---

### Permessi

Gira coi permessi di chi la chiama: si copia solo nel proprio perimetro. Il permesso d'area lo chiede il backend.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — mancano la sorgente, il codice o l'inizio.
* `E_VENDITE_LISTINO_VERSIONE_NOT_FOUND` — la sorgente non c'è, o è fuori perimetro.
* `E_LISTINO_VERSIONE_CLONE_PRIMA_DELLA_SORGENTE` — la copia comincerebbe prima della sorgente.

---

### Test

* `db/pgtap/vendite/test-fn-chiudi-clona-versione-listino-v1.sql` — la copia, la riga spenta, il componente finito, la sorgente in bozza.
* `db/pgtap/vendite/test-articolo-ritirato-v1.sql` — l'articolo ritirato.
* `db/pgtap/vendite/test-listino-kit-e-periodicita-v1.sql` — la periodicità di righe e kit.
* `db/pgtap/vendite/test-listino-prezzi-kit-periodo-del-legame-v1.sql` — il periodo del legame, uno per legame.

---

### Note di migrazione

* 2026-10-29 — nasce al posto della copia che il backend faceva su tre tabelle.
* 2026-10-31 — si copia anche la periodicità: prima un listino di quota fissa la perdeva.
* 2026-11-06 — l'articolo ritirato si salta, e il conteggio delle righe saltate entra nel risultato.

---

{% include-markdown "signature-core.md" %}
