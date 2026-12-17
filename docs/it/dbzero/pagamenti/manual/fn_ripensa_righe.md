## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_ripensa_righe`

> **Ultimo aggiornamento**: 16 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta nuova, generata e registrata dal verbo
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — `ripensa_riga_id` e `ruolo_ripensamento` sulle righe nuove
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — da dove si legge lo stato dello storno
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — i movimenti nuovi, di storno e di destinazione
>
> Approfondimento viste:
>
> * [pagamenti.vw_incassi_da_risolvere](/dbzero/pagamenti/views/vw_incassi_da_risolvere) — l'elenco da cui escono le righe ripensate
> * [pagamenti.vw_vendite_contabili_righe_azioni](/dbzero/pagamenti/views/vw_vendite_contabili_righe_azioni) — il motivo per cui una riga non si ripensa, sul pulsante spento
>
> Approfondimento funzioni:
>
> * [script.fn_check_riga_ripensabile](/dbzero/script/funzioni/fn_check_riga_ripensabile) — se una riga si ripensa: il verbo ne solleva il primo motivo
> * [pagamenti.fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna) — il nucleo che registra la distinta nuova
> * [pagamenti.fn_posta_contabile](/dbzero/pagamenti/funzioni/fn_posta_contabile) — la registrazione di partenza
> * [pagamenti.fn_chiudi_scartata](/dbzero/pagamenti/funzioni/fn_chiudi_scartata) — l'altro gesto sulla scartata registrata
> * [pagamenti.trgfn_vendite_contabili_righe_guard_colonne_verbo](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_colonne_verbo) — le colonne del ripensamento le scrive solo questo verbo
> * [pagamenti.trgfn_vendite_contabili_righe_guard_rata](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_rata) — lo storno non chiede capienza
> * [pagamenti.fn_get_cliente_fattura_da_abbinare](/dbzero/pagamenti/funzioni/fn_get_cliente_fattura_da_abbinare) — la fattura di una destinazione, nel perimetro, e il suo cliente
> * [pagamenti.fn_get_ripensamento_fuori_capienza](/dbzero/pagamenti/funzioni/fn_get_ripensamento_fuori_capienza) — quali destinazioni non troveranno spazio, per forzare solo quelle
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — «Una riga registrata non si modifica: si ripensa»

---

### 🎯 Scopo Principale

Il verbo del ripensamento: una riga sotto una distinta registrata non si modifica, si ripensa.
Il verbo apre una distinta nuova, ci scrive lo storno di ogni riga che aveva un movimento e le
destinazioni dove quel denaro va davvero, e la registra nello stesso gesto: la distinta nuova
esce `CHIUSA`.

---

### ⭐ Il denaro si sposta, non si cambia

Una riga registrata è un fatto, e il suo movimento non si tocca. Se il denaro andava su un'altra
fattura, era in parte di un altro cliente, era da attribuire e ora si sa di chi è, o era scartato
ed era nostro, il rimedio è scrivere fatti nuovi:

* lo **storno**, per ogni riga che aveva un movimento (`POSTATA`, `DA_ATTRIBUIRE`): gli stessi
  fatti, la stessa fattura, cliente e rata, l'importo opposto. Registrato, toglie il movimento
  di prima dal saldo. Nasce nello stato che alla registrazione torna a quello dell'originale,
  letto dal catalogo: `ABBINATA` per la postata, `SOSPESA` (col motivo del ripensamento) per
  quella da attribuire. Una scartata non ha movimento, e non ha storno;
* una **destinazione** per ogni parte del denaro:

| Destinazione | Riga nuova | Registrata diventa |
| --- | --- | --- |
| `FATTURA` | `ABBINATA` sulla fattura, col suo cliente (la rata e la forzatura se indicate) | `POSTATA` |
| `DA_ATTRIBUIRE` | `SOSPESA` col motivo (quello della destinazione, o quello del ripensamento) | `DA_ATTRIBUIRE` |
| `NON_NOSTRA` | `SCARTATA` | resta `SCARTATA`, senza movimento |

Le righe nuove portano gli stessi fatti dell'originale (riferimento del canale, date) e
nominano la riga che ripensano: `ripensa_riga_id` e `ruolo_ripensamento` (`STORNO`,
`DESTINAZIONE`). Originale, storno e destinazioni sommano sempre l'importo di partenza.

---

### La distinta nuova

È una distinta `GENERATA`, che nasce `VALIDATA` con il centro, il canale e l'azienda della
distinta di partenza; la data contabile è quella indicata, o il giorno operativo. Il suo `meta`
dice che nasce da un ripensamento, di quale distinta e perché: il **motivo** è obbligatorio.
Dopo storni e destinazioni la registra il nucleo
[fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna), senza
dichiarazione: le righe le ha appena scritte il verbo.

Nasce anche se il canale è stato **ritirato**: lo eredita dalla distinta che corregge, non lo
sceglie.

Più righe della stessa distinta registrata si ripensano in una chiamata sola, con una distinta
sola.

---

### ⛔ Che cosa si ripensa, e che cosa no

Si ripensa una riga attiva della distinta indicata, sotto una distinta registrata
(`is_registrata`), in uno stato con movimento (`POSTATA`, `DA_ATTRIBUIRE`) o scartata senza
esito. Non si ripensa:

* una riga già ripensata: una riga si ripensa **una volta sola**, e se serve un altro cambio si
  ripensano le sue destinazioni (lo tiene anche un vincolo della tabella: le righe che ripensano
  la stessa riga stanno tutte nella stessa distinta);
* uno storno;
* una scartata già chiusa con il suo esito;
* la stessa riga due volte nella stessa chiamata.

Ogni rifiuto è `E_RIGA_CONTABILE_NON_RIPENSABILE`, col motivo nel contesto.

⭐ La regola non è scritta nel verbo: la dice
[script.fn_check_riga_ripensabile](/dbzero/script/funzioni/fn_check_riga_ripensabile), che il
verbo chiama per ogni riga dopo averla presa sotto lucchetto, e di cui solleva il primo motivo.
È la stessa check che spegne il pulsante nella superficie delle azioni e che sceglie le righe
dell'elenco degli incassi da risolvere. Nel verbo restano solo i due motivi che parlano
dell'elenco ricevuto: una riga di un'altra distinta (`NON_DELLA_DISTINTA`) e la stessa riga due
volte (`RIPETUTA`).

---

### ⭐ Tutto si controlla prima di scrivere

Ogni destinazione ha il segno della riga ed è diversa da zero, e la loro somma è l'importo della
riga; la fattura di una destinazione deve esistere ed essere nel perimetro di chi agisce, e il
cliente è quello della fattura. Solo dopo il controllo di tutte le righe il verbo scrive: un
rifiuto a metà lascerebbe una distinta orfana.

Prima di scrivere il verbo prende anche i lucchetti di tutte le fatture di destinazione, insieme
([fn_prendi_lucchetti_fatture](/dbzero/pagamenti/funzioni/fn_prendi_lucchetti_fatture)): due
ripensamenti incrociati si mettono in fila invece di fermarsi a vicenda.

Fa eccezione la **capienza** della rata, o del documento quando la rata non è indicata, che il guard chiede a ogni destinazione mentre la si
scrive: se una non ci sta, tutto si annulla con `E_RIGA_CONTABILE_CAPIENZA_SUPERATA`. Quali siano lo
dice [fn_get_ripensamento_fuori_capienza](/dbzero/pagamenti/funzioni/fn_get_ripensamento_fuori_capienza),
con lo stesso elenco; il secondo tentativo porta la forzatura su quelle.

⭐ **Prima tutti gli storni, poi tutte le destinazioni.** Lo scambio di due incassi fra due rate
saldate è un ripensamento giusto: ogni rata torna saldata dall'incasso dell'altra. Se storno e
destinazioni si scrivessero riga per riga, la prima destinazione troverebbe l'altra rata ancora
piena.

---

### 🔐 Chi la esegue

È un verbo: `SECURITY DEFINER` col `search_path` fissato, eseguibile dall'applicazione e non da
`PUBLIC`.

* **Il permesso** è la prima riga: l'azione `registra_distinta`, la stessa della registrazione,
  perché il gesto muove denaro. Senza, `E_PERMESSO_NEGATO`.
* **Le porte «GUC + proprietario»** (`zeroerp.allow_contabile_riga_delete_override`,
  `zeroerp.maintenance_reset_lotto_draft`) si spengono in entrata.
* **Il perimetro** si giudica sulla distinta di partenza: fuori perimetro risponde come
  inesistente (`E_CONTABILE_NON_TROVATA`); la fattura di una destinazione fuori perimetro è
  `E_FATTURA_NON_TROVATA`.

L'esito dice la distinta nuova (id e codice), quante righe sono state ripensate, quante righe
sono nate, quanti movimenti, e l'esito della registrazione.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non ha l'azione `registra_distinta`.
* `E_PAGAMENTI_CHIAMATA_NON_VALIDA` — una chiamata rotta, come un tipo di destinazione che non
  esiste o un motivo di forzatura senza la forzatura (tecnico).
* `E_CONTABILE_NON_TROVATA` — la distinta di partenza non esiste o è fuori dal perimetro.
* `E_RIGA_CONTABILE_NON_RIPENSABILE` — una riga dell'elenco non si può ripensare; il motivo nel
  contesto: `NON_DELLA_DISTINTA` e `RIPETUTA` dal verbo, gli altri (`DISTINTA_NON_REGISTRATA`,
  `NON_ATTIVA`, `STORNO`, `GIA_RIPENSATA`, `SCARTO_CHIUSO`, `STATO`) dalla check.
* `E_RIGA_CONTABILE_RIPENSAMENTO_NON_QUADRA` — le destinazioni di una riga non tornano: un segno
  opposto o una somma diversa (motivo `SEGNO` o `SOMMA`).
* `E_FATTURA_NON_TROVATA` — la fattura di una destinazione non c'è o è fuori perimetro.
* `E_CONTABILE_STATO_NON_CONFIGURATO` — il catalogo non dice in modo univoco lo stato dello
  storno (tecnico).
* `E_RIGA_CONTABILE_CAPIENZA_SUPERATA` — dal guard della rata: una destinazione non ci sta, e non è
  forzata.
* Dal nucleo, i codici della registrazione.

---

### Test

* `db/pgtap/pagamenti/test-ripensamento-righe-v1.sql` — i rifiuti (somma, segno, riga di
  un'altra distinta o di una distinta non registrata, tipo inesistente, motivo senza la forzatura, fattura che non c'è) che
  non scrivono niente; il ripensamento con la distinta nuova `GENERATA` e `CHIUSA`; lo storno
  della abbinata e della sospesa; la scartata senza storno; la quadratura del denaro; i saldi
  delle due fatture; l'elenco degli incassi da risolvere prima e dopo; una riga già ripensata,
  uno storno e una scartata chiusa non si ripensano.
* `db/pgtap/pagamenti/test-ripensamento-capienza-v1.sql` — lo scambio di due incassi, e la
  capienza con e senza forzatura.
* `db/pgtap/pagamenti/test-distinta-giro-2a-v1.sql` — la forma del verbo e il perimetro: un
  operatore sulla distinta di un'altra azienda riceve `E_CONTABILE_NON_TROVATA`.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — eseguibile dall'applicazione, non
  da `PUBLIC`.

---

### Note di migrazione

* 2026-12-14 — nasce con la revisione pagamenti, giro 2b. Prende il posto di due gesti che
  lavoravano sotto una distinta chiusa: la distinta di correzione (`fn_crea_distinta_correzione`,
  che apriva in bozza una distinta con tutte le righe di segno opposto e la legava alla testata
  in `contabile_corretta_id`) e la registrazione tardiva di una sospesa (`fn_posta_riga_tardiva`).
  Il legame ora sta sulle righe, e la sospesa diventa denaro da attribuire alla registrazione
  stessa.
* 2026-12-14 — D-G2b-1 (a): la regola passa in `script.fn_check_riga_ripensabile`, e il verbo ne
  solleva il primo motivo invece di riscriverla.
* 2026-12-15 — gli storni di tutte le righe si scrivono prima delle destinazioni: fino ad allora lo
  scambio di due incassi fra due rate saldate si fermava sulla capienza.
* 2026-12-15 — revisione pagamenti, giro 3: la fattura di una destinazione la chiede al building block
  dei verbi delle righe, e i lucchetti delle fatture si prendono prima di scrivere.

---

{% include-markdown "signature-core.md" %}
