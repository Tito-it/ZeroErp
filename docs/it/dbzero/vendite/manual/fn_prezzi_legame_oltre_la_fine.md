## 📘 Documentazione Concettuale – Funzione `vendite.fn_prezzi_legame_oltre_la_fine`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_righe_componenti](/dbzero/vendite/tabelle/listini_righe_componenti) — i prezzi bundle
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — i legami della distinta
>
> Approfondimento funzioni:
>
> * [catalogo.fn_chiudi_legame_distinta](/dbzero/catalogo/funzioni/fn_chiudi_legame_distinta) — il verbo che chiude legame e prezzi
> * [script.fn_check_legame_distinta_chiudibile](/dbzero/script/funzioni/fn_check_legame_distinta_chiudibile) — i motivi che vietano, letti da qui
> * [vendite.fn_prezzi_legame_fuori_perimetro_conta](/dbzero/vendite/funzioni/fn_prezzi_legame_fuori_perimetro_conta) — quanti prezzi stanno in listini di altre aziende
> * [script.fn_scope_ef_via](/dbzero/script/funzioni/fn_scope_ef_via) — il perimetro dell'operatore, modo `listino_versione`

---

### 🎯 Scopo Principale

Dice **quali prezzi bundle di un legame di distinta vanno oltre una data di fine**, cioè quelli che una chiusura del
legame a quella data tocca, e che cosa ne fa la chiusura. Lo leggono la check e il guard della distinta, il verbo
di chiusura e la finestra di conferma.

Un prezzo bundle sta dentro il periodo del suo legame (chiave esterna temporale): chiudendo il legame, ogni prezzo
che resta aperto oltre la fine va chiuso o tolto.

---

### Le colonne

* Il prezzo: riga, versione, listino (id e codice), codice della versione, inizio, fine,
  prezzo, attivo. Escono anche i prezzi spenti e quelli delle versioni finite: anche loro stanno dentro il legame.
* `stato_visibile`: lo stato della versione come lo vede l'operatore, `IN_BOZZA`, `FUTURA`,
  `IN_VIGORE` o `FINITA` ([`vendite.fn_listino_versione_stato_visibile`](/dbzero/vendite/funzioni/fn_listino_versione_stato_visibile)). Il codice del documento non esce:
  di una versione finita direbbe solo che è attivata.
* `importo_per_kit`: prezzo per il coefficiente del legame, cioè quanto il componente pesa sul prezzo di un kit in
  quella versione (il prezzo del kit è la somma dei suoi componenti).
* `esito`, deciso sul giorno da cui il prezzo vale, cioè l'inizio più tardo fra quello della riga e quello della
  versione:
  * `CHIUDE` — il prezzo vale già entro la fine, e ne prende la stessa fine;
  * `TOGLIE` — varrebbe solo dopo la fine, in una versione in bozza: si cancella;
  * `BLOCCA` — varrebbe solo dopo la fine, in una versione non in bozza: resterebbe un prezzo che non vale mai, e
    non si cancella. La fine del legame deve arrivare almeno a quel giorno.
* `nel_perimetro`: il listino è nel perimetro di chi chiama. È falso solo sulle righe che il `SUPER_ADMIN` legge oltre la sua
  azienda di lavoro.
* `emittente_soggetto_ruolo_id` ed `emittente_ragione_sociale` (le ultime due): l'azienda del listino. Il codice del listino
  non basta a distinguerle.

Con la data vuota non esce nessuna riga.

---

### ⭐ I prezzi che chi chiama non vede

La distinta è comune a tutte le aziende, i listini no: ogni listino ha la sua azienda, e la row level security
mostra a ciascuno solo i suoi. Un prezzo fuori dal perimetro di chi chiama **non esce**, nemmeno come riga vuota: la finestra
di conferma ne farebbe un conteggio, e quanti prezzi ha un'altra azienda non spetta a chi non la vede.

⭐ **Il `SUPER_ADMIN` li legge tutti**, anche quando ha scelto un'azienda di lavoro: è lui che chiude un legame prezzato da più
aziende, e conferma ciò che vede. È un'eccezione alla regola «con un'azienda scelta si lavora solo su quella», e vale solo per
questa chiusura ([Permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) §6.5). Le righe della sua azienda
escono per prime.

Agli altri quei prezzi fermano comunque la chiusura: li conta `vendite.fn_prezzi_legame_fuori_perimetro_conta`, per la sola check. Il
perimetro è lo stesso della policy delle righe, chiesto con `script.fn_scope_ef_via` (modo `listino_versione`).

---

### Come legge

`LANGUAGE sql` con corpo `BEGIN ATOMIC`, `STABLE`, `search_path` bloccato, `EXECUTE` solo all'applicazione.

---

### Test

* `db/pgtap/catalogo/test-chiudi-legame-con-prezzi-v1.sql` — i tre esiti, il prezzo di un'altra azienda che non
  esce, il `SUPER_ADMIN` che li legge tutti (21-23).
* `db/pgtap/vendite/test-listino-prezzi-kit-periodo-del-legame-v1.sql` — gli esiti quando la riga comincia prima
  della versione.

---

### Note di migrazione

* 2026-11-09 — nasce con il verbo di chiusura del legame (brief-db-revisione-catalogo, giro 3).
* 2026-12-16 — entra `stato_visibile` ed esce `stato_versione` (brief-db-listino-versione-chiusa-dalle-date).
* 2026-12-26 — i prezzi di altre aziende non escono più come righe vuote; il `SUPER_ADMIN` li legge tutti, ed entra l'azienda.

---

{% include-markdown "signature-core.md" %}
