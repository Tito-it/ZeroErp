## 📘 Documentazione Concettuale – Funzione `vendite.fn_recupera_numeri_fatture`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.recuperi_numeri](/dbzero/vendite/tabelle/recuperi_numeri) · [vendite.recuperi_numeri_fatture](/dbzero/vendite/tabelle/recuperi_numeri_fatture) — la traccia che il verbo scrive
> * [vendite.registri_fatturazione_progressivi](/dbzero/vendite/tabelle/registri_fatturazione_progressivi) — i contatori che scendono
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) · [vendite.fatture](/dbzero/vendite/tabelle/fatture) — i lotti e le fatture che tornano in bozza
>
> Approfondimento funzioni:
>
> * [vendite.fn_recupero_fatture_insieme](/dbzero/vendite/funzioni/fn_recupero_fatture_insieme) — la domanda, che il verbo rifà a righe bloccate
> * [vendite.fn_recupero_fatture_punti_di_partenza](/dbzero/vendite/funzioni/fn_recupero_fatture_punti_di_partenza) — i punti da proporre all'operatore
> * [vendite.fn_porta_recupero_numeri_aperta](/dbzero/vendite/funzioni/fn_porta_recupero_numeri_aperta) — la porta dei tre guard
> * [vendite.fn_svuota_fatture_by_ids](/dbzero/vendite/funzioni/fn_svuota_fatture_by_ids) — il nucleo che svuota le fatture
> * [vendite.fn_lotto_riapri_in_bozza](/dbzero/vendite/funzioni/fn_lotto_riapri_in_bozza) — il nucleo che riapre il lotto
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il recupero dei numeri, dalla domanda al gesto

---

### 🎯 Scopo Principale

Libera i numeri di una **coda** di fatture numerate e mai partite per lo SDI. Le fatture tornano in bozza, vuote,
nel loro lotto; i contatori scendono; i lotti si riaprono in bozza, pronti per essere rigenerati e numerati di
nuovo.

È il gesto. Che cosa si può liberare lo decide la domanda,
[`vendite.fn_recupero_fatture_insieme`](/dbzero/vendite/funzioni/fn_recupero_fatture_insieme): il verbo non ha
regole sue su questo, e non ne deve avere.

---

### Che cosa si manda

| Argomento | Che cos'è |
| --- | --- |
| registro, anno, serie | il contatore. L'anno è quello del contatore: 0 per la numerazione continua |
| numero di partenza | il numero da cui liberare, fino all'ultimo consegnato |
| motivo | obbligatorio. Resta nella traccia |
| fatture attese | gli id delle fatture che la domanda ha mostrato a chi conferma. Obbligatorio |
| nessuna copia | la dichiarazione che nessun cliente ha più una copia delle fatture. Serve solo se un PDF è uscito; se non si passa vale «no» |

---

### ⭐ Si conferma ciò che si è visto

Fra il momento in cui l'operatore legge l'elenco e quello in cui conferma, un altro lotto può numerare sullo
stesso registro: la coda si allunga, e l'insieme da liberare non è più quello letto.

Il verbo rifà la domanda **due volte**: la prima per sapere quali righe bloccare, la seconda a righe bloccate, ed
è quella che vale. Se l'insieme della seconda non è quello della prima, o non è l'elenco atteso, il verbo rifiuta
con `E_RECUPERO_INSIEME_CAMBIATO` e non tocca niente. L'operatore rilegge e conferma di nuovo.

---

### La copia in mano al cliente

Un numero la cui fattura è in mano a un cliente non si può riusare. Il programma sa che un PDF è **uscito**, scaricato
o spedito per posta (avviso `PDF_USCITO`), ma non se il cliente lo ha ricevuto: lo sa l'operatore. Con l'avviso, il
verbo pretende la dichiarazione che nessun cliente ha più una copia, perché non è stata consegnata oppure perché è
stata eliminata. Senza, rifiuta con `E_RECUPERO_COPIA_NON_DICHIARATA`. Se non si può dichiarare, i numeri non si
recuperano.

L'avviso si legge a righe bloccate: il PDF può uscire anche fra la domanda e la conferma, e allora il rifiuto arriva a
chi l'avviso non l'aveva visto. La dichiarazione resta nella traccia, con chi l'ha fatta.

---

### Chi può, e che cosa vede

* Serve l'azione `recupera_numeri_fatture`. Senza: `E_PERMESSO_NEGATO`.
* Il verbo lavora coi diritti del proprietario, quindi il perimetro di chi chiama lo controlla lui: sul registro,
  su ogni lotto e su ogni fattura dell'insieme. Chi non ha il registro nel perimetro riceve
  `E_RECUPERO_CONTATORE_NON_TROVATO`; chi non vede tutte le fatture riceve `E_RECUPERO_SEQUENZA_NON_INTERA`. Sono
  le stesse risposte che dà la domanda: di ciò che sta fuori non si dice niente.

---

### Che cosa fa, in ordine

Tutto in una transazione: se un passo non riesce non resta niente.

1. **La traccia**, a dati ancora intatti: il recupero, le fatture coi numeri che avevano, i contatori prima e
   dopo, gli avvisi, la dichiarazione, e i movimenti di plafond copiati per intero.
2. **Il PDF**: ogni stampa delle fatture liberate prende l'evento `SUPERATO`, col numero che portava. Non si
   cancella. Una stampa già superata da un recupero precedente non prende un secondo evento: il numero che la
   fattura ha adesso non è quello che quella stampa portava.
3. **I tentativi SDI ancora da inviare** si cancellano, coi loro eventi: portano nel tracciato il numero vecchio.
   Un tentativo partito ferma il recupero prima, nella domanda.
4. **Plafond, numero, contatore**, attraverso la porta: si cancellano i movimenti di plafond delle fatture, si
   toglie il numero, i contatori scendono al numero prima della soglia, con la data dell'ultima fattura che resta
   numerata.
5. **Le fatture in bozza e vuote**, da
   [`vendite.fn_riporta_fatture_in_bozza`](/dbzero/vendite/funzioni/fn_riporta_fatture_in_bozza): la testata resta nel
   lotto.
6. **I lotti in bozza**, dal nucleo comune: corse dei task annullate, stato operativo `APERTO`, evento
   `LOTTO_NUMERI_RECUPERATI` nel giornale.

L'ordine dei lucchetti è quello della numerazione (prima lotti, fatture e tentativi SDI, poi i contatori): un
recupero e una numerazione sullo stesso registro si mettono in fila, non si bloccano a vicenda.

---

### Le porte

Togliere un numero, far scendere un contatore e cancellare un movimento di plafond sono scritture che i guard
rifiutano a chiunque. Il verbo le fa accendendo la GUC `zeroerp.recupero_numeri_fatture` per quelle tre scritture
soltanto, e i guard lasciano passare solo se la GUC è accesa **e** chi scrive è il proprietario della tabella.
All'ingresso il verbo spegne la GUC, e con lei quelle del reset del lotto: l'applicazione può averle accese prima
di chiamare, e non deve servire a niente.

Anche a porta aperta: una fattura numerata non si cancella, del numero cambia solo «da valorizzato a vuoto», un
contatore non scende sotto il suo seme, una forzatura di plafond non si cancella.

---

### Output

Una riga: l'id del recupero, il numero di partenza effettivo (può essere più basso di quello chiesto, se il numero
stava a metà di un lotto), i lotti, le fatture, i contatori prima e dopo, gli avvisi.

---

### Codici errore

* `E_PERMESSO_NEGATO` — manca l'azione `recupera_numeri_fatture`.
* `E_RECUPERO_MOTIVO_OBBLIGATORIO` — motivo assente o di soli spazi.
* `E_VENDITE_CHIAMATA_NON_VALIDA` — elenco delle fatture attese vuoto.
* `E_RECUPERO_INSIEME_CAMBIATO` — l'insieme non è quello atteso.
* `E_RECUPERO_COPIA_NON_DICHIARATA` — un PDF è uscito e manca la dichiarazione.
* `E_RECUPERO_CONTATORE_NON_TROVATO`, `E_RECUPERO_SEQUENZA_NON_INTERA` — fuori perimetro, o il contatore non c'è.
* I motivi della domanda (fattura partita per lo SDI, legami che fermano, numero fuori fascia…): il primo, con la
  sua frase.

---

### Test

`db/pgtap/vendite/test-recupera-numeri-fatture-v1.sql`: i rifiuti, le porte chiuse all'applicazione, il recupero
su un lotto definitivo e su uno fermo a metà, la traccia, il PDF superato, la dichiarazione con un PDF uscito, il plafond, la testata che esce dal
lotto, il numero che si ridà.

---

{% include-markdown "signature-core.md" %}
