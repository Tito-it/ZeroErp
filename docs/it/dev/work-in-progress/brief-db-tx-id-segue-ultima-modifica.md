# Brief DB — Il `tx_id` di una riga è la transazione della sua ultima scrittura

## ⏭️ Chi riparte — aggiornato al 2026-11-29

**Riparte: team DB** (`dev/db-tid`), quando Tid dà il via. Aperto, non iniziato: il modello è deciso (D-2
strada B, Tid 2026-11-29), le decisioni attese sono nel §5.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ team DB | Il caso, il modello deciso, i lettori noti | §1-§4 | — |
| 2 | **Tid** ⏭️ | Il via, e le decisioni D-3 e D-4 | §5 | 1 |
| 3 | team DB | Analisi: censimento dei lettori e delle strade che scrivono `tx_id` a mano, poi il BB e il pgTAP | §4, §6 | 2 |
| 4 | team BE/FE | Il censimento applicativo del §4.2 | §4.2 | 3 |

**Decisioni aperte di Tid:** il via; D-3, D-4 (§5). **Da committare:** questo brief.

> **Chi scrive:** team DB, 2026-11-29. **Origine:** D-2 di
> [brief-db-pratiche-giornale-tx-id-senza-ripiego](../work-done/2026/brief-db-pratiche-giornale-tx-id-senza-ripiego.md)
> §7.6, archiviato lo stesso giorno: è il debito che quel brief lascia.
>
> **Brief vicini verificati:**
>
> * [brief-db-storico-scrivibile-dall-app](brief-db-storico-scrivibile-dall-app.md): riscrive gli `INSERT` del
>   trigger dello storico (giro 1) e ha la voce R-7 sul `tx_id` delle shadow. Tema diverso (chi scrive lo
>   storico), stessa colonna. ⚠️ R-7 dice che il `tx_id` della shadow «non lo scrive nessuno»: le 114 shadow
>   con la colonna hanno tutte il trigger `dbops.trgfn_tx_id_managed` (`pg_trigger` su dbdev, 2026-11-29),
>   quindi lo assegna il trigger all'`INSERT` della versione. Da dire a chi riprende quel brief;
> * il [registro dei residui](registro-residui-aperti.md), voce «`zeroerp_log` in CI non ha `USAGE` su
>   `dbops`»: in CI il `tx_id` di sessione è la sentinella `uuid_nil`. Non cambia il modello di questo brief,
>   ma rende muta in CI ogni prova che si appoggi al canale: il pgTAP di qui registra gli id da sé (§6).
>
> **Guide verificate** (2026-11-29, `scripts/guide_coinvolte.py --oggetti dbops.trgfn_tx_id_managed`):
>
> * [audit-e-tracciabilita](../../guide/audit-e-tracciabilita.md): **coerente** con B. Le righe 111-113 e il
>   §5.2 descrivono già il `tx_id` come transazione dell'ultima modifica: è il codice a essere indietro;
> * [automazione-db](../../guide/automazione-db.md): **coerente** («a ogni riga inserita/modificata»);
> * [tx_id_implementation_guide](../../guide/tx_id_implementation_guide.md): **guida indietro** dopo il
>   giro. La «Fase 0» dice che con `NEW.tx_id` valorizzato il trigger esce subito: su un `UPDATE` non sarà più
>   vero quando il valore è quello vecchio. Si aggiorna nello stesso giro del BB;
> * [generazione-cliente](../../guide/generazione-cliente.md): **coerente**, nomina il trigger e basta.

## 1. Il caso

Su un `UPDATE` che non scrive `tx_id`, `NEW.tx_id` è il valore vecchio. `dbops.trgfn_tx_id_managed` lo
trova valorizzato ed esce subito (uscita anticipata, `work-done/2026/brief-db-tx-id-uscita-anticipata.md`).
La riga tiene la transazione in cui è **nata**, mentre `data_update` e `user_update` dicono l'ultima
modifica. Provato sullo scratch il 2026-11-29: una pratica aggiornata nella transazione 2 tiene il `tx_id`
della 1. Era così anche prima dell'uscita anticipata: la `COALESCE` finale teneva il valore vecchio.

Nessuna decisione l'aveva scelto. Chi se n'è accorto ci ha girato intorno:

* il giornale pratiche copiava il `tx_id` della riga aggiornata, e legava gli eventi alla transazione di
  nascita. Corretto da `20261128-28`;
* `dbops.fn_idempotency_prenota` e `IdempotencyStore` (backend) scrivono `tx_id = NULL` nel loro `UPDATE`
  apposta, perché il trigger riassegni l'id corrente;
* la guida dell'audit indaga un'anomalia partendo da `data_update`, `user_update` e `tx_id` come «l'ultima
  modifica»: oggi il terzo porta alla nascita.

## 2. Il modello deciso (D-2 strada B, Tid 2026-11-29)

**Il `tx_id` di una riga è la transazione della sua ultima scrittura**, come `data_update` e `user_update`.

* `INSERT`: come oggi. Un `tx_id` passato dal chiamante si tiene; se manca, l'id di sessione registrato.
* `UPDATE` che **non cambia** `tx_id` (`NEW.tx_id IS NOT DISTINCT FROM OLD.tx_id`): il trigger riassegna l'id
  della transazione in corso, con la stessa regola del ramo `NULL` (registro, bypass, sentinella).
* `UPDATE` che scrive un `tx_id` **diverso** dal vecchio: si tiene, come oggi (chi lo scrive esplicito sa
  quale transazione dichiara).

## 3. Che cosa non cambia

* Lo storico: le shadow assegnano il loro `tx_id` all'`INSERT` della versione, già giusto. Lo snapshot
  (`jsonb` della riga) porta il `tx_id` della riga: con B, nella versione nuova sarà quello della modifica.
  Il trigger `tx_id` della sorgente (`trg_<t>_gen_tx_id_ins_upd`) ordina prima di `trg_<t>_z90_storico_*`,
  ma va verificato su tutte le tabelle (§6).
* Il giornale pratiche: da `20261128-28` le sue righe nascono da `INSERT` senza `tx_id`.

## 4. Chi legge il `tx_id` contando sulla nascita

### 4.1 Lato DB (da censire nell'analisi)

La proprietà che si ritira: **«il `tx_id` di una riga è quello della transazione che l'ha creata»**. Si
cercano nel corpo vivo delle funzioni, nelle viste e nei pgTAP le letture di `tx_id` di una tabella
operativa: le join fra il `tx_id` di due tabelle, le ricerche «le righe di questa transazione», i confronti
col registro. Noti oggi:

* `dbops.fn_idempotency_prenota`: il `tx_id = NULL` diventa superfluo, si può togliere o lasciare;
* il giornale trasversale (`script.vw_giornale_entita` e le sue sorgenti) e la ricerca per `tx_id` di
  `vendite_repository` (`tx_id = %s OR correlation_id = %s`): con B una riga aggiornata dopo **non** si
  trova più cercando la transazione che l'aveva creata. Va deciso se è giusto (D-4).

### 4.2 Lato applicativo (richiesta al team BE/FE)

Censisci i lettori del `tx_id` di una tabella operativa che contano su «è la transazione di nascita della
riga»: un filtro per `tx_id`, un deep-link (`?tx_id=` dal registro degli errori al giornale trasversale),
una correlazione con il `request_log`. File noti, l'elenco non è chiuso: `apps/core/services/idempotency_store.py`,
`apps/vendite/db/vendite_repository.py` (ricerca del giornale trasversale), `apps/core/db/dbops_repository.py`,
`frontend/src/amministrazione/views/ErrorLogListView.vue`, `frontend/src/vendite/views/GiornaleListView.vue`.

## 5. Decisioni attese da Tid

* **D-3 — Il costo su ogni `UPDATE`.** Oggi un `UPDATE` non paga niente (esce in testa). Con B ogni `UPDATE`
  che non cambia `tx_id` rifà la lettura di `config.parameters` e del registro. Strade: accettarlo; oppure
  leggere bypass e registro una volta per transazione (una GUC di sessione «già verificato»), da progettare.
* **D-4 — La ricerca per transazione.** Con B «le righe di questa transazione» vuol dire «le righe la cui
  ultima scrittura è di questa transazione». Per trovare anche le righe nate lì e cambiate dopo si passa dallo
  storico. È ciò che si vuole dal giornale trasversale e dal deep-link degli errori?

E un vincolo da rispettare, non da decidere: la sessione remota del canale di log ha permessi sul solo
schema `dbops`, ed è il motivo dell'uscita anticipata. Le sue scritture sono `INSERT` col `tx_id` già dato,
che restano sul ramo dell'uscita; se ne fa anche di `UPDATE`, il ramo nuovo non deve toccare `config` o
`script` da quella sessione. Si verifica nell'analisi.

## 6. Le prove previste

* pgTAP sul BB con tre transazioni simulate: id registrati in `dbops.transaction_ids` e pubblicati a turno
  nella GUC `dbops.tx_id` (come `pratiche/test-giornale-tx-id-via-unica`), quindi verde anche in CI:
  `INSERT` nella 1, `UPDATE` nella 2 → la riga porta la 2; `UPDATE` con un `tx_id` esplicito diverso → lo
  tiene; bypass acceso e GUC non registrata → la sentinella, come oggi;
* l'ordine dei trigger: su ogni tabella con storico, il trigger `tx_id` scatta prima di quello dello storico
  (forma, `COLLATE "C"` sui `tgname`);
* il censimento del §4.1 come elenco nel brief, ciascun lettore con l'esito;
* `dbops/test-tx-id-coerenza-non-registrato` e i test dell'uscita anticipata, riletti: chi asserisce «il
  valore fornito è conservato tale e quale» su un `UPDATE` va riscritto nello stesso giro.
