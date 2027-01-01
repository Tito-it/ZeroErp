# Guida — I legami della fattura e i passaggi fra documenti

> **Ultimo aggiornamento**: 1 gennaio 2027
>
> **Destinatari**: assistenza, analisti funzionali, sviluppatori backend e database
>
> **Vedi anche** — schemi DB:
>
> * [vendite.tipi_legami_fattura](/dbzero/vendite/tabelle/tipi_legami_fattura) — il vocabolario: ogni tipo di legame, chi lo disfa e come
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) · [vendite.fatture_rettifiche](/dbzero/vendite/tabelle/fatture_rettifiche) — la fattura, e quali fatture corregge una nota di credito
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — i tipi di documento, e quali si citano in fattura
> * [vendite.vw_documento_lineage_archi](/dbzero/vendite/views/vw_documento_lineage_archi) · [vendite.vw_documento_lineage_nodi](/dbzero/vendite/views/vw_documento_lineage_nodi) — i passaggi e i documenti di tutto il sistema
>
> **Vedi anche** — funzioni e trigger DB, i legami:
>
> * [vendite.fn_fatture_legami](/dbzero/vendite/funzioni/fn_fatture_legami) — che cosa è attaccato a un gruppo di fatture
> * [script.fn_check_fatture_legami_fermano_pulizia](/dbzero/script/funzioni/fn_check_fatture_legami_fermano_pulizia) — che cosa ferma un'uscita ordinaria
> * [script.fn_motivo_fatture_legami_fermano](/dbzero/script/funzioni/fn_motivo_fatture_legami_fermano) — il motivo generico, con l'elenco dei legami
> * [script.fn_check_lotto_fatture_demolibili](/dbzero/script/funzioni/fn_check_lotto_fatture_demolibili) · [script.fn_check_fattura_eliminabile_da_lotto](/dbzero/script/funzioni/fn_check_fattura_eliminabile_da_lotto) — il lotto intero, e la fattura sola
> * [script.fn_check_fatture_recuperabili](/dbzero/script/funzioni/fn_check_fatture_recuperabili) · [script.fn_check_fattura_correggibile](/dbzero/script/funzioni/fn_check_fattura_correggibile) — il recupero dei numeri, e la correzione
> * [vendite.fn_fatture_da_conservare](/dbzero/vendite/funzioni/fn_fatture_da_conservare) — le fatture che si svuotano invece di cancellarsi
> * [vendite.fn_cleanup_fatture_by_ids](/dbzero/vendite/funzioni/fn_cleanup_fatture_by_ids) — la pulizia comune delle uscite dal lotto
>
> **Vedi anche** — funzioni e trigger DB, i passaggi:
>
> * [vendite.fn_documento_lineage](/dbzero/vendite/funzioni/fn_documento_lineage) — la catena di un documento, per il pannello «Passaggi»
> * [vendite.fn_documento_lineage_archi](/dbzero/vendite/funzioni/fn_documento_lineage_archi) · [vendite.fn_documento_lineage_nodi](/dbzero/vendite/funzioni/fn_documento_lineage_nodi) — i passaggi e i documenti di chi si chiede
> * [vendite.fn_documento_lineage_legami](/dbzero/vendite/funzioni/fn_documento_lineage_legami) — se un passaggio è stato ritirato
> * [vendite.fn_documento_lineage_sintesi](/dbzero/vendite/funzioni/fn_documento_lineage_sintesi) — dove è arrivato un documento, per le liste
> * [vendite.fn_fattura_origini](/dbzero/vendite/funzioni/fn_fattura_origini) — i documenti che la fattura cita
> * [vendite.fn_documento_legami](/dbzero/vendite/funzioni/fn_documento_legami) — che cosa si riapre annullando un documento
>
> **Vedi anche** — API e service backend:
>
> * [API legami fattura](/backend/vendite/manual/api_fattura_legami) — la scheda «Legami»
> * [API passaggi documento](/backend/vendite/manual/api_lineage_passaggi) — il pannello «Passaggi»
>
> **Vedi anche** — guide correlate:
>
> * [Fatturazione](/guide/fatturazione) — le uscite dal lotto, il recupero dei numeri, la correzione, la nota di credito
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — l'annullo degli altri documenti e le origini della fattura
> * [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga) — il plafond consumato e restituito
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — incassi, distinte, riporti
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — come si nomina un documento in un grafo

---

## Tre domande, tre risposte

Attorno a una fattura si fanno tre domande che si somigliano. Hanno risposte diverse, e ognuna ha la sua sede.

| La domanda | Dove si legge a video | Chi risponde |
| --- | --- | --- |
| **Che cosa la trattiene?** Che cosa le è attaccato, e chi lo disfa | scheda «Legami» della fattura | `vendite.fn_fatture_legami` |
| **Da dove viene, e dove è arrivata?** | pannello «Passaggi» | `vendite.fn_documento_lineage` |
| **Quali documenti cita?** | dettaglio e stampa della fattura | `vendite.fn_fattura_origini` |

⚠️ Un **legame** della prima domanda non è un **passaggio** della seconda. Un incasso trattiene la fattura, ma non è un
documento da cui la fattura nasce. L'ordine da cui viene è un passaggio, e non la trattiene.

---

## I legami: che cosa trattiene una fattura

Ogni cosa che può stare attaccata a una fattura ha un **tipo** nel vocabolario `vendite.tipi_legami_fattura`. Il tipo dice
dove sta il legame, in quale passo nasce, chi lo disfa e come. L'elenco completo è nella scheda della tabella: qui c'è la
regola.

### Le tre famiglie

* **I pezzi** (`PEZZO`) nascono e muoiono con la fattura: righe, riepiloghi IVA, rate, indirizzi, note, diario, e le
  richieste del cliente di riceverla per mail dall'area clienti.
* **Gli atti di un passo** (`ATTO_DI_PASSO`) li scrive la pipeline: il numero, il fondo applicato, il consumo di plafond,
  la stampa in coda, il PDF, il tentativo di invio allo SDI.
* **I legami esterni** (`LEGAME_ESTERNO`) esistono anche senza la fattura, e la nominano: il lotto, l'attività fatturata,
  la nota di credito, l'incasso, la distinta, il riporto.

### Chi disfa un legame

È la regola che decide se una fattura si può disfare. I valori sono cinque.

| `chi_disfa` | Che cosa vuol dire | Per esempio | Ferma un'uscita ordinaria | Ferma recupero e correzione |
| --- | --- | --- | --- | --- |
| `FATTURA` | va via con lei, o lo rifà il suo passo | rate, indirizzi | no | no |
| `PULIZIA` | lo toglie la pulizia comune | righe, fondo applicato, lotto | no | no |
| `RECUPERO` | lo sciolgono solo il recupero dei numeri e la correzione | numero, PDF, plafond, tentativo SDI | **sì** | no |
| `CONTROPARTE` | lo disfa la fattura dall'altra parte | riga di nota di credito, fondo dato a un'altra fattura | solo se l'altra resta | solo se l'altra resta |
| `NESSUNO` | ha un verbo suo, altrove | incasso, distinta, riporto, accredito di un reso | **sì** | **sì** |

Le **uscite ordinarie** sono «riporta in lavorazione», «annulla lotto», «togli la fattura dal lotto» ed «escludi il
documento dal giro».

⚠️ La tabella dice che cosa fa il **tipo** di legame. Recupero e correzione hanno anche condizioni loro, che non sono
legami: un invio allo SDI già partito, una fattura registrata in contabilità, un fondo già contabilizzato, una successiva
dello stesso cliente. Stanno nella [guida della fatturazione](/guide/fatturazione).

### ⭐ La regola vale per un gruppo

Se un legame ferma dipende da che cosa si disfa **insieme**. Una nota di credito ferma la fattura che corregge, se resta
in piedi. Se le due stanno nello stesso lotto e si annulla il lotto, muoiono insieme e niente ferma.

Per questo la stessa fattura può dare due risposte: annullare il lotto si può, togliere lei sola no. La scheda «Legami»
guarda **una** fattura, quindi conta ogni altra come una che resta.

### Che cosa legge l'operatore

Quando un'uscita è ferma, il motivo è uno di tre:

1. **righe già rettificate** (`E_FATTURE_RIGHE_RETTIFICATE`): su una riga c'è un accredito o una nota di credito;
2. **plafond IVA già consumato** (`E_FATTURE_PLAFOND_CONSUMATO`);
3. **altri legami** (`E_FATTURE_LEGAMI_FERMANO`): un motivo solo per tutti gli altri tipi, con l'elenco dei legami e, per
   ognuno, come si disfa.

Recupero e correzione usano solo il terzo, con la loro regola più corta.

### Che cosa fare, legame per legame

| La trattiene… | Come si procede |
| --- | --- |
| un **incasso** | il movimento è un fatto e non si cancella: la fattura incassata non si disfa finché il movimento c'è |
| una **riga di distinta** | si toglie dalla distinta finché è aperta; una riga registrata non si toglie |
| un **riporto** | si annulla la sistemazione, col suo verbo |
| l'**accredito di un reso** | si annulla l'accredito, dalla riga del reso |
| una **riga di nota di credito** | si disfa la nota: insieme alla fattura se sono nello stesso lotto, prima se non lo sono |
| un **fondo dato** a un'altra fattura | lo disfa la fattura che lo ha ricevuto, azzerando i suoi fondi |
| **numero**, **PDF**, **plafond**, **tentativo SDI da inviare** | si passa dal recupero dei numeri o dalla correzione |

### Il PDF: superato, mai cancellato

Il recupero e la correzione non cancellano i PDF: li segnano **superati**. Sono la traccia di un documento che può essere
già uscito, e finché ci sono la fattura non si cancella.

Dopo un recupero, se i PDF superati sono **l'unica** cosa che trattiene la fattura, le uscite ordinarie passano: invece di
cancellarla la **svuotano**. Che cosa ne resta, e quando esce dal lotto, sta nella
[guida della fatturazione](/guide/fatturazione).

### ⚠️ Due limiti di lettura

* **Dice la regola del tipo, non il giudizio sul record.** Se un fondo preciso si può cancellare oggi lo decide ancora il
  suo controllo.
* **Mostra ciò che chi guarda può vedere.** Un legame su un record fuori dal suo perimetro non compare. La cancellazione
  resta comunque ferma: la tiene la chiave esterna.

---

## I passaggi: da dove viene un documento, e dove è arrivato

I documenti di vendita nascono uno dall'altro, e il sistema ne tiene la **genealogia** (nel codice *lineage*). È un grafo: i
documenti sono i nodi, i passaggi gli archi.

```mermaid
flowchart LR
    PRE[Preventivo] --> ORD[Ordine]
    OFF[Offerta] --> CON[Contratto]
    OFF --> ORD
    ORD --> DDT[Bolla]
    PRE --> COM[Commessa]
    ORD --> COM
    CON --> COM
    DDT --> COM
    COM --> FAT[Fattura]
    DDT -. torna la merce .-> RES[Reso]
    FAT -. torna il valore .-> NC[Nota di credito]
    RES --> NC
    RES --> RIC[Bolla di riconsegna]
```

Fuori dal disegno c'è un arco solo, la **revisione di un'offerta** (madre → figlia). Il pannello lo mostra, ma non è un
passaggio da un documento a un altro, e le liste lo ignorano.

Nessuno scrive il grafo a parte: gli archi si leggono dai legami che i documenti hanno già. Ogni tipo di arco ha una
lettera, e l'elenco sta in `vendite.fn_documento_lineage_archi`.

### I rami di ritorno

Il reso da una bolla e la nota di credito da una fattura sono **rami di ritorno**: nel primo torna la merce, nella seconda
il valore. Nel pannello si vedono, con un segno loro. Nelle liste non contano come avanzamento, altrimenti una fattura
rettificata sembrerebbe «arrivata» alla sua nota.

### Il pannello e le liste rispondono a due domande

* **Il pannello «Passaggi»** mostra la **storia**: tutta la catena, avanti e indietro, anche i passaggi ritirati.
* **Le liste** mostrano la **sintesi**: la *frontiera*, cioè il documento più a valle ancora attivo, quanti discendenti e
  quante sorgenti ha, qual è la radice.

### Un passaggio può essere ritirato

Un documento annullato può lasciare vivo quello che ha generato: il preventivo si annulla, le sue righe escono dalla
commessa, e la commessa continua per gli altri documenti. I due nodi esistono ancora, ma il passaggio non porta più niente:
è **ritirato**. Il pannello lo tiene come storia e lo segna; le liste lo scartano, così il preventivo torna «non transitato».

### ⚠️ Leggere i passaggi di una fattura

* Una fattura è in fondo alla catena: il suo pannello si legge soprattutto **all'indietro**.
* Il passaggio dalla commessa alla fattura vale per la **commessa intera**. Risalendo da lì si trovano tutti i documenti
  della commessa, anche quelli finiti in altre fatture. Per sapere da quali documenti viene **questa** fattura si leggono
  le origini.
* Partendo da una commessa, una nota di credito può comparire **due volte**: come figlia della commessa e come rettifica
  della fattura. Sono due relazioni vere verso lo stesso documento.

---

## Le origini: che cosa cita la fattura

La stampa e il dettaglio citano i documenti che il cliente riconosce: bolla, ordine, contratto, offerta, preventivo; per una
nota di credito anche la fattura corretta e il reso. Non la commessa, che è un contenitore interno.

`vendite.fn_fattura_origini` parte dalle **righe fatturate**, non dalla commessa, e da lì risale la catena. Lascia fuori i
documenti annullati, i passaggi ritirati e le revisioni superate di un'offerta. Quali tipi si citano lo dice la colonna
`citato_in_fattura` di `config.sorgenti`. La regola per intero è nella
[guida del modello del documento di vendita](/guide/modello-documento-di-vendita) §7.

---

## Gli altri documenti: i legami dell'annullo

Per preventivo, offerta, ordine, contratto, bolla e commessa la domanda è un'altra: **«se lo annullo, che cosa si riapre?»**.
Risponde `vendite.fn_documento_legami`, e la finestra di conferma mostra il suo elenco. La fattura non c'è, perché non ha un
annullo: prima del numero esce dal lotto; dopo si recupera, si corregge o si storna con una nota di credito.

---

## Per chi aggiunge un collegamento

* **Una chiave esterna nuova verso la fattura**, o verso un suo satellite (riga, rata, tentativo SDI, atto di fondo), vuole
  il suo **tipo** nel vocabolario e il suo **ramo** in `vendite.fn_fatture_legami`. Il pgTAP
  `vendite/test-tipi-legami-fattura-v1.sql` resta rosso finché mancano.
* ⛔ **Ciò che ferma non va via in cascata.** Un tipo `RECUPERO`, `CONTROPARTE` o `NESSUNO` non ha una chiave che cancella o
  azzera da sola: la fattura sparirebbe portandosi via ciò che doveva trattenerla.
* **Backend e frontend non tengono un elenco dei tipi**: leggono dal database se un legame ferma, e un tipo nuovo compare da
  sé.
* **Un passaggio nuovo** si aggiunge in `vendite.fn_documento_lineage_archi`, nei suoi due modi (per i documenti chiesti e
  per tutti), e in `vendite.fn_documento_lineage_legami`, che dice quando è ritirato.

---
{% include-markdown "signature-core.md" %}
