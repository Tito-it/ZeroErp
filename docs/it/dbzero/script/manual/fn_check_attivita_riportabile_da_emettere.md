## 📘 Documentazione Concettuale – Funzione `script.fn_check_attivita_riportabile_da_emettere`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — le attività da riportare, col lucchetto e il marchio del giro
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — la riga di commessa, col suo stato di emissione
>
> Approfondimento viste:
>
> * [vendite.vw_lotti_fase](/dbzero/vendite/views/vw_lotti_fase) — dice se il lotto del marchio è ancora in gioco
> * [vendite.vw_dash_competenza_attivita](/dbzero/vendite/views/vw_dash_competenza_attivita) — la lista, che risponde alla stessa domanda con `motivo_non_fatturata`
>
> Approfondimento funzioni:
>
> * [vendite.fn_riporta_attivita_da_emettere](/dbzero/vendite/funzioni/fn_riporta_attivita_da_emettere) — il verbo che la chiama e rifiuta col primo motivo
> * [vendite.fn_libera_attivita_fatturabili](/dbzero/vendite/funzioni/fn_libera_attivita_fatturabili) — la primitiva che il verbo usa per riallineare attività e riga
> * [vendite.fn_lotto_da_emit_batch](/dbzero/vendite/funzioni/fn_lotto_da_emit_batch) — dal marchio al lotto
> * [vendite.trgfn_attivita_fatturabili_guard_fatturato](/dbzero/vendite/funzioni/trgfn_attivita_fatturabili_guard_fatturato) — la rete di riga sotto il motivo 2
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — dalla commessa alle attività fatturabili, e il giro dei lotti

---

### 🎯 Scopo Principale

Elenca i motivi che impediscono di riportare «da emettere» un insieme di attività fatturabili; se si può fare su tutte,
risponde con un elenco vuoto.

La risposta serve al verbo che riporta le attività, che rifiuta col primo motivo, e al backend, che mostra i motivi
invece di far scoprire il vincolo sbagliando. La funzione non scrive e non solleva errori di dominio.

La lista delle attività della competenza (`vendite.vw_dash_competenza_attivita`) risponde alla stessa domanda con la sua
colonna `motivo_non_fatturata`, scritta a parte: un test tiene attaccate le due risposte, perché se divergessero la
lista proporrebbe il verbo su righe che poi rifiuta, o lo nasconderebbe su righe che accetterebbe.

---

### Che cosa si può riportare

Un'attività si riporta «da emettere» quando un giro di fatturazione l'ha presa e l'ha lasciata a metà, senza metterla in
nessuna fattura. I casi sono due:

* l'attività è ancora **lucchettata**, ma il giro che la lucchettava ha dichiarato di aver finito;
* l'attività è **libera**, ma la sua riga di commessa è ancora `EMESSA` e il lotto del suo marchio non è più in gioco, o
  il marchio non c'è. È una divergenza fra i due livelli: il pull non la vede perché la riga è `EMESSA`, e un lotto
  nuovo non trova il suo marchio. Nessun giro la riprende, e il verbo la riallinea con
  `vendite.fn_libera_attivita_fatturabili`.

Il perimetro non usa la colonna `fatturato`, che è generata: si legge dal legame con la riga di fattura, dal lucchetto,
dallo stato di esecuzione dell'attività e dallo stato di emissione della riga di commessa.

---

### I motivi, in ordine

| Ordine | `reason` | Codice | Quando |
| --- | --- | --- | --- |
| 1 | `ATTIVITA_NON_TROVATA` | `E_ATTIVITA_FATTURABILE_NON_TROVATA` | l'attività non esiste o chi chiede non la vede |
| 2 | `ATTIVITA_IN_FATTURA` | `E_ATTIVITA_ANCORA_IN_FATTURA` | l'attività è ancora agganciata a una riga di fattura |
| 3 | `ATTIVITA_GIA_DISPONIBILE` | `E_ATTIVITA_GIA_DA_EMETTERE` | l'attività è libera e la riga di commessa non è `EMESSA`: è già in coda, il prossimo giro la prende |
| 4 | `ATTIVITA_EMESSA_IN_GIRO_VIVO` | `E_ATTIVITA_IN_LAVORAZIONE` | l'attività è libera, la riga è `EMESSA` e il marchio è di un lotto ancora in gioco: è in transito fra il pull e la selezione |
| 5 | `ATTIVITA_IN_GIRO_VIVO` | `E_ATTIVITA_IN_LAVORAZIONE` | l'attività è lucchettata e il giro non ha finito |

⚠️ **L'ordine è il contratto**, perché il verbo solleva il primo. Il motivo del transito sta subito dopo quello della
coda: vengono tutti e due dal livello della riga di commessa.

I due motivi «in lavorazione» hanno lo stesso codice e lo stesso rimedio, aspettare che il lotto finisca: liberare
l'attività da qui la farebbe prendere da due giri. La `reason` li distingue per la diagnosi.

---

### ⛔ Il motivo 2 impedisce al verbo di scollegare una fattura viva

Un'attività dentro una fattura non si riporta «da emettere»: se la fattura va rifatta, si agisce sulla fattura. Il
trigger di riga `trgfn_attivita_fatturabili_guard_fatturato` dice la stessa cosa da un altro livello, con un codice
generico; i due non si fondono, perché il motivo qui nomina il documento e dice all'operatore che cosa stava tentando.
Se il motivo mancasse, il trigger tiene comunque.

---

### Il perimetro di chi chiede

L'attività si risolve passando per la sua riga di commessa, e tutte e due le tabelle stanno sotto le regole di
visibilità per emittente. Chi non vede l'attività la riceve come «non trovata», che dal suo punto di vista è la verità.
Un lotto fuori dal suo perimetro conta come non più in gioco: chi vede la commessa vede anche il suo lotto, perché è lo
stesso emittente.

---

### ⚠️ Il primo motivo è aggregato, gli altri sono per attività

Di un'attività che non si vede non si può dire niente che l'operatore riconosca, nemmeno la commessa: il motivo 1 dice
solo quante sono, e il rimedio, aggiornare l'elenco, è lo stesso per tutte. Per la stessa ragione non porta un
bersaglio.

Delle altre il dettaglio nomina «commessa e competenza», come l'operatore le vede sulla card, mai un id tecnico. Ogni
motivo porta anche gli id dell'attività, della commessa e, nel motivo 2, della fattura: non servono all'interfaccia, ma
al verbo, che compone da lì il bersaglio dell'errore, con in testa la commessa e poi la fattura da sistemare. Ogni
motivo porta nei `valori` ciò che riempie la frase del suo codice: il conteggio per il primo, l'etichetta di commessa e
competenza per gli altri. Il verbo solleva il primo con `script.fn_raise_primo_motivo_se_presente`, e aggiunge al
contesto il bersaglio.

---

### Codici errore

* `E_ATTIVITA_RIPORTO_SELEZIONE_VUOTA` — l'elenco delle attività è assente o vuoto. È un errore del chiamante: un
  elenco vuoto risposto come «nessun motivo» diventerebbe «zero righe riportate», indistinguibile da un'operazione
  riuscita.
* `E_ATTIVITA_FATTURABILE_NON_TROVATA`, `E_ATTIVITA_ANCORA_IN_FATTURA`, `E_ATTIVITA_GIA_DA_EMETTERE`,
  `E_ATTIVITA_IN_LAVORAZIONE` — non li solleva: sono i codici che porta nei motivi.

---

### Test

* `test-riporta-attivita-da-emettere-v1.sql` — i motivi, e che il codice nominato qui sia lo stesso che il verbo solleva
  su ogni rifiuto.
* `test-af-emessa-non-lockata-reset-e-riporto-v1.sql` — la divergenza riportabile e il transito di un giro vivo, con la
  finestra costruita dal pull vero.
* `test-motivo-non-fatturata-v1.sql` — la colonna `motivo_non_fatturata` della lista e questa funzione danno la stessa
  risposta su ogni riga.

---

### Note di migrazione

* 2026-08-26 — nasce col verbo che riporta «da emettere» le attività lasciate a metà da un giro. Il perimetro non usa
  `fatturato`, che nello stesso giro diventa una colonna generata.
* 2026-09-10 — anche `vendite.attivita_fatturabili` passa sotto le regole di visibilità per emittente; prima il
  perimetro lo dava solo il passaggio per la riga di commessa.
* 2026-09-12 — l'attività libera con la riga ancora `EMESSA` smette di essere «già disponibile»: se il lotto del marchio
  non è più in gioco è riportabile, se lo è nasce il motivo del transito.
* 2026-12-22 — i motivi portano i `valori` della frase, e il verbo solleva il primo con l'helper comune invece di
  comporre lui il messaggio.

---

{% include-markdown "signature-core.md" %}
