# Brief DB — La fattura numerata e non ancora inviata

## ⏭️ Chi riparte — aggiornato al 2026-12-22

**Riparte: Tid**, con le decisioni del §3. **Aperto, non iniziato.**

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | Le decisioni D-1 … D-7, e la prassi dello scarto SDI col commercialista | §3 | — |
| 2 | sessione DB | Censimento: la matrice degli stati della fattura, il lotto, i satelliti, i lettori di «inviata» | §4 | 1 |
| 3 | sessione DB | Il giro, dal piano a spunta | §5 | 2 |

**Decisioni aperte di Tid:** D-1 … D-7 (§3).

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-22. **A chi:** Tid e team DB.
> **Origine:** la chiusura di
> [brief-db-contatori-non-arretrano](../work-done/2026/brief-db-contatori-non-arretrano.md) (§3.4 e §4.1). Lì Tid ha
> deciso che il contatore di un registro va solo avanti, e che le due strade per una fattura numerata per errore e
> non ancora inviata si aprono a parte, in un brief solo (Tid, 2026-12-22).
> **Brief vicini verificati** (2026-12-22): nessuno in `work-in-progress/` tratta la fattura numerata e non inviata,
> la discesa del contatore o il ritorno da DEFINITIVA. Archiviato e letto per la storia:
> [brief-db-contatori-non-arretrano](../work-done/2026/brief-db-contatori-non-arretrano.md), che costruisce il guard
> di monotonia che questo sviluppo deve attraversare.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti` su `vendite.fatture`, `vendite.fn_assign_numero_fattura`,
> `vendite.trgfn_fatture_guard_numero_fiscale`, `vendite.registri_fatturazione_progressivi`,
> `vendite.fatturazione_lotti`, 2026-12-22):
>
> * [fatturazione](../../guide/fatturazione.md): **lo sviluppo la contraddice**, ed è un cambio di modello. Il
>   «Gate fiscale» dice che DEFINITIVA è irreversibile, e «Perché prima del progressivo» che dopo la numerazione si
>   ripara solo con la nota di variazione. Tid ha chiesto la procedura di recupero il 2026-12-22: la guida si
>   aggiorna nel giro che la costruisce;
> * [numerazione-documenti-e-codici](../../guide/numerazione-documenti-e-codici.md) §6.7: **lo sviluppo la
>   contraddice** nello stesso punto. «Un contatore va solo avanti» avrà un'eccezione, la coda liberata (§2.2);
> * [cruscotti-fatturazione](../../guide/cruscotti-fatturazione.md) §7.2, fuori dall'elenco dello strumento: dice che
>   il numero «non si riusa e non si buca». Stessa contraddizione;
> * [integrazione-ai](../../guide/integrazione-ai.md), [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md),
>   [architettura-permessi-e-autorizzazioni](../../guide/architettura-permessi-e-autorizzazioni.md),
>   [gestione-dei-pagamenti](../../guide/gestione-dei-pagamenti.md),
>   [pgtap-come-si-scrive-un-test](../../guide/pgtap-come-si-scrive-un-test.md): da confrontare al primo giro. Le
>   prime quattro nominano le fatture o i lotti; i pagamenti contano per i satelliti (§3, D-6);
> * note di dominio: nessuna. `vendite.trgfn_fatture_guard_numero_fiscale` non è citato da nessuna guida.

## 1. Il problema

La fattura riceve il numero entrando in DEFINITIVA, e va allo SDI nello step dopo, INVIATA. Un errore trovato in
mezzo oggi si ripara solo con la nota di credito e una fattura nuova, come se la fattura fosse già uscita. Il
contatore non aiuta: dal 2026-12-22 la tabella non lo lascia abbassare (guard di monotonia, DELETE_BLOCK,
LOCK_COLUMNS), e un numero tolto a mano in mezzo alla sequenza lascerebbe un buco o un doppio.

Quasi sempre l'errore sta nel **contenuto** (righe, IVA, rate, cliente) e non nel numero.

| Quando | Rimedio | Il contatore |
| --- | --- | --- |
| L'errore avviene **durante** la numerazione | rollback: il motore è transazionale | torna indietro da solo, senza buchi |
| La fattura è **numerata (DEFINITIVA)** e non ancora inviata | strada A (§2.1) o procedura di recupero (§2.2) | fermo con la A; scende con la procedura |
| La fattura è **scartata dallo SDI** | si rimanda corretta con lo stesso numero e la stessa data (prassi fiscale, da confermare col commercialista) | fermo |
| La fattura è **arrivata allo SDI** | non si tocca (Tid, 2026-12-22): nota di credito e fattura nuova | va avanti |

## 2. Le due strade

### 2.1 Strada A — correggere tenendo numero e data

Si corregge il contenuto della fattura numerata e non inviata, senza toccare numero, data e contatore. È uno
sviluppo sulla macchina a stati della fattura, non sul contatore: il guard di monotonia non entra in gioco.

### 2.2 La procedura di recupero — liberare la coda

La regola di Tid (2026-12-22):

> Una procedura eccezionale toglie il numero alle fatture, che tornano senza numero. Parte **in ordine dalla più
> grande emessa** e scende, e **solo sulle fatture non inviate**. Esempio: numerate 1 … 200, la 180 è stata inviata
> allo SDI. Si possono liberare solo le fatture 181 … 200.

Detto come regola: si libera solo una **coda** della sequenza, sopra il numero più alto già inviato, senza buchi. Il
contatore scende all'ultimo numero che resta.

**La forma** (Tid, 2026-12-22): «una procedura che indica il primo numero liberabile, e poi va in sequenza fino alla
fine». Due pezzi, sul modello `fn_check_*` più verbo che il progetto usa già:

1. **la domanda**: per ogni secchio dice il **primo numero liberabile**, cioè il numero più alto già inviato più uno
   (181 nell'esempio), e l'ultimo emesso (200). Non scrive niente. La lista la usa per mostrare la scelta e il motivo
   del limite: «la 180 è stata inviata»;
2. **il verbo**: riceve il secchio e il numero da cui partire, `N`, con `N` almeno uguale al primo liberabile. Libera
   **tutte** le fatture da `N` all'ultima, in una sola transazione e sotto il lock del contatore
   (`vendite.fn_blocca_sequenza_progressivo`). Rifiuta un `N` sotto il primo liberabile e un `N` oltre l'ultima.
   Rifiuta anche se, fra la domanda e il verbo, una fattura della coda è stata inviata: la condizione si ricontrolla
   sotto il lock.

Non si sceglie una fattura qualunque della coda: si sceglie **da dove** partire, e il resto viene da sé. La coda
liberata non lascia buchi, e il contatore scende a `N − 1`.

## 3. Le decisioni per Tid

* **D-1 — Che cosa corregge la strada A.** Quali parti della fattura numerata si possono cambiare (righe, IVA,
  rate, cliente, data?), e se si corregge restando in DEFINITIVA o con un ritorno controllato a EMESSA che tiene il
  numero.
* **D-2 — Che cosa vuol dire «inviata».** INVIATA e ogni stato dopo, non la sola DEFINITIVA. Da decidere se conta
  anche una fattura consegnata al cliente fuori dallo SDI (stampa, mail).
* **D-3 — Da dove passa la discesa del contatore.** Dalla porta del guard di monotonia, e solo dal verbo: o una porta
  «GUC + proprietario» spenta dentro il verbo DEFINER, o una regola sui dati nel guard («non sotto il numero più
  alto ancora assegnato nel secchio»). Il secondo modo legge i documenti, che hanno la RLS.
* **D-4 — `ultima_data` scende con lui**, alla data più alta fra le fatture che restano numerate nel secchio:
  altrimenti il cancello delle date tiene fermo un pavimento che non c'è più. Va ammesso anche questo dal guard.
* **D-5 — Le altre famiglie.** DDT, ordini e resi non vanno allo SDI, e il loro «uscito» è un altro. Lo sviluppo
  decide se la procedura è della sola fattura.
* **D-6 — La fattura che torna senza numero.** Passa dal guard del numero fiscale
  (`trgfn_fatture_guard_numero_fiscale`) e dalla matrice degli stati (DEFINITIVA → EMESSA, oggi non ammessa). Il
  lotto che la contiene cambia stato, e vanno considerati i satelliti: scadenze, incassi, note di credito che la
  richiamano.
* **D-7 — I secchi seminati da questo.** Un secchio nato dal seme di questo, dopo un cambio di `reset_policy`, porta
  un `last_numero` alto. Liberare sotto quel valore riapre la collisione: la coda si ferma anche lì
  (`vendite.fn_seme_secchio_progressivo` dice quali secchi possono scontrarsi).

La **sequenza è il secchio** (`registro`, `anno` del secchio, `serie`): «la più grande» e «l'ultima inviata» si
cercano lì dentro.

## 4. Censimento

Da fare dopo le decisioni.

## 5. Il giro

* [ ] D-1 … D-7 decise da Tid
* [ ] La prassi dello scarto SDI confermata col commercialista
* [ ] Censimento (§4)
* [ ] Guide aggiornate: fatturazione, numerazione §6.7, cruscotti-fatturazione §7.2
