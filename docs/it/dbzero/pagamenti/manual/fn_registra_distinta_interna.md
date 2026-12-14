## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_registra_distinta_interna`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta che registra e chiude
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — le righe che portano nel loro stato alla registrazione
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — `codice_interno_alla_registrazione`, `ha_movimento`, `richiede_abbinamento`: dove va ogni riga
> * [pagamenti.vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati) — `is_registrabile` da dove si parte, `CHIUSA` dove si arriva
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — dove nascono i movimenti
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_posta_contabile](/dbzero/pagamenti/funzioni/fn_posta_contabile) — il verbo di chi registra una distinta
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — il verbo che registra la distinta del ripensamento
> * [script.fn_check_contabile_validabile](/dbzero/script/funzioni/fn_check_contabile_validabile) — la validazione, ripetuta sotto lucchetto
> * [pagamenti.trgfn_vendite_contabili_righe_guard_movimento](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_movimento) — perché prima i movimenti e poi gli stati
> * [pagamenti.trgfn_vendite_movimenti_sync_contabile_from_riga](/dbzero/pagamenti/funzioni/trgfn_vendite_movimenti_sync_contabile_from_riga) — il mirror che dà al movimento i riferimenti della riga
> * [pagamenti.trgfn_vendite_contabili_guard_chiusura](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_chiusura) — la chiusura che riconosce solo la registrazione
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — «Registrare è irreversibile, e dichiara la propria portata»

---

### 🎯 Scopo Principale

Il nucleo della registrazione di una distinta contabile: porta ogni riga attiva nel suo stato
alla registrazione, scrive un movimento per ogni riga abbinata o sospesa e chiude la distinta,
sempre. È comune ai due verbi che registrano,
[fn_posta_contabile](/dbzero/pagamenti/funzioni/fn_posta_contabile) e
[fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe), ed è riservato: l'applicazione
non lo esegue.

---

### ⭐ Una strada sola per registrare, senza porta propria

Il nucleo non chiede permessi, non spegne GUC e non giudica il perimetro: lo fanno i verbi che
lo chiamano, ciascuno per il suo gesto. Gira `INVOKER`, coi diritti del verbo `SECURITY DEFINER`
che lo chiama, e non ha `EXECUTE` per l'applicazione né per `PUBLIC`. Così registrare una
distinta e registrare la distinta di un ripensamento sono lo stesso lavoro, scritto una volta.

---

### L'ordine delle cose, e perché è quello

1. **si blocca la testata, poi le righe** (in ordine di id): la testata impedisce due
   registrazioni in parallelo, le righe che una riga cambi fra il conteggio e la scrittura;
2. **si controlla lo stato**: si registra solo da uno stato `is_registrabile` (oggi la
   `VALIDATA`);
3. **si ripete la validazione**
   ([script.fn_check_contabile_validabile](/dbzero/script/funzioni/fn_check_contabile_validabile)):
   righe tutte lavorate e totale dichiarato che quadra. Dopo la registrazione nessuna riga si
   lavora più, e una non lavorata resterebbe lì per sempre;
4. **si contano le due parti e si confronta la dichiarazione**, se c'è;
5. **si rifiuta parlando** se una riga che va alla fattura non dice a quale fattura e a quale
   cliente appartiene;
6. **le sospese perdono l'attribuzione provvisoria**: fattura, cliente, rata e forzatura messe
   in prova si tolgono prima del movimento, che le copia dalla riga;
7. **si scrivono i movimenti**;
8. **si portano le righe nel loro stato alla registrazione**;
9. **si scrive la conferma e si chiude**.

Tutto si controlla prima di scrivere: la registrazione non si torna indietro.

---

### ⭐ Dove va ogni riga lo dice il catalogo

Il nucleo non nomina stati di riga: legge `codice_interno_alla_registrazione` dal catalogo
[vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati), e
dello stato d'arrivo legge `richiede_abbinamento` e `ha_movimento`.

| Stato di partenza | Stato d'arrivo | Movimento |
| --- | --- | --- |
| `ABBINATA` | `POSTATA` | sulla fattura della riga |
| `SOSPESA` | `DA_ATTRIBUIRE` | senza fattura né cliente: denaro nostro, di un cliente da capire |
| `SCARTATA` | resta com'è | nessuno: il denaro non è nostro |

Le **abbinate** sono le righe il cui stato d'arrivo pretende la fattura, le **sospese** quelle il
cui stato d'arrivo non la pretende: è la stessa partizione della dichiarazione.

---

### 🔴 Due istruzioni separate: prima i movimenti, poi gli stati

La scrittura dei movimenti e il cambio di stato delle righe sono **due istruzioni**, in
quest'ordine. Il guard
[trgfn_vendite_contabili_righe_guard_movimento](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_movimento)
lascia entrare una riga in uno stato con movimento solo se il suo movimento c'è già ed è
coerente: deve vederlo, e un'istruzione unica non lo vedrebbe. Le righe sono sotto lucchetto
dall'inizio, quindi fra le due istruzioni nessun'altra sessione può cambiarle.

---

### La dichiarazione, facoltativa per il chiamante interno

Le due coppie (righe e totale delle abbinate, righe e totale delle sospese) qui sono
facoltative: tutte e quattro o nessuna. Il verbo di chi registra le passa sempre, perché per lui
sono obbligatorie; il ripensamento non le passa, perché la distinta l'ha appena composta lui.
Mezza dichiarazione è una chiamata rotta.

---

### Il movimento e le sue date

* `data_registrazione` e `data_contabilizzazione`: il **giorno operativo** in cui si registra;
* `data_contabile`: la data della distinta;
* `data_effettiva`: il giorno del pagamento della riga, o la data della distinta se manca;
* il centro di riscossione della distinta, che distingue la cassa dai centri interni;
* nel `meta`, l'origine `POSTING` e il codice della distinta.

Distinta, fattura, cliente, rata e importo il nucleo non li scrive: li copia dalla riga il
mirror
([trgfn_vendite_movimenti_sync_contabile_from_riga](/dbzero/pagamenti/funzioni/trgfn_vendite_movimenti_sync_contabile_from_riga)).

---

### ⭐ Chiude sempre

Alla fine scrive `data_conferma` e `user_conferma` (l'operatore di sessione, non il ruolo del
database), tenendo la prima volta, e porta la distinta a `CHIUSA`, anche a zero movimenti. Il
[guard di chiusura](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_chiusura) riconosce
proprio questo gesto: conferma scritta e nessuna riga rimasta da registrare.

L'esito dice dove è andato il denaro: movimenti creati, righe postate, righe da attribuire,
righe scartate, totale postato, totale da attribuire, ed `esito` (`POSTATA` se ha scritto
movimenti, `NULLA_DA_POSTARE` altrimenti).

---

### Codici errore

* `E_PAGAMENTI_CHIAMATA_NON_VALIDA` — una chiamata rotta, come mezza dichiarazione (tecnico).
* `E_CONTABILE_NON_TROVATA` — la distinta non esiste.
* `E_CONTABILE_NON_REGISTRABILE` — la distinta non è in uno stato registrabile.
* `E_CONTABILE_VALIDAZIONE_RIGHE_NON_LAVORATE`, `E_CONTABILE_TOTALE_DICHIARATO_NON_QUADRA` —
  il primo motivo della validazione ripetuta.
* `E_CONTABILE_DICHIARAZIONE_NON_CORRISPONDE` — una delle due coppie dichiarate non corrisponde
  a ciò che si sta registrando; il contesto dice quale.
* `E_RIGA_CONTABILE_ABBINAMENTO_INCOMPLETO` — una riga che va alla fattura non ha fattura o
  cliente; la frase dice quante.
* `E_CONTABILE_STATO_NON_CONFIGURATO` — manca a catalogo lo stato `CHIUSA` (tecnico).

---

### Test

* `db/pgtap/pagamenti/test-fn-posta-contabile.sql` — la registrazione dal verbo: dichiarazione,
  movimenti, stati d'arrivo, totali, chiusura anche a zero movimenti.
* `db/pgtap/pagamenti/test-ripensamento-righe-v1.sql` — la registrazione della distinta del
  ripensamento: la distinta nuova esce `CHIUSA`.
* `db/pgtap/pagamenti/test-registrazione-presidi-v1.sql` — i movimenti della abbinata e della
  sospesa, e i guard che il nucleo incontra.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — il nucleo non è eseguibile
  dall'applicazione né da `PUBLIC`.

---

### Note di migrazione

* 2026-12-14 — nasce con la revisione pagamenti, giro 2b, dal corpo di `fn_posta_contabile`,
  per servire anche il ripensamento. Rispetto a quel corpo: blocca anche le righe, ripete la
  validazione, porta le sospese a `DA_ATTRIBUIRE` col movimento senza fattura, data il movimento
  al giorno operativo, accetta la dichiarazione di due coppie e chiude sempre.

---

{% include-markdown "signature-core.md" %}
