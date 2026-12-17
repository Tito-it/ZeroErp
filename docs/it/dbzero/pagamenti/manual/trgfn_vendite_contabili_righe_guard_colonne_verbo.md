## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_vendite_contabili_righe_guard_colonne_verbo`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — dove è montato, e le colonne che presidia
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — come si riconosce una scartata
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — il verbo che scrive le colonne del ripensamento
> * [pagamenti.fn_chiudi_scartata](/dbzero/pagamenti/funzioni/fn_chiudi_scartata) — il verbo che scrive l'esito dello scarto
> * [script.fn_check_scarto_chiudibile](/dbzero/script/funzioni/fn_check_scarto_chiudibile) — dove l'esito si scrive: la stessa check del verbo
> * [pagamenti.trgfn_vendite_contabili_righe_guard_distinta_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_distinta_finale) — la porta sotto la distinta registrata
> * [script.fn_is_proprietario_tabella](/dbzero/script/funzioni/fn_is_proprietario_tabella) — come si riconosce il verbo
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — «Sotto una distinta chiusa o annullata le righe si leggono soltanto»

---

### 🎯 Scopo Principale

Le colonne della riga contabile che dicono un fatto stabilito da un verbo le scrive solo quel
verbo: il fondo da cui la riga nasce (`fondo_source_id`), le colonne del ripensamento (`ripensa_riga_id`, `ruolo_ripensamento`) e quelle dell'esito
dello scarto (`esito_scarto`, `nota_esito_scarto`, `data_esito_scarto`, `user_esito_scarto`).
Chi scrive la tabella senza il verbo (l'applicazione, un import) ne resta fuori.

---

### Il verbo è il proprietario della tabella

Il guard riconosce il verbo dal ruolo che scrive: il proprietario della tabella
([script.fn_is_proprietario_tabella](/dbzero/script/funzioni/fn_is_proprietario_tabella)), cioè
una funzione `SECURITY DEFINER`.

---

### Il fondo: alla nascita, e poi mai più

`fondo_source_id` dice quale atto di fondo fattura la riga salda: da lei dipendono lo stato
`ESEGUITO` dell'atto e la cancellazione delle sue righe. La scrive solo il proprietario, alla nascita
([vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura)),
e poi non cambia per nessuno.

---

### Il ripensamento: alla nascita, e poi mai più

`ripensa_riga_id` e `ruolo_ripensamento` dicono che la riga è lo storno o una destinazione del
ripensamento di un'altra. Si scrivono **alla nascita** della riga e solo dal proprietario
([fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe)); dopo non cambiano per
nessuno, proprietario compreso.

---

### L'esito dello scarto: dove lo scarto si chiude

Le quattro colonne dell'esito non si scrivono alla nascita. Si scrivono dal proprietario
([fn_chiudi_scartata](/dbzero/pagamenti/funzioni/fn_chiudi_scartata)), con `esito_scarto`
valorizzato, senza cambiare lo stato, e solo dove lo scarto si chiude: lo dice
[script.fn_check_scarto_chiudibile](/dbzero/script/funzioni/fn_check_scarto_chiudibile) sulla
riga com'era (riga attiva di una distinta registrata, scartata, senza esito, non ripensata). È la
stessa check del verbo e della superficie: il guard non riscrive il predicato, e ne porta il
primo motivo nel dettaglio.

La completezza delle colonne (tutte o nessuna, la nota facoltativa) la dicono i vincoli della
tabella.

---

### Codici errore

* `E_RIGA_CONTABILE_COLONNA_DEL_VERBO` — si scrive una di queste colonne fuori dalla sua regola.
  Tecnico: l'applicazione non le scrive. Il motivo è nel dettaglio: `FONDO_SOLO_DAL_VERBO`,
  `FONDO_IMMUTABILE`, `RIPENSAMENTO_SOLO_DAL_VERBO`,
  `RIPENSAMENTO_IMMUTABILE`, `ESITO_ALLA_NASCITA`, `ESITO_SOLO_DAL_VERBO`, `ESITO_ASSENTE`,
  `STATO_CAMBIATO`, o il primo motivo della check (`DISTINTA_NON_REGISTRATA`, `NON_ATTIVA`,
  `NON_SCARTATA`, `GIA_CHIUSA`, `RIPENSATA`).

---

### Test

* `db/pgtap/pagamenti/test-registrazione-presidi-v1.sql` — la colonna del ripensamento su una
  riga che c'è, l'esito scritto alla nascita, l'esito su una riga che non è scartata: tutti
  rifiutati, anche al proprietario.
* `db/pgtap/vendite/test-fondo-fattura-eseguito.sql` — il fondo di una riga non si cambia, nemmeno dal
  proprietario.
* `db/pgtap/pagamenti/test-ripensamento-righe-v1.sql` — i due verbi scrivono le loro colonne, e
  l'esito non si riscrive.

---

### Note di migrazione

* 2026-12-14 — nasce con la revisione pagamenti, giro 2b, insieme alle colonne del ripensamento
  e dell'esito dello scarto.
* 2026-12-14 — D-G2b-1 (a): dove l'esito si scrive lo dice `script.fn_check_scarto_chiudibile`.
  `ESITO_GIA_SCRITTO` e `RIGA_NON_SCARTATA` lasciano il posto ai motivi della check, e il cambio
  di stato insieme all'esito ha il suo, `STATO_CAMBIATO`.
* 2026-12-15 — revisione pagamenti, giro 3: entra `fondo_source_id`.

---

{% include-markdown "signature-core.md" %}
