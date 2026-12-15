## 📘 Documentazione Concettuale – Tabella `pagamenti.vendite_contabili_righe`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta a cui ogni riga appartiene
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — il catalogo degli stati di riga e le sue bandiere
> * [pagamenti.transizioni_stati_contabile_riga](/dbzero/pagamenti/tabelle/transizioni_stati_contabile_riga) — i passaggi di stato ammessi
> * [pagamenti.enti_incasso](/dbzero/pagamenti/tabelle/enti_incasso) — il canale della distinta, che la riga non ripete
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — l'atto di fondo fattura da cui nasce una riga del giro dei fondi
> * [vendite.fatture_scadenze](/dbzero/vendite/tabelle/fatture_scadenze) — la rata a cui la riga imputa il denaro
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — il movimento che la riga genera quando si registra
>
> Approfondimento viste:
>
> * [pagamenti.vw_rate_fuori_capienza](/dbzero/pagamenti/views/vw_rate_fuori_capienza) — l'elenco delle righe registrate fuori capienza
> * [pagamenti.vw_incassi_da_risolvere](/dbzero/pagamenti/views/vw_incassi_da_risolvere) — le righe registrate ancora aperte: da attribuire e non nostre
>
> Approfondimento funzioni:
>
> * [pagamenti.trgfn_vendite_contabili_righe_guard_contenuto](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_contenuto) — eliminazione e congelamento del contenuto
> * [pagamenti.trgfn_vendite_contabili_righe_guard_rata](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_rata) — coerenza e capienza della rata
> * [pagamenti.trgfn_vendite_contabili_righe_guard_distinta_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_distinta_finale) — l'ingresso sotto una distinta finale, le righe ferme sotto una registrata o un'annullata
> * [pagamenti.trgfn_vendite_contabili_righe_guard_movimento](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_movimento) — uno stato con movimento vuole il suo movimento
> * [pagamenti.trgfn_vendite_contabili_righe_guard_colonne_verbo](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_colonne_verbo) — le colonne del ripensamento e dell'esito dello scarto
> * [pagamenti.trgfn_vendite_contabili_righe_guard_stato_dati](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_stato_dati) — fattura e cliente sugli stati che li pretendono
> * [pagamenti.trgfn_vendite_contabili_righe_guard_transizione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_transizione) — il grafo degli stati della riga
> * [pagamenti.trgfn_vendite_contabili_righe_marca_fondo_eseguito](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_marca_fondo_eseguito) — porta l'atto di fondo a `ESEGUITO`
> * [pagamenti.trgfn_vendite_contabili_righe_guard_nascita](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_nascita) — in quali stati una riga nasce
> * [pagamenti.trgfn_vendite_contabili_righe_guard_cliente](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_cliente) — il cliente è quello della fattura
> * [pagamenti.fn_crea_riga_contabile](/dbzero/pagamenti/funzioni/fn_crea_riga_contabile) — aggiunge una riga
> * [pagamenti.fn_modifica_riga_contabile](/dbzero/pagamenti/funzioni/fn_modifica_riga_contabile) — ne corregge i fatti
> * [pagamenti.fn_abbina_riga_contabile](/dbzero/pagamenti/funzioni/fn_abbina_riga_contabile) — la abbina a una fattura
> * [pagamenti.fn_cambia_stato_riga_contabile](/dbzero/pagamenti/funzioni/fn_cambia_stato_riga_contabile) — la sospende, scarta, riprende
> * [pagamenti.fn_elimina_riga_contabile](/dbzero/pagamenti/funzioni/fn_elimina_riga_contabile) — la toglie
> * [script.fn_check_riga_contabile_lavorabile](/dbzero/script/funzioni/fn_check_riga_contabile_lavorabile) — se un operatore la può lavorare
> * [script.fn_check_riga_contabile_modificabile](/dbzero/script/funzioni/fn_check_riga_contabile_modificabile) — se ne può correggere i fatti
> * [pagamenti.fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna) — la registrazione: scrive i movimenti e porta le righe a `POSTATA` e `DA_ATTRIBUIRE`
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — il ripensamento: scrive storni e destinazioni di una riga registrata
> * [pagamenti.fn_chiudi_scartata](/dbzero/pagamenti/funzioni/fn_chiudi_scartata) — scrive l'esito di una scartata registrata
> * [vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura) — scrive le righe del giro dei fondi, in `ABBINATA`
> * [pagamenti.fn_conferma_sistemazione](/dbzero/pagamenti/funzioni/fn_conferma_sistemazione) — scrive le righe di una sistemazione confermata
> * [script.fn_check_riga_contabile_eliminabile](/dbzero/script/funzioni/fn_check_riga_contabile_eliminabile) — i motivi per cui una riga non si elimina
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — il risolutore dell'emittente che la policy interroga
> * [vendite.fn_applica_cancellazione_fondo_fattura](/dbzero/vendite/funzioni/fn_applica_cancellazione_fondo_fattura) — l'unico `DELETE` di sistema ammesso, dietro i verbi del fondo, della sistemazione e del reset
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il modello degli incassi per intero

---

### 🎯 Scopo Principale

La tabella **`pagamenti.vendite_contabili_righe`** contiene le singole somme di denaro dentro
una distinta contabile: ciascuna con il suo stato di lavorazione e, quando è attribuita, la
fattura, il cliente e la rata a cui appartiene.

Il canale e l'ente di provenienza sono della distinta, non della riga. Una riga appartiene
sempre a una distinta, il suo importo non è mai zero, e il suo stato viene dal catalogo
[vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati).

---

### Il significato delle colonne che il nome non dice

* `importo` — col segno: positivo un incasso, negativo un rimborso o uno storno. Non è
  mai zero, e ha al massimo due decimali: un importo più fine si rifiuta, non si arrotonda.
* `riferimento_ente` — il riferimento esterno del flusso (CRO, TRN, identificativo
  dell'operazione).
* `motivo_sospeso` — perché la riga **non** è stata lavorata.
* `fondo_source_id` — l'**atto di fondo fattura** da cui la riga nasce. È vuota su ogni riga
  che non viene da un fondo, cioè sulla maggior parte. La scrive solo il giro dei fondi, alla
  nascita, e poi non cambia.
* `billing_account_id` — il cliente, sempre quello della fattura quando la fattura c'è.
* `scadenza_id` — la **rata** a cui il denaro è imputato.
* `forzata` / `motivo_forzatura` — la riga è stata registrata **fuori dalla capienza** della
  rata, e qualcuno l'ha confermato. Il motivo è facoltativo, e sta
  solo su una riga forzata.

* `ripensa_riga_id` / `ruolo_ripensamento` — la riga registrata che questa riga ripensa, e che
  cosa fa nel ripensamento: `STORNO` (toglie il movimento dell'originale, importo opposto) o
  `DESTINAZIONE` (porta l'importo dove va davvero). Tutte e due o nessuna.
* `esito_scarto`, `nota_esito_scarto`, `data_esito_scarto`, `user_esito_scarto` — che cosa ne è
  stato di una scartata sotto una distinta registrata (`RESTITUITA` o `SPIEGATA`), con una nota
  facoltativa, quando e chi. Tutte o nessuna, la nota facoltativa.

⚠️ `motivo_forzatura` e `motivo_sospeso` non si confondono: il secondo dice perché una riga non
è stata lavorata, il primo perché è stata lavorata **lo stesso**.

---

### ⭐ Una riga registrata si ripensa, una volta sola

Una riga sotto una distinta registrata non si modifica: si ripensa con
[fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe), che scrive in una distinta nuova
lo storno della riga (se aveva un movimento) e una o più destinazioni. Le righe nuove nominano
l'originale in `ripensa_riga_id`. Due vincoli tengono la forma: uno storno solo per riga, e tutte
le righe che ripensano la stessa riga stanno nella stessa distinta, cioè una riga si ripensa una
volta sola. Le colonne del ripensamento e dell'esito dello scarto le scrivono solo i loro verbi
([trgfn_vendite_contabili_righe_guard_colonne_verbo](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_colonne_verbo)).

---

### ⭐ L'abbinamento alla rata vive sulla riga

Non c'è una tabella molti-a-molti fra righe e rate: la riga è già l'unità di allocazione. Chi
paga due rate con un bonifico solo produce **due righe**, che è anche il modo in cui la banca lo
racconta.

⚠️ **`scadenza_id` è facoltativa di proposito.** Ci sono righe che saldano un documento senza
riferirsi a una rata: la riga del fondo fattura è esattamente questa, un saldo per
trasferimento con la fattura e senza la rata. Il guard sui dati dello stato
([trgfn_vendite_contabili_righe_guard_stato_dati](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_stato_dati))
pretende che fattura e cliente ci siano, non la rata: non è una svista.

---

### ⭐ `forzata` è il prezzo di una decisione

Che un cliente paghi più del dovuto, o paghi due volte, è un **fatto del mondo**: il database
non lo dichiara impossibile, lo **segnala**, e se qualcuno conferma registra e lascia scritto.
Senza traccia una forzatura sarebbe un modo di *nascondere* denaro, non di registrarlo. L'elenco
a valle è [vw_rate_fuori_capienza](/dbzero/pagamenti/views/vw_rate_fuori_capienza); la regola
sta in [trgfn_vendite_contabili_righe_guard_rata](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_rata).

---

### Chi scrive le righe

L'applicazione la **legge soltanto**. Scrivono le righe i verbi, tutti del proprietario, e le regole
le applicano i guard:

* i cinque verbi dell'operatore:
  [fn_crea_riga_contabile](/dbzero/pagamenti/funzioni/fn_crea_riga_contabile),
  [fn_modifica_riga_contabile](/dbzero/pagamenti/funzioni/fn_modifica_riga_contabile),
  [fn_abbina_riga_contabile](/dbzero/pagamenti/funzioni/fn_abbina_riga_contabile),
  [fn_cambia_stato_riga_contabile](/dbzero/pagamenti/funzioni/fn_cambia_stato_riga_contabile),
  [fn_elimina_riga_contabile](/dbzero/pagamenti/funzioni/fn_elimina_riga_contabile). Non lavorano le
  righe di una distinta prodotta dal sistema
  ([script.fn_check_riga_contabile_lavorabile](/dbzero/script/funzioni/fn_check_riga_contabile_lavorabile)), e
  correggono i fatti solo su una compilata a mano e in bozza
  ([script.fn_check_riga_contabile_modificabile](/dbzero/script/funzioni/fn_check_riga_contabile_modificabile));
* la registrazione ([fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna),
  dietro [fn_posta_contabile](/dbzero/pagamenti/funzioni/fn_posta_contabile)), che svuota
  l'attribuzione provvisoria delle sospese, scrive i movimenti e poi porta le righe a `POSTATA`
  e `DA_ATTRIBUIRE`;
* [fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe), che scrive storni e
  destinazioni in una distinta nuova;
* [fn_chiudi_scartata](/dbzero/pagamenti/funzioni/fn_chiudi_scartata), che scrive l'esito di una
  scartata;
* [vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura),
  che crea e aggiorna le righe del giro dei fondi in `ABBINATA`;
* [fn_conferma_sistemazione](/dbzero/pagamenti/funzioni/fn_conferma_sistemazione), che scrive le
  righe della distinta di una sistemazione;
* [vendite.fn_applica_cancellazione_fondo_fattura](/dbzero/vendite/funzioni/fn_applica_cancellazione_fondo_fattura),
  che cancella le righe di un atto di fondo.

La riga nasce `ABBINATA` quando ha la destinazione, `DA_ABBINARE` quando non l'ha: lo dice la
bandiera `nascita_ammessa` del catalogo, e lo pretende
[trgfn_vendite_contabili_righe_guard_nascita](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_nascita).
Le righe di un ripensamento nascono anche sospese o scartate. In uno stato con movimento
(`POSTATA`, `DA_ATTRIBUIRE`) invece non nasce, e ci entra solo col suo movimento coerente
([trgfn_vendite_contabili_righe_guard_movimento](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_movimento)).

---

### ⭐ Il legame con l'atto di fondo è una colonna, non un valore nel `meta`

`fondo_source_id` è una relazione vera: integrità, indice, garanzia che l'atto esista. Il
legame è **portante**, perché l'atto passa a `ESEGUITO` leggendolo
([trgfn_vendite_contabili_righe_marca_fondo_eseguito](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_marca_fondo_eseguito)):
quando la riga entra in uno stato registrato, l'atto citato diventa una cosa fatta, e lo fa il
trigger, non il chiamante.

⚠️ La chiave esterna è **`NO ACTION`** di proposito: cancellare un atto pretende di aver prima
cancellato le sue righe. È l'ordine che
[vendite.fn_applica_cancellazione_fondo_fattura](/dbzero/vendite/funzioni/fn_applica_cancellazione_fondo_fattura),
sede unica dei `DELETE` del giro dei fondi, rispetta (righe contabili, poi fondo applicato, poi
atto). Una chiave differita avrebbe *nascosto* l'ordine invece di dichiararlo.

ℹ️ Da non confondere con l'origine `FONDO_FATTURA` scritta nel `meta`, che resta: quella
dice **da quale processo** nasce la riga, la colonna **a quale atto** appartiene.

---

### ✂️ Una riga si elimina solo da una bozza manuale

Una riga si **elimina** (con `attivo = false`, e il `DELETE` fisico passa dalla stessa
regola) **solo** se la sua distinta è **`MANUALE` in `BOZZA`**. Non è uno stato: `SCARTATA` dice un'altra
cosa, *denaro arrivato, non nostro*, e conta nella quadratura; una riga digitata male su una
bozza non è un fatto, e si toglie.

I motivi del rifiuto li dice
[script.fn_check_riga_contabile_eliminabile](/dbzero/script/funzioni/fn_check_riga_contabile_eliminabile),
che li prende dalla sua metà su distinta
([fn_check_riga_contabile_eliminabile_su_distinta](/dbzero/script/funzioni/fn_check_riga_contabile_eliminabile_su_distinta),
sede unica del predicato), in quest'ordine: distinta annullata, distinta finale, distinta non
manuale, distinta validata. Il guard che li solleva è
[trgfn_vendite_contabili_righe_guard_contenuto](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_contenuto).
Il backend legge gli stessi motivi per spegnere il cestino col perché: tooltip e rifiuto non
possono divergere.

⚠️ Il `DELETE` ha **un** passaggio legittimo: il giro dei fondi cancella le righe del suo atto
sotto una distinta `GENERATA`. Lo apre la primitiva del fondo, che gira come proprietario: accende la
GUC transazionale `zeroerp.allow_contabile_riga_delete_override` con l'id del suo atto, e il guard
lascia passare solo le righe di quell'atto, e solo al proprietario. L'applicazione che accende la
GUC da sé non apre niente. Il resto sta nella scheda del guard.

---

### 🧊 Sotto una manuale validata i fatti sono fermi, le decisioni no

Sotto una `MANUALE` **validata** il contenuto è **fermo**: niente righe nuove, niente modifiche
ai **fatti** (importo, le tre date, riferimento), niente eliminazioni né spostamenti, finché non
torna in bozza. Le **decisioni** (stato, abbinamento, rata, forzatura, motivi) restano libere:
non toccano la quadratura, e il posting muove lo stato mentre la distinta è ancora validata.

Sotto una distinta **chiusa** (registrata) o **annullata** le righe non si toccano, e non ve ne
entrano di nuove: sotto la registrata ogni riga ha avuto il suo esito e si ripensa, sotto
l'annullata il documento non è mai successo. L'unica scrittura sotto la registrata è l'esito di
una scartata, dal suo verbo. Le regole stanno in
[trgfn_vendite_contabili_righe_guard_distinta_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_distinta_finale).

---

### 🔒 Chi la vede: due strade in OR

La policy `rls_vendite_contabili_righe_perimetro_incasso` vale per ogni comando (`FOR ALL`),
apre solo alla veste `OPERATORE` (fail-closed), e ammette una riga per **due strade**, nessuna
ridondante.

| | Strada | Copre |
| --- | --- | --- |
| **1** | l'**emittente della distinta** | la riga `DA_ABBINARE`, che fattura non ha, anche su una distinta senza canale; le righe delle distinte interne |
| **2** | la **fattura** della riga, quando c'è | la riga sul proprio documento finita sulla distinta di un altro |

⭐ **La prima è la ragione per cui il perimetro passa dalla distinta**: con la sola fattura, la
coda «da abbinare» sarebbe invisibile a tutti. La distinta sa di chi è, quindi anche una distinta
senza canale (l'operatore che digita incassi a mano) e una distinta interna (fondo fattura,
compensazione) appartengono al loro emittente, e le loro righe con lei.

⚠️ **La seconda serve a un caso strutturale.** Fa vedere la riga sul proprio documento finita
sulla distinta di un altro, cioè un abbinamento sbagliato: senza, il saldo direbbe che quel
denaro non è arrivato **e non ci sarebbe modo di scoprire perché**. ⭐ E serve
alla **bilancia**: una riga che sparisse dalla propria distinta romperebbe la quadratura col totale
dichiarato, e la verifica darebbe un allarme falso ogni volta.

Entrambe le strade chiedono l'emittente a
[script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id)
(dalla distinta e dalla fattura) e lo confrontano col perimetro dell'utente, calcolato una volta
per istruzione.

⭐ **La policy nasconde, i trigger rifiutano.** Due guard di scrittura
([script.trgfn_guard_emittente_scope](/dbzero/script/funzioni/trgfn_guard_emittente_scope)), uno
sulla fattura e uno sulla distinta, perché nessuno dei due copre l'altro: col solo primo il
presidio si accenderebbe *dopo* che il lavoro è finito, col solo secondo si potrebbe abbinare
denaro **proprio** alla fattura **di un altro**.

⚠️ Chi vede una riga dalla fattura **non vede la sua distinta**. I guard delle righe che
giudicano la distinta (`guard_distinta_finale`, la porta 2 di `guard_contenuto`) ne leggono stato
e origine fuori dalla row security, con
[script.fn_get_contabile_stato_origine](/dbzero/script/funzioni/fn_get_contabile_stato_origine):
letta con i diritti di chi scrive, la distinta non ci sarebbe, e il guard lascerebbe passare.

---

### ⚠️ Che cosa oggi non copre

* **Lo stato del documento non si guarda.** Una riga si abbina alla rata di una fattura ancora in
  bozza come a quella di una fattura emessa.

---

### Test

* `db/pgtap/rls/test-rls-pagamenti-perimetro.sql` — il perimetro delle righe: la riga da
  abbinare visibile al suo emittente e non all'altro, la distinta interna e la manuale senza
  canale che seguono la testata, la scrittura sulla distinta di un altro rifiutata.
* `db/pgtap/pagamenti/test-righe-contabili-eliminazione-v1.sql` — eliminazione dalla bozza
  manuale e congelamento sotto la validata.
* `db/pgtap/pagamenti/test-righe-contabili-verbi-v1.sql` — i cinque verbi, la nascita, il cliente,
  i due decimali, la forzatura che cade.
* `db/pgtap/pagamenti/test-abbinamento-rata.sql` — rata, capienza e forzatura.
* `db/pgtap/vendite/test-fondo-fattura-eseguito.sql` — il legame con l'atto nella colonna
  `fondo_source_id`, e non più nel `meta`.
* `db/pgtap/pagamenti/test-ripensamento-righe-v1.sql` — storni e destinazioni del ripensamento,
  la riga ripensata una volta sola, l'esito della scartata scritto una volta.
* `db/pgtap/pagamenti/test-registrazione-presidi-v1.sql` — una riga non entra né nasce in uno
  stato con movimento senza il suo movimento; le colonne del ripensamento e dell'esito rifiutate
  fuori dai loro verbi.
* `db/pgtap/pagamenti/test-righe-distinta-annullata-congelate-v1.sql` — le righe ferme sotto
  l'annullata e sotto la chiusa.

---

### Note di migrazione

* 2026-08-21 — `fondo_source_id` diventa una colonna con chiave esterna; prima era una stringa
  nel `meta`, senza integrità né indice, e la leggevano già tre funzioni. Il legame è diventato
  portante quando l'atto di fondo ha preso lo stato `ESEGUITO`.
* 2026-08-22 — arrivano `scadenza_id`, `forzata` e `motivo_forzatura` (abbinamento alla rata).
* 2026-08-22 — la row security si accende; lo stesso giorno una terza strada («né documento né
  canale») corregge il rifiuto, in `WITH CHECK`, della riga da abbinare su una distinta manuale
  senza canale.
* 2026-09-14 — eliminazione e congelamento del contenuto.
* 2026-09-15 — la distinta porta il suo emittente: la terza strada è morta per costruzione e viene tolta; la prima strada smette di leggere
  il canale e legge l'emittente della distinta. Una distinta interna, che prima rispondeva
  `false` sulla prima strada, ora è del suo emittente.
* 2026-09-30 — sotto una distinta annullata le righe si leggono soltanto.
* 2026-10-18 — la policy chiede l'emittente al risolutore invece che agli adattatori per riga;
  forma e strade invariate.
* 2026-10-21 — il predicato dell'eliminazione passa nella metà su distinta della check.
* 2026-12-14 — revisione pagamenti, giro 2b: arrivano le colonne del ripensamento e dell'esito
  dello scarto. Le righe sotto una distinta chiusa smettono di lavorarsi (prima si sospendevano,
  si scartavano, si riprendevano e una sospesa si registrava in ritardo), e la distinta di
  correzione, che scriveva le righe di segno opposto in `DA_ABBINARE`, lascia il posto al
  ripensamento. Una riga entra in `POSTATA` solo col suo movimento.
* 2026-12-15 — revisione pagamenti, giro 3: le righe si scrivono dai verbi e l'applicazione perde la
  scrittura diretta. Arrivano il guard della nascita, quello del cliente, il limite di due decimali e
  il motivo solo con la forzatura; `fondo_source_id` si scrive solo dal giro dei fondi.

---

{% include-markdown "signature-core.md" %}
