## 📘 Documentazione Concettuale – Tabella `vendite.tipi_legami_fattura`

> **Ultimo aggiornamento**: 1 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — il documento di cui si descrivono i legami
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — lo stato il cui passo crea il legame
>
> Approfondimento funzioni:
>
> * [vendite.fn_fatture_legami](/dbzero/vendite/funzioni/fn_fatture_legami) — i legami di un gruppo di fatture, un ramo per ogni tipo di questa tabella
> * [script.fn_check_fatture_legami_fermano_pulizia](/dbzero/script/funzioni/fn_check_fatture_legami_fermano_pulizia) — i motivi che ne nascono per i verbi d'uscita dal lotto
> * [vendite.fn_cleanup_fatture_by_ids](/dbzero/vendite/funzioni/fn_cleanup_fatture_by_ids) — la pulizia comune, che disfa i tipi `PULIZIA`
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — i passi della pipeline e le porte del reset

---

### 🎯 Scopo Principale

È l'elenco dei tipi di cosa che può stare attaccata a una fattura: per ogni tipo dice dove sta, quale passo lo crea,
chi lo disfa e come.

Non è una copia dei legami, che restano nelle loro tabelle: descrive i **tipi**. Serve a due lettori. Il programma la
usa per sapere, davanti a un gruppo di fatture da disfare, che cosa va via da sé, che cosa toglie la pulizia e che cosa
ferma. L'assistenza la usa per sapere, davanti a una fattura che non si lascia disfare, che cosa la trattiene e che
cosa fare.

Sta a parte dalla lineage dei documenti: quella risponde a «da quale documento nasce questo», questa a «che cosa
bisogna disfare, e chi lo fa».

---

### Le tre famiglie

* **`PEZZO`** — nasce e muore con la fattura: righe, riepiloghi IVA, rate, indirizzi, note, diario, richieste di mail
  del cliente.
* **`ATTO_DI_PASSO`** — ciò che un passo della pipeline le ha fatto: il numero, il fondo applicato, il consumo di
  plafond, la stampa in coda, il PDF, il tentativo di invio allo SDI.
* **`LEGAME_ESTERNO`** — una cosa che esiste anche senza la fattura e la nomina: il lotto, l'attività fatturata, la
  nota di credito, l'incasso, la distinta, il riporto.

---

### La sede: tabella, colonna, tramite

`tabella` e `colonna` dicono dove sta il legame: la colonna è quella che porta alla fattura. Quando il legame è di
secondo livello, cioè porta a un satellite della fattura e non a lei, `tramite` nomina il satellite: la riga, la rata,
il tentativo SDI, l'atto di fondo. `tramite` vuoto vuol dire che la colonna punta alla fattura.

Le due sedi sono scritte come testo, `schema.tabella`. Che ogni sede esista davvero lo controlla il test.

---

### ⭐ Chi disfa: cinque risposte

`chi_disfa` è la regola del tipo. Da lei viene se un legame ferma, e che cosa.

| Valore | Che cosa vuol dire | Ferma un verbo d'uscita ordinario | Ferma la procedura di recupero |
| --- | --- | --- | --- |
| `FATTURA` | Segue la fattura: va via con lei, o lo rifà il passo che lo genera | no | no |
| `PULIZIA` | Lo toglie la pulizia comune dei verbi d'uscita dal lotto | no | no |
| `RECUPERO` | Non lo toglie la pulizia: lo toglie la procedura di recupero | sì | no |
| `CONTROPARTE` | Lo disfa la fattura dall'altra parte del legame | solo se quella fattura è fuori dal gruppo | solo se è fuori dal gruppo |
| `NESSUNO` | Non si disfa da qui: ha il suo verbo, e finché c'è ferma | sì | sì |

`CONTROPARTE` è il caso della nota di credito e del fondo dato a un'altra fattura: se le due fatture si disfano
insieme il legame muore con loro, se una resta l'altra non si tocca.

⭐ La **correzione di una fattura numerata** segue la colonna del recupero: la fermano gli stessi legami. Toglie il
plafond e il tentativo SDI ancora da inviare, segna superato il PDF, e il numero lo tiene.

`come_si_disfa` è la frase per chi deve farlo, scritta per una persona.

---

### ⚠️ Ciò che ferma non va via in cascata

Un tipo `FATTURA` ha una chiave esterna che cancella in cascata, oppure lo rigenera il suo passo. Un tipo `RECUPERO`,
`CONTROPARTE` o `NESSUNO` non ha mai una chiave che cancella o azzera da sola: se la avesse, la fattura sparirebbe
portandosi via proprio ciò che doveva trattenerla. Il test lo controlla sul catalogo.

---

### ⚠️ Il tipo `CONSUMO` aspetta i consumi

La parte dei consumi non è ancora sviluppata: nessun verbo attribuisce un consumo a una fattura. Il tipo c'è perché la
chiave esterna esiste e ogni chiave vuole il suo tipo. È `NESSUNO`: un consumo attribuito, se ci fosse, ferma. Chi
costruisce i consumi decide chi stacca il legame e riscrive la riga.

---

### ⛔ Un tipo nasce con una migrazione

La tabella è un catalogo: l'applicazione la legge e non la scrive. Un tipo nuovo vuole anche il suo ramo nella funzione
dei legami, quindi non si aggiunge da un pannello. Per questo non c'è un interruttore «attivo».

Chi aggiunge una chiave esterna verso la fattura, o verso uno dei suoi satelliti, aggiunge il tipo e il ramo: il test
diventa rosso finché mancano.

---

### Test

* `vendite/test-tipi-legami-fattura-v1.sql` — ogni chiave esterna verso la fattura e verso i suoi satelliti ha il suo
  tipo, ogni sede esiste, ogni tipo ha il suo ramo nella funzione dei legami, l'applicazione legge e non scrive.
* `vendite/test-cleanup-fattura-copertura-figlie-v1.sql` — la regola di `chi_disfa` confrontata col catalogo e con la
  pulizia: `PULIZIA` è nominata nella pulizia, `FATTURA` va in cascata, ciò che ferma no.

---

### Note di migrazione

* 2027-01-01 — entra `RICHIESTA_MAIL`: la richiesta del cliente di ricevere la fattura per mail
  (`shop.fatture_mail_richieste`), un pezzo che segue la fattura in cascata.
* 2026-12-23 — nasce, con quaranta tipi. Prima ogni controllo cercava da sé i legami che gli servivano, e «come si
  disfa» non stava scritto da nessuna parte; un test teneva a mano due inventari delle figlie della fattura con la
  stessa informazione, ora letti da qui.

---

{% include-markdown "signature-core.md" %}
