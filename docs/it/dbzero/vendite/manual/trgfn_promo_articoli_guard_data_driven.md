## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_promo_articoli_guard_data_driven`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.promo_articoli](/dbzero/vendite/tabelle/promo_articoli) — la tabella su cui è montato
>
> Approfondimento funzioni:
>
> * [vendite.fn_promo_vincoli_temporali](/dbzero/vendite/funzioni/fn_promo_vincoli_temporali) — la regola del tempo: stato, colonne ferme, date minime
> * [vendite.trgfn_promo_articoli_guard_campi_fermi](/dbzero/vendite/funzioni/trgfn_promo_articoli_guard_campi_fermi) — l'altra metà: i campi che non cambiano più
> * [script.fn_capability_promo_articolo](/dbzero/script/funzioni/fn_capability_promo_articolo) — il form, che legge la stessa regola
> * [script.trgfn_guard_date_validita](/dbzero/script/funzioni/trgfn_guard_date_validita) — l'ordine fra inizio e fine
> * [vendite.fn_resolve_prezzo_listino_v2](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2) — il risolutore, che applica la promo per data
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — la promo fra gli stadi del prezzo

---

### 🎯 Scopo Principale

Impedisce alle date di una promo di andare nel passato: una promo comincia da domani in avanti, e non può finire prima di oggi.

«Oggi» è il giorno operativo dell'azienda.

---

### Che cosa giudica

| Scrittura | Regola |
| --- | --- |
| una promo nuova | l'inizio è dopo oggi |
| un inizio **cambiato** | è dopo oggi |
| una fine **cambiata** | non è prima di oggi |

Una data che non cambia non si giudica: un salvataggio che la riscrive uguale passa, anche se nel frattempo è diventata passata.

La fine può essere **oggi**, perché è l'ultimo giorno incluso. È il modo di chiudere in anticipo una promo in corso: si porta la fine a oggi, e da domani
è scaduta.

---

### ⭐ Le date minime non sono scritte qui

Le dice `vendite.fn_promo_vincoli_temporali`, la regola del tempo della promo. La leggono questo guard, quello dei campi fermi e il form: il form propone
ciò che il guard accetta. Qui si chiedono i minimi di una promo che nasce, e si applicano a ogni data che si scrive.

---

### ⭐ Due metà, e chi parla prima

La promo non ha una colonna di stato: se è futura, iniziata o scaduta lo dicono le date, e nessuno lo scrive. I controlli sono divisi in due:

* i **campi fermi** (fase a03) dicono ciò che lo stato vieta: su una promo scaduta niente cambia, su una iniziata solo descrizione, fine e `meta`;
* questo guard (fase a10) dice il **valore** delle date.

Il tempo non torna indietro: una promo iniziata non torna futura, una scaduta non torna in corso. Per questo i campi fermi parlano prima di ogni altro
controllo. Chi cambia l'articolo di una promo scaduta, anche con uno che non esiste, riceve il rifiuto della promo scaduta.

Di conseguenza qui non serve sapere lo stato: un inizio cambiato arriva solo da una promo futura, una fine cambiata solo da una non scaduta.

---

### Perché serve, se il risolutore guarda già le date

Il risolutore applica una promo solo nei giorni del suo periodo. Ma una promo già usata ha lasciato la sua traccia sulle righe di commessa, che citano la
promo e il prezzo di prima. Quei prezzi non si rileggono, e restano com'erano: spostare le date all'indietro farebbe però raccontare alla promo un'altra
storia da quella delle righe che l'hanno usata.

Il backend applica le stesse regole. Il guard le garantisce anche per chi scrive per un'altra strada.

---

### ⚠️ Che cosa oggi non copre

* Il messaggio dice sempre «antecedente **o uguale a oggi**», anche per la fine. Per la fine però oggi è ammesso: chi legge il rifiuto di una fine di ieri
  può credere che non valga nemmeno oggi, che invece è il modo di chiudere la promo (LI-7).

---

### Codici errore

* `E_PROMO_RETROATTIVA` — una data scritta nel passato. Il contesto dice quale campo, il valore, il giorno operativo e se era un inserimento o una modifica.

Una fine prima dell'inizio la rifiuta il guard comune delle date (`E_DATA_AL_MINORE_DAL`).

---

### Test

* `db/pgtap/vendite/test-promo-articoli-guard-data-driven-v1.sql` — le regole delle due metà, nei tre stati; un articolo inesistente su una promo scaduta
  o iniziata riceve il rifiuto dei campi fermi.
* `db/pgtap/vendite/test-promo-vincoli-temporali-v1.sql` — la regola del tempo e i suoi lettori; la data minima dell'inizio passa.

---

### Note di migrazione

* 2026-12-08 — la funzione si divide in due: i campi fermi passano al loro guard, qui restano le date. Le date minime passano alla regola del tempo,
  condivisa col form.

---

{% include-markdown "signature-core.md" %}
