## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_posta_riga_tardiva`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga sospesa che registra
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — dove nasce il movimento
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta già registrata, che resta com'è
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_posta_contabile](/dbzero/pagamenti/funzioni/fn_posta_contabile) — la gemella, che registra una distinta intera
> * [pagamenti.fn_crea_distinta_correzione](/dbzero/pagamenti/funzioni/fn_crea_distinta_correzione) — la correzione, che copia le righe registrate fino a quel momento
> * [pagamenti.trgfn_vendite_contabili_righe_guard_distinta_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_distinta_finale) — la quarta mossa, e la sua porta
> * [pagamenti.trgfn_vendite_contabili_righe_guard_rata](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_rata) — coerenza e capienza della rata, col doppio tempo
> * [pagamenti.trgfn_vendite_contabili_righe_guard_stato_dati](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_stato_dati) — i dati che l'abbinamento pretende
> * [pagamenti.trgfn_vendite_contabili_righe_guard_transizione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_transizione) — la matrice degli stati della riga
> * [pagamenti.trgfn_vendite_movimenti_sync_contabile_from_riga](/dbzero/pagamenti/funzioni/trgfn_vendite_movimenti_sync_contabile_from_riga) — il mirror che deriva i riferimenti del movimento dalla riga
> * [script.fn_guard_azione](/dbzero/script/funzioni/fn_guard_azione) — il permesso in prima riga
> * [script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope) — il perimetro dell'operatore
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — «Chi resta indietro: la registrazione tardiva»

---

### 🎯 Scopo Principale

Registra in ritardo una riga contabile rimasta `SOSPESA` sotto una distinta già
registrata: la abbina — fattura, cliente, rata facoltativa, forzatura a due tempi — e la
registra nello stesso gesto. Movimento scritto, riga a `POSTATA`, distinta che **resta
`CHIUSA`** senza toccare la sua conferma.

È la strada del «resto» (*«registra il pronto, lascia lì il resto»*). Senza di lei il resto
non ne avrebbe: sotto una `CHIUSA` la quarta mossa rifiuta a qualunque riga di diventare
pronta, la correzione salta le righe non registrate, nessun verbo la sposta altrove, e una
sospesa potrebbe solo restare, o oscillare con `SCARTATA`. *Il buco è la somma di tre
decisioni giuste prese in momenti diversi.*

---

### ⛔ È una decisione di una persona, mai un job

La chiama solo il verbo del backend che registra una riga — dalla coda «Sospese» quando la
distinta è registrata («Abbina e registra») e dal drawer di una distinta chiusa — con
lo **stesso permesso della registrazione** (`registra_distinta`): muove denaro. La tardiva è
una **decisione** di chi ha identificato quel denaro, e nessun processo automatico la prende al
suo posto.

---

### 🔐 Il permesso e il perimetro

La funzione è `SECURITY DEFINER`. Nella prima riga legge l'utente di sessione e gli chiede
`registra_distinta` con `script.fn_guard_azione`: la stessa azione dell'endpoint. Chi non ce
l'ha riceve `E_PERMESSO_NEGATO`, e niente è scritto.

Girando come proprietario, la funzione è fuori dalla row security: il perimetro lo rimette lei,
**una volta, all'ingresso**, e le scritture che seguono riguardano solo quella riga.

* La riga segue la sua **distinta**: la distinta dev'essere nel perimetro di chi agisce. Se
  non lo è, la riga «non c'è» (`E_RIGA_CONTABILE_NON_TROVATA`), con la stessa risposta di una
  riga inesistente.
* La **fattura** su cui la si registra dev'essere nel perimetro (`E_SCOPE_EMITTENTE`): il
  movimento non nasce su un'azienda d'altri.

Sotto restano i guard di scope della riga e del movimento
([trgfn_guard_emittente_scope](/dbzero/script/funzioni/trgfn_guard_emittente_scope)); quello
del movimento gira dopo il mirror, che gli consegna la fattura.

---

### ⭐ Passa da `ABBINATA`, e alla quarta mossa si presenta

La funzione non porta la riga da `SOSPESA` a `POSTATA` in un colpo. La porta prima
ad **`ABBINATA`** con la destinazione, così girano **tutti** i guard dell'abbinamento normale:
la transizione (`SOSPESA → ABBINATA` è in matrice), i dati (fattura e cliente), la **rata** —
coerenza, e capienza col doppio tempo: il primo tentativo senza forzatura riceve
`E_RIGA_CONTABILE_CAPIENZA_SUPERATA` con la richiesta di conferma, il secondo passa con la
forzatura — e lo scope.

Alla **quarta mossa** del guard sulla distinta finale, che rifiuterebbe l'ingresso in uno
stato pronto sotto una `CHIUSA`, si **presenta** con un'impostazione valida per la sola
transazione, `app.registrazione_tardiva_riga_id`, che porta l'id della riga: il guard
apre **solo** per quella riga, **solo** in quella transazione, **solo** nel ramo del cambio di
stato, e **solo se chi scrive è il proprietario** della tabella: dentro la funzione sì,
per l'applicazione mai, nemmeno se accende la GUC da sé. La funzione la spegne all'ingresso,
e la **richiude prima di uscire**: dopo il ritorno nessun'altra scrittura della stessa
transazione la trova aperta. In errore la riporta indietro l'annullamento della transazione (o del
savepoint del chiamante): una GUC locale torna al valore di prima, senza un blocco che la svuoti.

Poi il **movimento**, poi **`POSTATA`**: istruzioni separate sulla stessa riga, come nella
registrazione della distinta, così ognuna vede ciò che la precedente ha scritto.

---

### Perché così e non altrimenti

| Alternativa | Perché no |
| --- | --- |
| ricreare la riga in una distinta «di recupero» | raddoppia l'euro: una scartata il giorno 1, una nuova il giorno 30, più un legame per non contarla due volte |
| allentare la quarta mossa (`ABBINATA` ammessa sotto `CHIUSA`, poi «Registra riga») | riapre esattamente il caso che la mossa chiude: una riga «in lavorazione» nei saldi che aspetta qualcuno |
| `SOSPESA → POSTATA` diretta in matrice | salta il guard della capienza, che gira solo entrando in uno stato pronto |

---

### Il movimento è di oggi, la distinta resta quella di ieri

La data effettiva del movimento è la data di pagamento della riga, o, se manca, la data
contabile della distinta; la data contabile è quella della distinta; **data di registrazione
e data di contabilizzazione sono il giorno operativo**: il giorno della registrazione della
distinta resta in `data_conferma`, quello del movimento tardivo nelle sue date. Il movimento
della registrazione intera, invece, porta la data di registrazione della distinta, cioè quella
fissata quando è nata. Il `meta` porta l'origine `POSTING_TARDIVO`, che
nel giornale lo distingue dal `POSTING` della distinta. Fattura, cliente, distinta e rata non
si scrivono sul movimento: li deriva dalla riga il mirror, che a quel punto li ha.

La distinta **non cambia**: stato, `data_conferma` e `user_conferma` restano quelli della
prima registrazione. La **quadratura del giorno regge**: la riga era già contata, perché la
quadratura conta tutte le righe attive, sospese comprese. Chi ha registrato tardi sta
sull'audit del movimento.

---

### ⛔ Nessun «niente da registrare»

A differenza della registrazione della distinta, una tardiva su una riga che non si può
registrare è un **rifiuto**, non un esito: chi preme ha identificato quel denaro, e *«non ho
fatto niente»* detto con una risposta positiva sarebbe una bugia.

La forzatura senza motivo è **ammessa**, come sull'abbinamento normale.

---

### ⚠️ Che cosa oggi non copre

* **Una distinta già corretta accetta ancora la tardiva.** La funzione blocca la sola riga e
  non chiede se la distinta ha già una correzione. La correzione ha copiato le righe registrate
  fino a quel momento, e una distinta se ne può avere una sola: il movimento tardivo, scritto
  dopo o in corsa con la correzione, non lo corregge più nessuna correzione guidata.

---

### Codici errore

* `E_PAGAMENTI_CHIAMATA_NON_VALIDA` — riga o fattura nulle o non positive, cliente o rata non
  positivi: un chiamante rotto, perché il backend valida il form prima (tecnico). Il cliente
  mancante **non** è un rifiuto di qui: risponde il guard sui dati entrando in `ABBINATA`,
  col campo da accendere.
* `E_PERMESSO_NEGATO` — chi agisce non ha `registra_distinta`, o non c'è un utente in
  sessione.
* `E_RIGA_CONTABILE_NON_TROVATA` — la riga non esiste, o la sua distinta è fuori dal
  perimetro di chi agisce: senza dire quale dei due.
* `E_SCOPE_EMITTENTE` — la fattura su cui registrarla è fuori dal perimetro.
* `E_RIGA_CONTABILE_TARDIVA_STATO` — la riga non è attiva o non è `SOSPESA`: da `SCARTATA`
  si passa prima da «Riprendi»; da `POSTATA` il movimento c'è già.
* `E_RIGA_CONTABILE_TARDIVA_DISTINTA_NON_REGISTRATA` — la distinta non è registrata (finale
  **e** con la conferma scritta): annullata, chiusa senza registrazione, o ancora aperta. Per
  quella c'è il giro normale.
* `E_RIGA_CONTABILE_CAPIENZA_SUPERATA`, `E_RIGA_CONTABILE_RATA_INCOERENTE`,
  `E_RIGA_CONTABILE_ABBINAMENTO_INCOMPLETO` — dai guard dell'abbinamento, come sul giro
  normale.
* `E_CONTABILE_STATO_NON_CONFIGURATO` — manca a catalogo `ABBINATA` o `POSTATA` (tecnico).

---

### Test

`db/pgtap/pagamenti/test-posta-riga-tardiva-v1.sql` — il caso buono con i suoi invarianti
(movimento, riga, distinta invariata, somma invariata, saldo della rata), il doppio tempo
della capienza, i rifiuti, e la **porta**: un aggiornamento a mano resta rifiutato,
l'impostazione con un altro id non apre, dopo la funzione è vuota.

`db/pgtap/pagamenti/test-porta-registrazione-tardiva-v1.sql` — il permesso, la porta col
valore giusto scritta dall'applicazione (rifiutata), i due emittenti (la riga di una distinta
d'altri, la fattura d'altri), l'ordine dei guard sul movimento.

---

### Note di migrazione

* 2026-09-18 — nasce, insieme alla porta della quarta mossa.
* 2026-11-25 — `SECURITY DEFINER` col permesso e il perimetro all'ingresso; la porta chiede
  anche il proprietario.

---

{% include-markdown "signature-core.md" %}
