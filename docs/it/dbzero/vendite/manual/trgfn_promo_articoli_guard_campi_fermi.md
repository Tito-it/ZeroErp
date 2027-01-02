## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_promo_articoli_guard_campi_fermi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.promo_articoli](/dbzero/vendite/tabelle/promo_articoli) — dove è montato
>
> Approfondimento funzioni:
>
> * [vendite.fn_promo_vincoli_temporali](/dbzero/vendite/funzioni/fn_promo_vincoli_temporali) — la regola del tempo: lo stato e le colonne ferme, che legge
> * [vendite.trgfn_promo_articoli_guard_data_driven](/dbzero/vendite/funzioni/trgfn_promo_articoli_guard_data_driven) — le date nel passato, che parlano dopo
> * [script.fn_capability_promo_articolo](/dbzero/script/funzioni/fn_capability_promo_articolo) — il form, che legge la stessa regola

---

### 🎯 Scopo Principale

Dice che cosa di una promo articolo **non si cambia più**, secondo lo stato che le sue date dicono contro il
giorno operativo:

* su una promo **scaduta** nessuna colonna di dominio cambia (`E_PROMO_SCADUTA_IMMUTABILE`);
* su una promo **iniziata** cambiano solo descrizione, fine (`valido_al`) e `meta`
  (`E_PROMO_INIZIATA_CAMPI_RISTRETTI`);
* su una promo **futura** non c'è niente di fermo.

Lo stato e le colonne ferme non sono scritti qui: li dice
[vendite.fn_promo_vincoli_temporali](/dbzero/vendite/funzioni/fn_promo_vincoli_temporali), la regola del tempo
della promo, la stessa da cui la capability del form disegna i campi fermi. Il form propone ciò che il guard
accetta. Lo stato si legge sulle date **di partenza**, prima della scrittura.

Una promo già applicata lascia traccia nello snapshot dei prezzi delle righe che l'hanno usata: cambiarne la
formula da iniziata, o qualunque cosa da scaduta, retroagirebbe su quella storia.

---

### ⭐ Chi parla prima

È montata col trigger `trg_promo_articoli_a03_guard_campi_fermi_upd`, prima dell'aggiornamento. Il tempo non torna
indietro: una promo iniziata non torna futura, una scaduta non torna in corso. Per questo la fase è a03, e la
regola parla prima della chiave inesistente (a09) e dei guard di valore (a10): l'articolo ammesso, le date nel
passato
([vendite.trgfn_promo_articoli_guard_data_driven](/dbzero/vendite/funzioni/trgfn_promo_articoli_guard_data_driven)),
lo spegnimento. Chi cambia l'articolo di una promo scaduta, anche con un id che non esiste, riceve
`E_PROMO_SCADUTA_IMMUTABILE`.

---

### Le colonne di audit non contano

Le colonne ferme sono colonne di dominio. Le colonne tecniche (`data_update`, `user_update`, `tx_id`) non ci sono:
una scrittura che non cambia nessuna colonna ferma passa anche su una promo scaduta, e passano gli aggiornamenti dei
trigger di sistema.

---

### ⚠️ Che cosa oggi non copre

* I due messaggi nominano la promo con il suo identificativo, non col codice che l'operatore conosce. Il codice c'è solo nel contesto dell'errore
  (LI-8).

---

### Codici errore

* `E_PROMO_SCADUTA_IMMUTABILE` — su una promo scaduta cambia una colonna di dominio. Contesto: `promo_id`,
  `codice`, `valido_al`, `oggi`.
* `E_PROMO_INIZIATA_CAMPI_RISTRETTI` — su una promo iniziata cambia una colonna diversa da descrizione, fine e
  `meta`. Contesto: `promo_id`, `codice`, `valido_dal`, `oggi`.

---

### Test

* `db/pgtap/vendite/test-promo-vincoli-temporali-v1.sql` — il cambio di **ogni** colonna che la regola dice ferma,
  su una promo iniziata e su una scaduta, col codice dello stato; l'elenco dei casi si confronta con quello della
  regola.
* `db/pgtap/vendite/test-promo-articoli-guard-data-driven-v1.sql` — i casi della promo nei tre stati; 5b e 10b: un
  articolo inesistente su una promo scaduta o iniziata riceve il rifiuto dei campi fermi.
* `db/pgtap/dbops/test-immutabilita-parla-per-prima-v1.sql` — il presidio dell'ordine: ogni guard «non si tocca mai» è montato in a03, ogni guard di stato e di strada in a05, e nessun trigger di riga ordina prima di loro senza esserlo.

---

### Note di migrazione

* 2026-12-08 — nasce dalla divisione di `vendite.trgfn_promo_articoli_guard_data_driven`: i campi fermi passano
  in fase a03, lì restano le date nel passato (a10). Lo stesso giorno lo stato e le colonne ferme passano alla
  regola del tempo, `vendite.fn_promo_vincoli_temporali`: stesso esito, stessi codici.

---

{% include-markdown "signature-core.md" %}
