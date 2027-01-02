## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_resi_gen_numero`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi](/dbzero/vendite/tabelle/resi) — il reso che numera
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro, che dà la forma del numero
> * [vendite.registri_fatturazione_progressivi](/dbzero/vendite/tabelle/registri_fatturazione_progressivi) — il contatore
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — i valori con cui un registro nasce
> * [config.stati_doc_reso](/dbzero/config/tabelle/stati_doc_reso) — quale stato è di emissione
>
> Approfondimento funzioni:
>
> * [vendite.fn_assegna_numero_documento](/dbzero/vendite/funzioni/fn_assegna_numero_documento) — la numerazione, comune ai documenti
> * [script.trgfn_lock_columns](/dbzero/script/funzioni/trgfn_lock_columns) — il numero non si cambia
> * [vendite.trgfn_ddt_gen_numero_emesso](/dbzero/vendite/funzioni/trgfn_ddt_gen_numero_emesso) — la gemella della bolla

---

### 🎯 Scopo Principale

Dà il numero al reso quando viene confermato.

In bozza il numero resta vuoto, così una bozza scartata non ne consuma uno e non lascia buchi. Il momento lo dice il vocabolario: è l'ingresso nello stato di **emissione**.

---

### ⭐ Qui c'è solo il momento

Scegliere il registro, ricavare l'anno dalla **data del reso**, prendere il progressivo e comporre il numero sono passi uguali per tutti i documenti, e stanno in `vendite.fn_assegna_numero_documento`. Qui resta l'unica cosa che distingue il reso dagli altri: **quando**.

---

### Da dove viene la forma del numero

Dal **registro** dei resi dell'azienda: prefisso, suffisso e numero di cifre. Un'azienda senza quel registro non conferma resi.

Registro, anno, numero e progressivo si scrivono insieme: sono la chiave del documento, e una senza le altre racconterebbe un registro che non è il suo.

⚠️ La sequenza `vendite.resi_numero_seq` esiste ancora, ma non la usa niente: il contatore è quello dei registri, per registro e per anno.

---

### Il progressivo, e un numero che arriva da fuori

Il progressivo è il numero nudo del contatore, e lo scrive solo questa funzione. Alla nascita del reso parte vuoto, qualunque cosa si passi.

Un reso che ha già un numero resta com'è, col progressivo vuoto: quel numero non viene dal contatore.

---

### Il numero non si cambia

Numero e progressivo non si modificano, nemmeno in bozza (`E_CODICE_NON_MODIFICABILE`). Li ferma il lucchetto di colonna, che parla prima di questo trigger.

---

### Test

* `db/pgtap/vendite/test-resi-motore-v1.sql` — vuoto in bozza, assegnato alla conferma, poi immutabile.
* `db/pgtap/vendite/test-documenti-numerazione-trasloco-v1.sql` — il registro dell'azienda, l'anno dalla data, la forma.

---

### Note di migrazione

* 2026-08-31 — il contatore diventa quello dei registri; prima era una sequenza propria, e la forma stava in `config.sistema_codici`.
* 2026-10-20 — la famiglia di numerazione si chiama `RESO_VENDITA`, come il tipo del documento (brief-db-grammatica-unica-documenti).

---

{% include-markdown "signature-core.md" %}
