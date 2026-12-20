## 📘 Documentazione Concettuale – Funzione `script.fn_check_prezzi_autorizzati`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_check_preventivo_emettibile](/dbzero/script/funzioni/fn_check_preventivo_emettibile) — preventivo, verso l'emissione
> * [script.fn_check_preventivo_accettabile](/dbzero/script/funzioni/fn_check_preventivo_accettabile) — preventivo, verso l'accettazione
> * [vendite.trgfn_contratti_guard_transizione_stato](/dbzero/vendite/funzioni/trgfn_contratti_guard_transizione_stato) — contratto, verso l'attivazione
> * [vendite.trgfn_offerte_commerciali_guard_transizione](/dbzero/vendite/funzioni/trgfn_offerte_commerciali_guard_transizione) — offerta, verso l'emissione e l'accettazione
> * [vendite.trgfn_ordini_guard_transizione](/dbzero/vendite/funzioni/trgfn_ordini_guard_transizione) — ordine, solo dalla bozza alla conferma
> * [script.fn_check_ddt_emittibile](/dbzero/script/funzioni/fn_check_ddt_emittibile) — DDT, verso l'emissione, solo se la causale vende
> * [script.fn_available_actions_contratto](/dbzero/script/funzioni/fn_available_actions_contratto) — spegne «Attiva» con gli stessi motivi
> * [script.fn_available_actions_offerta](/dbzero/script/funzioni/fn_available_actions_offerta) — spegne i pulsanti dell'offerta
> * [script.fn_available_actions_ordine](/dbzero/script/funzioni/fn_available_actions_ordine) — spegne «Conferma»
> * [script.fn_check_prezzi_in_attesa](/dbzero/script/funzioni/fn_check_prezzi_in_attesa) — il solo «in attesa», per le revisioni
> * [script.trgfn_righe_guard_pending](/dbzero/script/funzioni/trgfn_righe_guard_pending) — il guard che resta sulla singola riga
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — il prezzo fuori listino e la sua approvazione
> * [Gestione preventivi](/guide/gestione-preventivi) — i prezzi in attesa e rifiutati sul preventivo

---

### 🎯 Scopo Principale

Dice se un documento di vendita contiene un prezzo che nessuno ha autorizzato, in attesa di
approvazione o rifiutato, su righe o componenti di kit attivi. È il predicato comune ai cinque
documenti: quando chiederlo lo decide ciascun documento.

Un prezzo fuori listino chiede un'approvazione: la riga (o il componente di un kit) passa in
**attesa** (`PENDING`), e il responsabile lo **approva** (`APPROVED`) o lo **rifiuta**
(`REJECTED`). Finché il prezzo è in attesa, o se è stato rifiutato, nessuno lo ha autorizzato: il
documento non esce dalla bozza e non diventa un impegno accettato. L'annullamento resta sempre
possibile.

---

### ⭐ Il predicato sta qui, la politica nel documento

La funzione dice **che cosa** c'è di non autorizzato. **Quando** chiederlo lo decide ciascun
documento, dal suo guard o dalla sua check:

* il **preventivo** lo chiede verso l'emissione e verso l'accettazione, dalle sue due check;
* il **contratto** lo chiede verso l'attivazione;
* l'**offerta** lo chiede verso l'emissione e l'accettazione, ma non sul rientro dallo stato di
  superamento (il padre che torna vivo quando si annulla la revisione): bloccarlo fermerebbe
  l'annullamento della revisione;
* l'**ordine** lo chiede solo dalla bozza: il rientro automatico in conferma, quando l'evasione
  torna indietro, non conferma niente di nuovo;
* il **DDT** lo chiede solo se la causale vende: un conto visione non produce valore.

In ogni documento il guard che solleva e la funzione che spegne il pulsante leggono questa stessa
funzione: il pulsante e il database non possono dissentire.

---

### Il rifiutato blocca come l'in attesa

Sono tutti e due prezzi non autorizzati. Il prezzo rifiutato si corregge sulla riga, e da lì il
documento torna a poter uscire.

---

### ⚠️ Contano solo righe e componenti attivi

Le righe e i componenti spenti (`attivo = false`) non contano: un componente rifiutato e poi tolto
dal documento resta rifiutato per sempre, e contarlo bloccherebbe il documento senza rimedio. Un
componente conta solo se è attivo lui **e** la sua riga.

---

### Il documento si indica con la sua tabella di testata

| Testata | Dove sta lo stato del prezzo |
| --- | --- |
| `vendite.preventivi` | righe e componenti |
| `vendite.contratti` | righe e componenti |
| `vendite.offerte_commerciali` | eccezioni e loro componenti |
| `vendite.ordini` | solo componenti |
| `vendite.ddt` | solo componenti |

Un nome sbagliato fallisce già alla conversione della tabella. Una testata che la funzione non
conosce è un **errore**, non un «niente da dire»: un elenco vuoto farebbe passare tutto in
silenzio. Lo stesso vale per un documento senza id.

---

### I motivi, nell'ordine in cui li nomina

Prima l'in attesa (si aspetta), poi il rifiutato (si corregge).

| `reason` | Codice | `reason_key` |
| --- | --- | --- |
| `PREZZO_PENDENTE` | `E_DOC_PREZZO_PENDENTE` | `common.azione_reason.prezzo_pendente` |
| `PREZZO_RIFIUTATO` | `E_DOC_PREZZO_RIFIUTATO` | `common.azione_reason.prezzo_rifiutato` |

Nella frase va il **conteggio** dei prezzi; il dettaglio porta lo stesso conteggio e la **prima**
riga (e componente) nell'ordine del documento, per chi diagnostica. Nella frase non va una riga:
le righe di preventivo e le eccezioni d'offerta non hanno un numero di riga da mostrare.

Codici e `reason_key` sono scritti letterali, un motivo per blocco: il censimento dei codici delle
check e il controllo delle chiavi di traduzione li riconoscono solo in quella forma.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — documento senza id, o testata che la funzione non conosce.

---

### Test

* `db/pgtap/script/test-fn-check-prezzi-autorizzati-v1.sql` — il predicato e i suoi consumatori
  nei cinque documenti.
* `db/pgtap/vendite/test-preventivi-approvazione-prezzo.sql` — l'approvazione del prezzo sul
  preventivo.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — chi solleva il primo motivo.

---

### Note di migrazione

* 2026-09-24 — nasce per mettere in una sede sola una domanda scritta in cinque posti, ognuno con un
  pezzo diverso: il preventivo guardava solo l'accettazione, il contratto solo i componenti,
  offerta e ordine niente, e il rifiutato non lo guardava nessuno. Il vecchio trigger del
  preventivo contava anche le righe spente: la differenza è voluta.

---

{% include-markdown "signature-core.md" %}
