## 📘 Documentazione Concettuale – Funzione `script.fn_check_articolo_riga`

> **Ultimo aggiornamento**: 31 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.nature_vendita](/dbzero/config/tabelle/nature_vendita) — le destinazioni
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — la distinta, il documento `ARTICOLO`
>
> Approfondimento funzioni:
>
> * [script.trgfn_righe_guard_articolo_ammesso](/dbzero/script/funzioni/trgfn_righe_guard_articolo_ammesso) — il guard delle righe che la chiama
> * [catalogo.trgfn_articoli_componenti_guard_componente](/dbzero/catalogo/funzioni/trgfn_articoli_componenti_guard_componente) — il guard della distinta che la chiama
> * [script.trgfn_righe_natura_vendita](/dbzero/script/funzioni/trgfn_righe_natura_vendita) — la natura della riga, che questa check giudica
> * [script.fn_articolo_riga_contesto](/dbzero/script/funzioni/fn_articolo_riga_contesto) — la metà documento che compone
> * [script.fn_check_articolo_riga_su_contesto](/dbzero/script/funzioni/fn_check_articolo_riga_su_contesto) — la metà dei motivi che compone
> * [script.fn_check_riga_documento_su_contesto](/dbzero/script/funzioni/fn_check_riga_documento_su_contesto) — la riga intera, per chi rilegge le righe già scritte
> * [catalogo.fn_articoli_ammessi](/dbzero/catalogo/funzioni/fn_articoli_ammessi) — il picker, che chiama le due metà
>
> Guide:
>
> * [Uso di obsoleto](/guide/uso-di-obsoleto) — l'articolo ritirato
> * [Distinta dei kit](/guide/distinta-dei-kit) — il kit e i suoi componenti

---

### 🎯 Scopo Principale

Dice perché un articolo non può stare in una riga di un documento: `[]` vuol dire ammesso,
altrimenti l'elenco ordinato dei motivi.

È la **sede unica** della regola: la chiamano i guard di tabella, che sollevano il primo motivo, e
il picker degli articoli mostra lo stesso motivo prima della scelta. Picker e guard non possono
dissentire, perché leggono la stessa regola. Il primo motivo è lo stesso per tutti perché
**l'ordine dell'elenco è il contratto**, ed è scritto qui, non deciso dai nomi dei trigger. Ogni
motivo porta `codice`, `reason`, `reason_key`, `dettaglio` e `valori`.

---

### ⭐ Il primo motivo, per ogni documento: l'articolo ritirato

In una **scelta nuova** (`p_scelta_nuova` vero) il primo motivo, in tutti i documenti, è
l'articolo ritirato secondo `obsoleto_dal` (`E_ARTICOLO_OBSOLETO`). Lo passano il guard di riga,
il guard della distinta e il picker. Chi giudica righe che esistono già (emissione, push,
attivazione, correzione di struttura) non lo passa: la riga esistente e la derivata restano. Le
tabelle qui sotto elencano i motivi che seguono.

---

### Le regole di preventivo, ordine e bolla

| # | Motivo | Documenti | Codice |
| --- | --- | --- | --- |
| 1 | l'articolo vive solo dentro un kit | tutti | `E_ARTICOLO_SOLO_COMPONENTE` |
| 2 | il kit non ha una distinta da oggi in poi | tutti | `E_ARTICOLO_KIT_SENZA_COMPONENTI` |
| 3 | la ricorrenza va in offerta | `PREVENTIVO` | `E_VENDITA_RIGA_RICORRENTE_USA_OFFERTA` |
| 3 | solo merce oppure un articolo-onere | `ORDINE_VENDITA`, `DDT_VENDITA` | `E_RIGA_NATURA_NON_AMMESSA` |

Prima il solo componente: «usa il kit» viene prima di «va altrove». Il kit senza distinta viene subito
dopo: non si vende in nessun documento.

**Il kit senza distinta.** «Senza distinta» vuol dire senza un legame attivo in vigore oggi o in
futuro ([catalogo.fn_articolo_padre_di_distinta_da_oggi](/dbzero/catalogo/funzioni/fn_articolo_padre_di_distinta_da_oggi),
la stessa finestra dei guard della distinta): un kit con la sola distinta passata è fuori, uno con
la sola distinta futura no. La distinta **alla data del documento** la giudica l'inizializzazione
dei componenti (`E_DOC_COMPOSITO_BOM_VUOTA`): la check rifiuta solo ciò che l'init rifiuterebbe a
ogni data da oggi, e il caso «componenti che ci sono, ma non a quella data» resta all'init.

**Ordine e bolla** ammettono la merce (la natura va all'ordine, secondo
[script.fn_natura_e_merce](/dbzero/script/funzioni/fn_natura_e_merce)) e l'articolo-onere, cioè
quello con una causale d'onere: un addebito come il trasporto, la cui natura non è mai merce. Un
servizio che non è un onere resta fuori.

La natura giudicata è **quella della riga** (`p_natura_vendita_id`, la natura congelata con cui
la riga è stata venduta), se il chiamante la passa; altrimenti quella dell'articolo, come per
una riga che ancora non esiste.

Sono tutti **motivi di articolo**: dipendono solo dall'articolo e dal documento, non dagli
altri campi della riga. È ciò che permette al picker di usarli prima che la riga esista.

---

### Le regole di offerta e contratto

La riga è un'**eccezione al listino** del documento, e il tipo d'eccezione (un valore della
riga, `p_tipo_eccezione`, obbligatorio qui) decide le regole.

| # | AGGIUNTA, OVERRIDE e ADESIONE (la riga vende) | Codice |
| --- | --- | --- |
| 1 | l'articolo vive solo dentro un kit | `E_ARTICOLO_SOLO_COMPONENTE` |
| 2 | il kit non ha una distinta da oggi in poi | `E_ARTICOLO_KIT_SENZA_COMPONENTI` |
| 3 | la tipologia dell'articolo non è della utility del documento | `E_RIGA_TIPOLOGIA_FUORI_UTILITY` (composta da `script.fn_check_riga_erogazione`) |
| 4 | l'articolo non ha nessuna erogazione ammessa | `E_ARTICOLO_SENZA_EROGAZIONE` |
| 5 | AGGIUNTA di un articolo già nel listino | `E_CONTRATTO_AGGIUNTA_GIA_IN_LISTINO` |
| 5 | ogni tipo che non è AGGIUNTA: documento senza listino / articolo fuori listino | `E_RIGA_ECCEZIONE_SENZA_LISTINO` / `_FUORI_LISTINO` |

| # | ESCLUSIONE (la riga toglie un articolo dal listino) | Codice |
| --- | --- | --- |
| 1 | l'articolo è il componente di un kit del listino: si esclude il kit | `E_CONTRATTO_ESCLUSIONE_FIGLIO_BUNDLE_VIETATA` (composta da `script.fn_check_esclusione_articolo_documento`) |
| 2 | documento senza listino / articolo fuori listino | `E_RIGA_ECCEZIONE_SENZA_LISTINO` / `_FUORI_LISTINO` |

* **«Nel listino»** vuol dire una riga della versione operativa **espansa**
  ([vendite.fn_espandi_listino_versione](/dbzero/vendite/funzioni/fn_espandi_listino_versione)):
  le righe standalone **e** i kit, che stanno nel listino coi loro componenti. È la stessa base su
  cui il drawer applica le eccezioni
  ([vendite.fn_documento_righe_preview](/dbzero/vendite/funzioni/fn_documento_righe_preview)):
  un'eccezione fuori da lì non comparirebbe.
* L'ESCLUSIONE non giudica solo componente e tipologia: escludere una riga non la vende, e
  togliere una riga sbagliata è un bene.
* La **natura** non è una regola di offerta e contratto: il perimetro lo dicono tipologia ed
  erogazioni.
* Il listino e la utility si leggono dalla testata **salvata** del documento, non dal form.

---

### Le regole di versione di listino

| # | Versione di listino (`LISTINO_VERSIONE`, la riga di `vendite.listini_righe`) | Codice |
| --- | --- | --- |
| 1 | l'articolo vive solo dentro un kit | `E_ARTICOLO_SOLO_COMPONENTE` |
| 2 | composito: nella versione entra coi componenti, non come riga | `E_LISTINO_RIGA_COMPOSITO_VIETATO` |
| 3 | tipologia mancante, o diversa da quella del listino | `E_ARTICOLO_TIPOLOGIA_MANCANTE` / `_INCOMPATIBILE` |

---

### Le regole della distinta

Il documento è `ARTICOLO`, la riga è un legame di `catalogo.articoli_componenti`, e la testata è
l'articolo padre (`p_articolo_padre_id`, obbligatorio).

**Il padre deve essere composito.** Lo giudica il lato documento
(`script.fn_articolo_riga_contesto`) prima di ogni motivo: un padre inesistente o non composito
non ha una distinta, e la check solleva `E_ARTICOLO_NON_COMPOSITO` (campo `prodotto_id`) invece
di restituire motivi. Il guard della distinta chiama la check a ogni composizione nuova (un legame
che nasce, che si riattiva, o la cui fine si allontana), quindi il padre non composito è rifiutato
in tutti questi casi.

| # | Il componente | Codice |
| --- | --- | --- |
| 1 | è il padre stesso | `E_BOM_COMPONENTE_PADRE` |
| 2 | è composito: la distinta ha un livello solo | `E_BOM_COMPONENTE_COMPOSITO` |
| 3 | ha un'IVA diversa dal padre | `E_BOM_IVA_DISCORDANTE` |

Nella distinta il «solo componente» è il caso normale, non un motivo. Un padre «solo componente»
non è un caso a parte: l'anagrafica gli impedisce di essere composito, e quindi è già un padre non
composito.

---

### La promo

Una promo si crea solo se il calcolo del prezzo la può applicare.

| # | Promo (`PROMO_ARTICOLO`, la riga di `vendite.promo_articoli`) | Codice |
| --- | --- | --- |
| 1 | l'articolo vive solo dentro un kit: non ha un prezzo suo, e dentro un kit il calcolo del prezzo non applica le promo | `E_PROMO_ARTICOLO_SOLO_COMPONENTE` |

Il **composito** invece è ammesso: riceve un prezzo suo quando il contratto ha un'eccezione su di
lui (AGGIUNTA o OVERRIDE), e su quel prezzo la promo si applica. Il documento qui non si legge: la
promo non ha una testata.

---

### La vetrina del negozio

Che cosa si può mettere in vendita nel negozio dell'area clienti.

| # | Vetrina (`ARTICOLO_VENDIBILE`, la riga di `shop.articoli_vendibili`) | Codice |
| --- | --- | --- |
| 1 | la natura dell'articolo non è merce | `E_SHOP_ARTICOLO_NON_MERCE` |

Il cliente compra merce, e la riga d'ordine che ne nasce è merce. L'**articolo-onere**, che ordine e bolla
ammettono, qui non entra: sull'ordine lo scrive un operatore. Prima di questo motivo viene quello comune
dell'articolo ritirato, quando la scelta è nuova. Il documento non si legge: la riga della vetrina non ha una
testata. La regola la leggono il picker di «Metti in vendita» e il verbo
[shop.fn_vendibile_scrivi](/dbzero/shop/funzioni/fn_vendibile_scrivi), che ne solleva il primo motivo.
Il solo componente e il kit senza distinta qui non sono motivi: si possono segnare in vendita, e li tiene fuori
dal catalogo del cliente la regola della vetrina
([shop.fn_articoli_in_vista](/dbzero/shop/funzioni/fn_articoli_in_vista)).

---

### Due metà: il documento e i motivi

La check è la composizione di due funzioni:

* `script.fn_articolo_riga_contesto` valida i parametri e legge **il lato documento** (listino
  operativo, versione espansa, tipologia del listino, padre della distinta);
* `script.fn_check_articolo_riga_su_contesto` scrive **i motivi** di un articolo su quel
  contesto.

Serve al picker: valuta molti articoli sullo stesso documento, e il documento lo legge una volta
sola invece che per ogni articolo.

⚠️ **La forma della delega conta.** La check assegna il risultato di
`script.fn_check_articolo_riga_su_contesto` al proprio elenco di motivi:
[dbops.vw_funzioni_check_codici](/dbzero/dbops/views/vw_funzioni_check_codici) eredita i codici
della funzione delegata solo da una delega scritta come assegnazione o come concatenazione verso
una `fn_check_*`. Riscritta in un'altra forma, la funzione risulterebbe senza i suoi codici.

---

### Il significato dei parametri

* `p_documento`: il codice del tipo di documento (`PREVENTIVO`, `ORDINE_VENDITA`, `DDT_VENDITA`,
  `OFFERTA_COMMERCIALE`, `CONTRATTO`, `LISTINO_VERSIONE`, `ARTICOLO` per la distinta,
  `PROMO_ARTICOLO`); un altro valore solleva `E_DOC_TIPO_NON_GESTITO`.
* `p_documento_id`: la testata; per la versione di listino è la versione.
* `p_tipo_eccezione`: obbligatorio per offerta e contratto (`E_PARAMETRO_INVALIDO`), ignorato
  per gli altri documenti.
* `p_articolo_padre_id`: il padre della distinta, obbligatorio per `ARTICOLO`
  (`E_PARAMETRO_INVALIDO`).
* `p_scelta_nuova`: la riga è una scelta nuova, e un articolo ritirato è un motivo; falso per
  default, che è il caso di chi giudica righe esistenti.
* Articolo nullo o inesistente: nessun motivo, parla la FK.

---

### Test

* `db/pgtap/vendite/test-righe-articolo-ammesso-v1.sql` — i motivi di preventivo, ordine e bolla,
  dal guard.
* `db/pgtap/vendite/test-righe-eccezioni-articolo-ammesso-v1.sql` — offerta e contratto.
* `db/pgtap/catalogo/test-listino-distinta-articolo-ammesso-v1.sql` — versione di listino e
  distinta.
* `db/pgtap/catalogo/test-articoli-ammessi-picker-v1.sql` — il picker dice lo stesso motivo.
* `db/pgtap/script/test-ammissione-articoli-onere-righe-v1.sql` — l'articolo-onere su ordine e
  bolla.
* `db/pgtap/catalogo/test-distinta-alla-data-v1.sql` — il kit senza una distinta da oggi in poi.
* `db/pgtap/shop/test-negozio-letture-e-prezzo-v1.sql` (36-39) — la vetrina del negozio.

---

### Note di migrazione

* 2026-10-13 — nasce la sede unica della regola, per offerta e contratto, poi per versione di
  listino e distinta.
* 2026-10-14 — il corpo si divide in due metà, si aggiunge la promo e nasce il motivo del kit
  senza componenti.
* 2026-11-03 — ordine e bolla ammettono anche l'articolo-onere.
* 2026-11-05 — il motivo comune dell'articolo ritirato, solo nelle scelte nuove.
* 2026-11-09 — nella distinta il padre non composito lo rifiuta il lato documento: prima restava a
  un guard sul legame, che la riattivazione non attraversava. Lo stesso giorno il kit senza
  componenti passa a guardare la distinta da oggi in poi: prima bastava un legame attivo in
  qualunque periodo, anche chiuso.
* 2026-12-31 — la vetrina del negozio è un documento della check (`ARTICOLO_VENDIBILE`): la regola «solo merce»
  esce dal verbo della vetrina, e la legge anche il picker.

---

{% include-markdown "signature-core.md" %}
