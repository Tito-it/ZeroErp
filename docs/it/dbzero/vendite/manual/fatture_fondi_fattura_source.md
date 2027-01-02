## 📘 Documentazione Concettuale – Tabella `vendite.fatture_fondi_fattura_source`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura sorgente e la figlia
> * [vendite.fatture_fondi_fattura](/dbzero/vendite/tabelle/fatture_fondi_fattura) — il fondo applicato alla figlia
> * [vendite.tipi_fondi_fattura](/dbzero/vendite/tabelle/tipi_fondi_fattura) — il tipo del fondo
> * [pagamenti.sistemazioni](/dbzero/pagamenti/tabelle/sistemazioni) — la decisione da cui nasce un riporto
> * [anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) — le due soglie della banda
>
> Approfondimento viste:
>
> * [vendite.vw_fondi_fattura_da_decidere](/dbzero/vendite/views/vw_fondi_fattura_da_decidere) — i casi che chiedono una persona
>
> Approfondimento funzioni:
>
> * [vendite.fn_genera_fondi_fattura_source](/dbzero/vendite/funzioni/fn_genera_fondi_fattura_source) — la nascita automatica
> * [pagamenti.fn_conferma_sistemazione](/dbzero/pagamenti/funzioni/fn_conferma_sistemazione) — la nascita del riporto
> * [vendite.fn_applica_fondi_fattura](/dbzero/vendite/funzioni/fn_applica_fondi_fattura) — l'assegnazione a una figlia
> * [vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura) — la riga contabile, e la caduta del fondo
> * [vendite.fn_cancella_fondo_fattura](/dbzero/vendite/funzioni/fn_cancella_fondo_fattura) · [vendite.fn_reset_fondi_fattura](/dbzero/vendite/funzioni/fn_reset_fondi_fattura) — la cancellazione, a mano e quando la figlia si svuota
> * [vendite.trgfn_fondi_source_guard_transizione](/dbzero/vendite/funzioni/trgfn_fondi_source_guard_transizione) · [vendite.trgfn_fondi_source_guard_importo](/dbzero/vendite/funzioni/trgfn_fondi_source_guard_importo) · [vendite.trgfn_fondi_source_guard_motivo](/dbzero/vendite/funzioni/trgfn_fondi_source_guard_motivo) — i guard: stati, importo, motivo
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la fattura minima e il fondo che la riporta
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il riporto, e il fondo visto dagli incassi

---

### 🎯 Scopo Principale

`vendite.fatture_fondi_fattura_source` contiene gli **atti di fondo fattura**: ogni riga dice che un importo di una fattura, la **sorgente**, passa a una
fattura successiva, la **figlia**, invece di essere incassato o rimborsato da solo.

---

### ⭐ Una riga è un atto, non un valore

Si compie una volta e non si riscrive. Sorgente, importo, tipo e origine sono **immutabili** (`E_FONDO_ATTO_IMMUTABILE`). Ciò che non è più dovuto si
cancella se non è mai diventato un fatto, oppure si annulla **con una ragione**; non si aggiorna.

Un fondo esistente quindi non insegue il saldo della sua fattura: se non è più giustificato, semplicemente **non viene applicato**.

---

### Quattro stati, due definitivi

| Stato | Che cosa dice |
| --- | --- |
| `DISPONIBILE` | l'atto esiste e nessuna fattura lo ha ancora preso |
| `ASSEGNATO` | è applicato a una figlia |
| `ESEGUITO` | il trasferimento è **registrato in contabilità** |
| `ANNULLATO` | l'atto non si fa più: la sorgente si è coperta da sola, o il reset lo ha trovato in una distinta già chiusa |

`ESEGUITO` non lo scrive una persona: lo scrive un trigger, quando la riga contabile nata dal fondo viene registrata.

⭐ **Perché sono quattro e non tre.** «Già eseguito» e «non si fa più» sono due fatti opposti: in uno il denaro si è **mosso**, nell'altro è stato **tolto
dal tavolo**. Con una parola sola non si saprebbe se l'importo sulla figlia vale ancora. Chi applica, sincronizza o elenca i fondi
filtra sullo stato, quindi un atto eseguito esce da solo da tutti e tre.

⚠️ **Da questi due non si torna**: tornare indietro non disferebbe niente. Un fondo eseguito che si rivelasse sbagliato si corregge con un **atto nuovo**.

---

### ⭐ L'origine dice quale regola si applica, non chi ha creato l'atto

| `origine` | Come nasce | Che cosa lo presidia |
| --- | --- | --- |
| `AUTOMATICA` | dal giro di fatturazione, `DISPONIBILE` | è **vincolato**: l'importo deve corrispondere alla sorgente (stesso segno, non più grande) |
| `MANUALE` | da un **riporto** confermato nei pagamenti, già `ASSEGNATO` alla fattura scelta | è **governato**: il motivo è obbligatorio, e l'atto viene da una sistemazione |

Un atto manuale può avere il segno opposto alla sua sorgente: l'eccedenza di una fattura pagata due volte è un credito su un documento a debito.

---

### Il motivo è obbligatorio dove l'atto è straordinario

Su ogni atto `MANUALE` e su ogni `ANNULLATO`. È il posto dove la ragione è un dato interrogabile, e non una frase in un diario. Un motivo di soli spazi non
vale. Sugli atti automatici vivi non serve: la loro ragione è la regola.

---

### Da quali fatture nasce un fondo automatico

Dalle fatture **definitive** il cui totale cade nella **banda** delle due soglie dell'azienda per quell'utility. La banda di solito contiene lo zero: ⭐ un importo
**negativo** è quindi legittimo, è un credito riportato avanti.

Su una sorgente può esserci **un solo atto automatico vivo** per tipo: lo garantisce un indice. La generazione è più stretta: se un atto di quel tipo esiste, in
qualunque stato e di qualunque origine, non ne crea un altro.

---

### I presidi, e in che ordine parlano

| Regola | Chi la tiene |
| --- | --- |
| l'atto non si riscrive | il blocco delle colonne (`script.trgfn_lock_columns`) |
| l'importo non è zero, e corrisponde alla sorgente | `vendite.trgfn_fondi_source_guard_importo`, e un vincolo sullo zero |
| lo stato nasce e cammina come deve | `vendite.trgfn_fondi_source_guard_transizione`, e un vincolo sul vocabolario |
| l'atto straordinario ha un motivo | `vendite.trgfn_fondi_source_guard_motivo`, e un vincolo come rete |
| un solo atto automatico vivo per sorgente e tipo | un indice unico |

⚠️ **I guard parlano prima dei vincoli**, e nell'ordine della tabella. Un importo zero su una sorgente che ha un totale lo ferma il guard, non il vincolo. Un
atto straordinario senza motivo riceve `E_FONDO_MOTIVO_OBBLIGATORIO`, col campo da evidenziare. E uno stato a cui non si può arrivare riceve il suo rifiuto,
non la richiesta di un motivo. Conta quando si scrive un test.

---

### Che cosa succede a un fondo quando la figlia si svuota

L'atto **non eseguito** si **cancella** con le sue righe: è una *proposta*, e il giro successivo ne fa una nuova letta sul residuo **di adesso**. Un atto
`ESEGUITO` non si tocca. La regola sta in [vendite.fn_reset_fondi_fattura](/dbzero/vendite/funzioni/fn_reset_fondi_fattura).

⛔ È un'operazione **tecnica sulla figlia**, non una reazione ai pagamenti. Nessun automatismo riapre un fondo: i fatti si aggiungono, i saldi si leggono, le
decisioni le prende una persona.

---

### ⭐ L'unico automatismo che annulla un fondo

Al ricalcolo della figlia, se la sorgente è ormai coperta da altro, il fondo automatico **cade**: si tolgono le sue righe e l'atto va ad `ANNULLATO`, con la
ragione. Serve a non contare due volte lo stesso denaro. Non tocca un riporto, che disfa una persona, né il fondo di una figlia definitiva. Lo fa
[vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura).

---

### Chi la vede e chi la scrive

È sotto RLS: l'operatore vede e scrive gli atti delle sue aziende, il cliente legge quelli dei suoi billing account. Azienda e billing account stanno **sulla
riga**, quindi il perimetro non passa dalla fattura: serve perché a un atto si arriva anche per id, senza passare da lì. Anche il giro di fatturazione gira
sotto la RLS, con un utente tecnico per azienda.

Billing account, utility, tipo di documento, emittente e valuta sono una copia di quelli della sorgente.

Cancellare un atto col gesto dell'elenco chiede `governa_fondo_fattura`. ⚠️ Una scrittura diretta dell'applicazione sulla tabella è limitata dalla RLS e dai guard, non
da quel permesso.

La tabella **non è storicizzata**: una cancellazione è definitiva.

---

### ⚠️ Che cosa oggi non copre

* **Stato e figlia non sono legati da un vincolo.** Un atto `ASSEGNATO` senza figlia, o `DISPONIBILE` con una figlia, è scrivibile. Il primo non lo vedrebbe nessuno:
  non l'applicazione, non il sync, non il reset (FO-8).
* **Un atto annullato tiene il riferimento alla sua figlia.** Il fondo caduto al ricalcolo resta nella tabella, e la chiave esterna
  impedisce di cancellare quella fattura: il reset guarda solo gli atti `ASSEGNATO`, e non lo toglie.
* **Un atto di tipo diverso da `F_F_ADD_ACC`** può nascere e applicarsi, ma non arriva mai a `ESEGUITO` e il reset non lo toglie (FO-3).

---

### Codici errore

* `E_FONDO_ATTO_IMMUTABILE` — si cambia sorgente, importo, tipo o origine di un atto.
* `E_FONDO_NON_CORRISPONDE_SORGENTE` — l'importo di un atto automatico non assomiglia alla sua fattura.
* `E_FONDO_STATO_NON_AMMESSO` — nascita o passaggio di stato fuori dalla matrice.
* `E_FONDO_MOTIVO_OBBLIGATORIO` — atto manuale o annullato senza un motivo.

---

### Test

* `db/pgtap/vendite/test-fondi-fattura-governo.sql` — immutabilità, corrispondenza, vocabolario, atto unico, motivo.
* `db/pgtap/vendite/test-fondi-source-guard-motivo-v1.sql` — il guard del motivo, e l'ordine in cui parla.
* `db/pgtap/vendite/test-fondo-fattura-eseguito.sql` — lo stato `ESEGUITO`, da cui non si esce.
* `db/pgtap/rls/test-rls-fondi-fattura-source-functional.sql` — il perimetro, in lettura e in scrittura.

---

### Note di migrazione

* 2026-08-15 — l'atto diventa immutabile; arrivano `origine` e `motivo`. Prima ogni giro di fatturazione riallineava l'importo degli atti non
  assegnati, anche di fatture già stampate (brief-db-fondo-fattura-ricalcolo-e-governo).
* 2026-08-21 — nasce lo stato `ESEGUITO`; il reset cancella l'atto non eseguito invece di riportarlo a `DISPONIBILE` con l'importo vecchio.
* 2026-08-31 — si accende la row security: fino ad allora l'unico accesso era un elenco che passava dalla fattura.

---

{% include-markdown "signature-core.md" %}
