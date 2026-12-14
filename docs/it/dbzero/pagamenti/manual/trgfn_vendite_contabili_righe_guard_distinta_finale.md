## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_vendite_contabili_righe_guard_distinta_finale`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la tabella che custodisce
> * [pagamenti.vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati) — `is_final`, `righe_lavorabili` e `is_registrata` della distinta
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — `is_postabile`, la domanda «è pronta?»
>
> Approfondimento funzioni:
>
> * [pagamenti.trgfn_vendite_contabili_guard_chiusura](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_chiusura) — la porta d'uscita, gemella di questa
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — il rimedio a una riga registrata
> * [pagamenti.fn_chiudi_scartata](/dbzero/pagamenti/funzioni/fn_chiudi_scartata) — l'unica scrittura ammessa sotto una distinta registrata
> * [pagamenti.trgfn_vendite_contabili_righe_guard_colonne_verbo](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_colonne_verbo) — chi scrive l'esito dello scarto, e una volta sola
> * [pagamenti.trgfn_vendite_contabili_righe_guard_contenuto](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_contenuto) — la sede di `DELETE` e disattivazione
> * [script.fn_check_riga_contabile_eliminabile](/dbzero/script/funzioni/fn_check_riga_contabile_eliminabile) — i motivi `DISTINTA_ANNULLATA` e `DISTINTA_FINALE` sul cestino
> * [pagamenti.trgfn_vendite_contabili_guard_validazione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_validazione) — perché una distinta non manuale non va in `ANNULLATA`
> * [pagamenti.fn_get_saldo_fattura_contabili](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura_contabili) — il saldo che esclude le distinte finali
> * [script.fn_get_contabile_stato_origine](/dbzero/script/funzioni/fn_get_contabile_stato_origine) — lo stato della distinta, letto fuori dalla row security
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — «Sotto una distinta chiusa o annullata le righe si leggono soltanto»

---

### 🎯 Scopo Principale

Impedisce che una riga contabile finisca, o **torni utile**, sotto una distinta in stato
**finale** (`CHIUSA` o `ANNULLATA`), e **ferma** le righe che stanno già sotto una distinta
finale: sotto la registrata ogni riga ha avuto il suo esito, sotto l'annullata il documento non
è mai successo.

---

### 🔴 Il difetto, in tre negazioni

Una riga utile appesa sotto una distinta finale:

* **non entra** nel saldo contabile: la funzione che lo calcola esclude le righe la cui distinta
  è finale;
* **non entra** nel saldo movimenti: non è registrata;
* **non verrà mai registrata**: la registrazione parte dalla distinta.

È **denaro dichiarato che non compare da nessuna parte**. E la differenza fra il residuo e la
copertura la legge come «manca copertura»: il **fondo fattura si rigenera**.

---

### Quattro mosse d'ingresso, e chiuderne una sola non serve

Sotto una distinta finale una riga può diventare un problema in quattro modi:

1. **nascendoci** (inserimento di una riga attiva);
2. essendo **riattivata** (`attivo` da falso a vero);
3. essendo **spostata** lì da un'altra distinta;
4. **diventandoci pronta da registrare** (stato `is_postabile`), restando dov'è.

Le quattro guardano la distinta d'**arrivo**, e rifiutano con `E_RIGA_CONTABILE_DISTINTA_FINALE`.
La quarta non ha porte, e oggi la precede la quinta: le due finali hanno le righe ferme, e ogni
cambio di stato sotto di loro è già rifiutato. Resta la difesa per uno stato finale che
lasciasse le righe lavorabili.

ℹ️ La domanda *«questo stato è pronto da registrare?»* si fa al **catalogo** (`is_postabile`),
non a un elenco di stati scritto dentro il guard.

---

### ⭐ La quinta mossa: sotto una distinta finale le righe non si toccano

La quinta mossa si valuta **per prima**, su **ogni** aggiornamento: se la distinta dove la riga
**sta** (quella di partenza) non ha le righe lavorabili (`righe_lavorabili` falsa sul catalogo:
`CHIUSA` e `ANNULLATA`), l'aggiornamento è rifiutato. Vale per un cambio di stato (anche verso
sospesa o scartata), per la correzione di un dato, per la riattivazione e per lo spostamento
**fuori**: le quattro mosse guardano l'arrivo, e tirare una riga fuori non lo vedrebbero.

Le due finali per le righe dicono la stessa cosa, per il registro l'opposto, e il codice lo
distingue (`is_registrata` sul catalogo):

| Sotto una… | Codice | Perché, e che cosa si fa |
| --- | --- | --- |
| `CHIUSA` (registrata) | `E_RIGA_CONTABILE_DISTINTA_REGISTRATA` | ogni riga ha avuto il suo esito (`POSTATA`, `DA_ATTRIBUIRE`, `SCARTATA`); un errore si rimedia col ripensamento ([fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe)), che lascia la riga com'è |
| `ANNULLATA` | `E_RIGA_CONTABILE_DISTINTA_ANNULLATA` | la distinta non è mai successa: quel denaro, per il registro, non è mai arrivato, e non c'è niente da fare |

* ℹ️ Il `DELETE` e la disattivazione hanno la loro sede nel
  [guard del contenuto](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_contenuto),
  che chiama la check dell'eliminazione: il cestino si spegne col perché, e il rifiuto dice la
  stessa cosa.
* ⭐ Perché nessun giro di sistema ci sbatta contro, una distinta **non manuale** non va in
  `ANNULLATA` ([guard di validazione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_validazione)).
  Il sync dei fondi non tocca le righe sotto una distinta registrata.

---

### ⭐ Una porta sola: l'esito dello scarto

Sotto la distinta **registrata** c'è un'unica scrittura ammessa: il proprietario della tabella
([script.fn_is_proprietario_tabella](/dbzero/script/funzioni/fn_is_proprietario_tabella)), cioè
un verbo `SECURITY DEFINER` (oggi [fn_chiudi_scartata](/dbzero/pagamenti/funzioni/fn_chiudi_scartata)),
che cambia **solo** le colonne dell'esito dello scarto. Il controllo è sull'intera riga: tolte
quelle colonne e le colonne di `script.fn_colonne_fuori_confronto`, la riga dev'essere identica.
Così una colonna nuova cade nel rifiuto, non nel silenzio.

Chi scrive l'esito, su quale riga e una volta sola, lo dice
[trgfn_vendite_contabili_righe_guard_colonne_verbo](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_colonne_verbo).
Sotto l'annullata non c'è porta.

---

### ⚠️ Non blocca la registrazione

La registrazione muove le righe mentre la distinta è ancora `VALIDATA`, e la porta a `CHIUSA`
solo alla fine, nella stessa istruzione che scrive la conferma: la quinta mossa non la incontra.

---

### Le porte sono due

Questa è la porta d'**ingresso**. La porta d'**uscita**, cioè *chiudere* una distinta che ha
ancora righe da registrare, la chiude
[pagamenti.trgfn_vendite_contabili_guard_chiusura](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_chiusura).

---

### 🔴 Lo stato della distinta si legge fuori dalla row security

Una riga contabile si vede per due strade: dall'emittente della distinta oppure da quello della
fattura. La riga «mista» (sulla distinta di un'azienda, abbinata alla fattura di un'altra) la
vede e la scrive anche chi lavora per l'azienda della fattura, che la distinta **non la vede**.

Per questo il guard chiede lo stato della distinta a
[script.fn_get_contabile_stato_origine](/dbzero/script/funzioni/fn_get_contabile_stato_origine),
che legge fuori dalla row security. Letta sotto RLS, per quell'operatore la distinta non ci
sarebbe, e il guard lascerebbe passare.

⚠️ Il **numero** della distinta, che serve solo al messaggio, resta letto sotto la row security:
chi non vede la distinta ne legge l'id, non il codice.

---

### Codici errore

* `E_RIGA_CONTABILE_DISTINTA_REGISTRATA` — la quinta mossa: un aggiornamento di una riga che sta
  sotto una distinta registrata, fuori dalla porta dell'esito.
* `E_RIGA_CONTABILE_DISTINTA_ANNULLATA` — la quinta mossa: un aggiornamento di una riga che sta
  sotto una distinta annullata.
* `E_RIGA_CONTABILE_DISTINTA_FINALE` — le quattro mosse d'ingresso sotto una distinta chiusa o
  annullata.

---

### Test

* `db/pgtap/pagamenti/test-righe-distinta-annullata-congelate-v1.sql` — la quinta mossa sotto
  l'annullata (sospendere, scartare, correggere il motivo, spostare fuori: tutto rifiutato, la
  riga resta com'era) e sotto la chiusa (la riga registrata non cambia stato, il motivo non si
  corregge: `E_RIGA_CONTABILE_DISTINTA_REGISTRATA`); le quattro mosse d'ingresso rispondono
  `E_RIGA_CONTABILE_DISTINTA_FINALE`.
* `db/pgtap/pagamenti/test-fn-posta-contabile.sql` — sotto la distinta appena registrata una
  riga non cambia stato.
* `db/pgtap/pagamenti/test-ripensamento-righe-v1.sql` — la porta dell'esito: la scartata si
  chiude sotto la distinta registrata.
* `db/pgtap/pagamenti/test-righe-contabili-guard-dati.sql` — una riga non si aggiunge e non si
  sposta sotto una distinta chiusa.
* `db/pgtap/pagamenti/test-righe-contabili-eliminazione-v1.sql` — l'ordine col guard del
  contenuto sotto una distinta finale.
* `db/pgtap/pagamenti/test-righe-guard-distinta-vista-dalla-fattura-v1.sql` — la riga mista
  vista dalla fattura: chi non vede la distinta riceve lo stesso rifiuto di chi la vede, e il
  messaggio non mostra il numero della distinta.

---

### Note di migrazione

* 2026-08-21 — nasce come porta d'ingresso delle righe sotto una distinta finale, con le prime tre mosse.
* 2026-08-22 — la quarta mossa, nata con la madre del posting: fino ad allora una
  distinta si chiudeva a mano, e chi la chiudeva sapeva che cosa ci lasciava dentro.
* 2026-09-18 — la quarta mossa prende la porta della registrazione tardiva.
* 2026-09-30 — la quinta mossa e il codice `E_RIGA_CONTABILE_DISTINTA_ANNULLATA`, allora per la
  sola annullata: sotto la chiusa le righe si sospendevano, si scartavano e si riprendevano.
* 2026-11-03 — lo stato della distinta si legge fuori dalla row security. Prima il guard lo
  leggeva con i diritti di chi scrive, e la riga vista dalla fattura passava senza controllo.
* 2026-11-25 — la porta della tardiva chiede anche il proprietario.
* 2026-12-14 — revisione pagamenti, giro 2b: la `CHIUSA` perde `righe_lavorabili`, e la quinta
  mossa ferma anche le righe registrate, col codice nuovo `E_RIGA_CONTABILE_DISTINTA_REGISTRATA`;
  nasce la porta dell'esito dello scarto. La porta della registrazione tardiva (GUC
  `app.registrazione_tardiva_riga_id`) esce col suo verbo `fn_posta_riga_tardiva`.

---

{% include-markdown "signature-core.md" %}
