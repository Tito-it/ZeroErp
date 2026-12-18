# Collaudo in-app · Listini e prezzi: i kit, l'approvazione del prezzo, la sola lettura

> **Ultimo aggiornamento**: 18 dicembre 2026 (§8, la versione finita dalle date e i prezzi bloccati)

> **Cos'è.** Il copione della validazione a video del pricing (listini, contratti, promo,
> distinta dei kit, prezzo manuale e sua approvazione): si tiene aperto accanto
> all'applicazione e si spunta, dall'alto in basso. Non è il piano: il *perché* sta in
> [sviluppo-listini-v5.md](../work-done/2026/sviluppo-listini-v5.md) (il modello),
> [modello-componenti-bom.md](../manual/modello-componenti-bom.md) (i kit),
> [brief-db-componenti-relaxed-override.md](../work-done/2026/brief-db-componenti-relaxed-override.md)
> (il componente senza listino) e nella doc del DB di
> [vendite.contratti](/dbzero/vendite/manual/contratti) e
> [vendite.promo_articoli](/dbzero/vendite/manual/promo_articoli). Il §8 viene da
> [brief-db-listino-versione-chiusa-dalle-date.md](../work-done/2026/brief-db-listino-versione-chiusa-dalle-date.md),
> archiviato il 2026-12-18: lì stanno le decisioni (D-1 … D-12, P-1 … P-4, B-1 … B-3).
>
> Qui c'è solo **cosa fare, cosa deve succedere, e cosa fare se non succede**.
>
> **Da dove viene.** Sostituisce il piano di test di aprile,
> [sviluppo-listini-v5-test-ui.md](../work-done/2026/sviluppo-listini-v5-test-ui.md), archiviato il
> 2026-12-06. Di quel piano **non si ripete** ciò che è già passato (§1) né ciò che un altro collaudo ha
> già coperto: il prezzo in attesa o rifiutato che tiene il documento in bozza è passato il 2026-10-24 in
> [collaudo-in-app-capability-annidata-e-prezzi-autorizzati](../work-done/2026/collaudo-in-app-capability-annidata-e-prezzi-autorizzati.md).
>
> **Perché esiste.** Il pricing è chiuso a codice su tutti i lati, ma **i kit non sono mai stati
> provati a video** (il §3.4 del piano di aprile non è mai partito), e il **giro dell'approvazione**
> (chiedere, la coda, approvare, rifiutare) è stato provato solo nel pezzo che blocca il documento. In
> mezzo il codice è cambiato: il contratto non ha più la scelta A/B/C, la distinta si chiude dal verbo
> del DB e non da un PATCH, il componente senza listino è ammesso a chi può fissare il prezzo.
>
> **Stato**: ✏️ scritto il 2026-12-06 rileggendo il codice; il §8 aggiunto il 2026-12-18; **da eseguire**.
> **Ambiente**: sviluppo (`dbdev`).
> **Utenti**: tre, descritti nel ⛔ qui sotto. ⚠️ **Non il super admin** per i §4 e §6: passa
> senza azioni, e i casi dei permessi sarebbero verdi per costruzione.
> **Dove**: Amm. Software → *Categorie clienti*, *Matrice categorie listini*; Catalogo → *Articoli*;
> Vendite → *Listini*, *Contratti*, *Offerte*, *Promo articoli*, *Preventivi*, *Approvazioni prezzo*.

---

## ⛔ Prima di cominciare

**Gli utenti.** «Junior» e «Senior» non sono ruoli del modello: sono due operatori che differiscono
per **due azioni di processo** dell'area Vendite.

| | Admin | Junior | Senior (approva) |
| --- | --- | --- | --- |
| Super admin (binding al profilo `SUPER_ADMIN`, 9100) | sì | no | no |
| Area Vendite | — | scrittura | scrittura |
| Area Amm. Software | scrittura | bloccata | bloccata |
| `prezzo_override_manuale` (9) | — | **no** | **sì** |
| `approva_prezzo_override` (10) | — | **no** | **sì** |
| `emetti_preventivo` (40) | — | sì | sì |
| Azienda (emittente) | nessuna | la stessa del Senior | la stessa del Junior |

* Il super admin è il **binding** al profilo `SUPER_ADMIN`: dal 2026-11-24 il flag `is_superuser`
  di Django non concede più niente.
* I due operatori si costruiscono come Admin: un profilo per ciascuno (Vendite in scrittura, le altre
  aree bloccate, le azioni della tabella), l'utente, l'azienda, il binding.
* **Prova degli utenti**: il Junior non vede la voce *Approvazioni prezzo* e, se cambia il prezzo di
  una riga, riceve `E_PRICING_OVERRIDE_NON_AUTORIZZATO`; il Senior vede la voce e salva il prezzo.

**I parametri.** `VENDITE_MAX_SCONTO_PCT` e `VENDITE_MAX_MAGGIORAZIONE_PCT` nascono a `0` nel seed: per
questo copione mettili a **10** e **5**.

**Il dato dei kit (§3).** Va costruito; si costruisce una volta e serve a tutto il §3:

* l'articolo kit `ART-COMP-001` con la distinta:
  * `ART-CTR-OBB1`: obbligatorio, esposto in fattura, `coeff_qta` 1, pz, IVA 22%;
  * `ART-LAV-OBB2`: obbligatorio, **non** esposto, `coeff_qta` 4, h, IVA 22%;
  * `ART-EXTRA-OPZ`: facoltativo, esposto, `coeff_qta` 1, pz, IVA 22%;
* sul listino del cliente le righe dei componenti: `ART-CTR-OBB1` 200 €/pz, `ART-LAV-OBB2` 75 €/h,
  `ART-EXTRA-OPZ` 40 €/pz; nessun prezzo «di kit» per ora (serve al §3.4);
* un preventivo in **bozza** per un cliente della categoria del listino, con utility e azienda.

---

## 1. Già passato: non si ripete

Passato fra aprile e maggio 2026 sul piano di aprile, che tiene le spunte:

* **Il setup del pricing**: categorie clienti, matrice categorie ↔ listini, listini con le versioni,
  contratto con listino e variazione globale, contratto senza listino che non si attiva senza righe,
  promo, articolo kit con la distinta.
* **Il pricing a video**: il prezzo proposto dal risolutore e la sua origine (la promo batte tutto), il
  prezzo manuale del Senior e il rifiuto del Junior, il suggerimento dei limiti di sconto e
  maggiorazione in italiano e in inglese, il messaggio dello sconto oltre il limite, il test del
  risolutore dalla lista dei listini.
* **La distinta che non si modifica**: niente «Elimina» sulla riga, «Chiudi riga» e «Duplica come
  nuova versione».

Il §2 ripassa i soli punti il cui codice è cambiato dopo quella spunta.

## 2. Da ripassare: il codice è cambiato dopo la spunta

### 2.1 Il contratto senza listino (non c'è più la scelta A/B/C)

Dal 2026-05-15 la forma del contratto la deriva il DB dai campi compilati: senza listino è
«negoziato», con il listino è «con listino». Il selettore A/B/C non esiste più.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **2.1.1** | Contratti → nuovo, **senza listino** → salva | Nasce in bozza; nessun selettore A/B/C nel form | Il selettore c'è = è tornato un componente ritirato |
| **2.1.2** | Attivalo senza righe | Rifiutato: `E_CONTRATTO_NEGOZIATO_PURO_SENZA_RIGHE` | — |
| **2.1.3** | Aggiungi una riga con articolo, unità e **prezzo**; riattiva | Attivo | — |
| **2.1.4** | Da un utente **senza** `emetti_contratto` (42), su un contratto in bozza | Il pulsante di attivazione è **spento** col motivo nel tooltip | Pulsante assente invece che spento = un `v-if` sullo stato |

### 2.2 Chiudere una riga della distinta (dal verbo del DB)

Dal 2026-11-10 «Chiudi riga» e «Duplica» passano entrambi dal verbo `catalogo.fn_chiudi_legame_distinta`:
un componente che ha prezzi «di kit» oltre la data di chiusura **non si chiude in silenzio**.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **2.2.1** | Distinta di un kit, una riga **senza** prezzi di kit → kebab «Chiudi riga», data oggi | La data di fine si scrive, toast | — |
| **2.2.2** | Stesso dialog, data di fine **prima** dell'inizio | Rifiutata: `E_DATA_AL_MINORE_DAL` | Il codice è `E_BOM_VALIDO_AL_INVALIDO` = gira un guard ritirato il 2026-09-24 |
| **2.2.3** | Dopo il §3.4: «Chiudi riga» su `ART-LAV-OBB2`, che ha un prezzo di kit oltre la data | Si apre l'**elenco dei prezzi** coinvolti (`E_BOM_CHIUSURA_CON_PREZZI`); la conferma chiude | Errore secco invece dell'elenco = il dialog di conferma non riconosce `confirm_and_retry` |
| **2.2.4** | Kebab «Duplica come nuova versione» su una riga aperta | Si chiude la sorgente, poi si apre il form della nuova versione coi campi copiati e l'inizio al **giorno dopo** | Form vuoto = la copia della sorgente non arriva |
| **2.2.5** | Cambia `coeff_qta` e salva | Due righe: la vecchia chiusa, la nuova aperta | — |

---

## 3. I kit nel preventivo

Il preventivo del ⛔, da utente **Senior** salvo dove detto. L'operatore **non sceglie** la
composizione: tutti i componenti validi alla data entrano attivi. Può solo cambiarne i prezzi, se ha
`prezzo_override_manuale`.

### 3.1 Tutto da listino

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **3.1.1** | Nuova riga, articolo `ART-COMP-001`, quantità 1 | Si apre il dialog dei componenti con **tutti e tre**, facoltativo compreso: 200, 75, 40 (origine listino), «In fattura» Sì / No / Sì. **Nessuna** casella «attivo» | Dialog che non si apre = il lookup non vede la distinta alla data |
| **3.1.2** | Guarda il riepilogo del dialog | **3 componenti, 540 €** (200 + 75·4 + 40) | — |
| **3.1.3** | Conferma | La riga mostra il riepilogo e «Modifica componenti»; il prezzo del kit è spento, «Calcolato dai componenti» | — |
| **3.1.4** | Salva | Riga creata. **Sul DB**: prezzo della riga 540; tre componenti, tutti attivi | Prezzo diverso dalla somma = il ricalcolo del padre non è scattato |
| **3.1.5** | Emetti, accetta; *Smistamento*: la riga del kit verso la fatturazione (commessa) | Toast «Preventivo inviato alla fatturazione» | — |
| **3.1.6** | Guarda il DB e lo stato | Tre attività in commessa, il facoltativo compreso; smistate tutte le righe, il preventivo è **evaso** | — |

### 3.2 Il prezzo di un componente cambiato a mano

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **3.2.1** | Nuova riga del kit, quantità 2 | Componenti a 2, 8, 2 | — |
| **3.2.2** | Porta `ART-LAV-OBB2` da 75 a 60 (dentro il limite) | Riepilogo **1080 €** (400 + 480 + 80) | — |
| **3.2.3** | Salva | **Sul DB**: origine di `ART-LAV-OBB2` `MANUALE`, le altre due listino | — |
| **3.2.4** | Da **Junior**, lo stesso cambio di prezzo | Rifiutato: `E_PRICING_OVERRIDE_NON_AUTORIZZATO` | — |
| **3.2.5** | Porta a 0 il componente **obbligatorio** | Il pulsante si spegne; se la richiesta parte, `E_DOC_COMPONENTE_OBBLIGATORIO_PREZZO_ZERO` | — |
| **3.2.6** | Porta a 0 il **facoltativo** | Ammesso | — |

### 3.3 Il componente senza listino

Togli dal listino la riga di `ART-EXTRA-OPZ` (o usa un componente che non ce l'ha).

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **3.3.1** | Da **Senior**: nuova riga del kit | Il componente arriva **senza prezzo**; lo scrivi a mano e la riga si salva | — |
| **3.3.2** | Da **Junior**: la stessa riga | La riga non si crea: `E_DOC_COMPONENTE_LISTINO_MANCANTE` | — |

### 3.4 Il prezzo «di kit» batte quello del componente da solo

Sul listino del cliente aggiungi il prezzo di `ART-LAV-OBB2` **dentro** `ART-COMP-001`: 50 €/h.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **3.4.1** | Nuova riga del kit, quantità 1 | `ART-LAV-OBB2` a **50** con l'origine «Listino bundle»; gli altri a 200 e 40. Riepilogo **440 €** | 75 invece di 50 = il risolutore non guarda il contesto del padre |
| **3.4.2** | Salva e guarda il DB | Origine di `ART-LAV-OBB2`: `LISTINO_BUNDLE` | — |
| **3.4.3** | Cambia la data del preventivo a un giorno fuori dalla validità di quel prezzo | `ART-LAV-OBB2` torna a 75 | — |

Ora si può fare il **2.2.3**.

### 3.5 La distinta scaduta

Chiudi a ieri (§2.2) la riga della distinta di `ART-CTR-OBB1`.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **3.5.1** | Nuova riga del kit, quantità 1 | Il dialog ha i **due** componenti rimasti: 340 € (75·4 + 40) | — |
| **3.5.2** | Chiudi a ieri anche le altre due righe; riprova | La riga **non si crea**, e il messaggio dice che il kit non ha componenti alla data (`E_DOC_COMPOSITO_BOM_VUOTA`) | — |
| **3.5.3** | Rimetti la distinta (nuove versioni, §2.2) | Il kit torna a funzionare | — |

### 3.6 Intorno al kit

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **3.6.1** | Guarda il riepilogo IVA del preventivo | Sempre visibile; una riga sola al 22% | — |
| **3.6.2** | Cambia la quantità del kit da 1 a 3 | I componenti diventano 3, 12, 3 | — |
| **3.6.3** | Cancella la riga del kit (preventivo in bozza) | Spariscono anche i componenti | — |
| **3.6.4** | Se un lotto di fatturazione è a portata: la fattura del kit | Il kit è una riga con l'importo; i componenti esposti sono righe descrittive **senza** importo; il totale non raddoppia | — |

---

## 4. Chiedere, approvare, rifiutare un prezzo

Ciò che blocca il documento mentre il prezzo aspetta (pulsanti spenti col motivo,
`E_DOC_PREZZO_PENDENTE`, `E_DOC_PREZZO_RIFIUTATO`) è **già passato** il 2026-10-24: qui si prova il
giro intorno.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **4.1** | Da **Junior**, preventivo in bozza: una riga con uno sconto del **25%** | `E_PRICING_SCONTO_ECCESSIVO` («sconto richiesto 25,00% — massimo ammesso 10%»), «Richiedi approvazione» acceso | Nessun limite = i parametri sono ancora a 0 (⛔) |
| **4.2** | «Richiedi approvazione» | Toast; la riga ha l'etichetta **In approvazione**, il tooltip porta il numero della pratica | — |
| **4.3** | Cambia la quantità della riga in attesa | Rifiutato: `E_RIGA_PREZZO_PENDENTE` | — |
| **4.4** | Da **Senior**: *Vendite → Approvazioni prezzo* | La pratica di 4.2 è in coda | Voce di menu assente = manca `approva_prezzo_override` |
| **4.5** | **Approva** con una nota | Toast; la pratica esce dalla coda | — |
| **4.6** | Da **Junior** | La riga è **Approvata**; il preventivo si emette | — |
| **4.7** | Ripeti 4.1-4.2 su un'altra riga; il Senior **rifiuta** con una motivazione | Da Junior la riga è **Rifiutata** | — |
| **4.8** | Da Junior: cambia il prezzo entro il limite e salva | Ammesso, e l'etichetta del rifiuto sparisce | Resta «Rifiutata» = il reset del rifiuto non è scattato (§7) |
| **4.9** | Da **Admin** (nessuna azienda): apri la coda | `E_APPROVAZIONE_PREZZO_NON_AMMESSA`: la coda è per azienda | — |

---

## 5. La sola lettura e l'accesso bloccato

### 5.1 Vendite in sola lettura

Un utente con Vendite in **lettura** e Amm. Software bloccata.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **5.1.1** | *Preventivi* | L'etichetta «Sola lettura»; niente «Nuovo» | — |
| **5.1.2** | Apri una riga | Campi spenti; in fondo solo «Chiudi» | Campi accesi = il drawer non legge `useInjectReadonly` |
| **5.1.3** | Se Catalogo è aperto in lettura: la distinta di un kit | Niente «Aggiungi», «Chiudi riga», «Duplica» | — |
| **5.1.4** | *Approvazioni prezzo* → «Approva» | La lista si vede; l'approvazione è rifiutata (manca `approva_prezzo_override`) | — |

### 5.2 Amm. Software bloccata

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **5.2.1** | Guarda il menu; scrivi a mano `/amm-software/categorie-clienti` | La voce non c'è; la pagina non si apre | — |

### 5.3 Un oggetto bloccato in un'area aperta

Vendite in scrittura, ma l'oggetto **contratto** bloccato.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **5.3.1** | *Contratti* | Al posto della lista il pannello dell'accesso negato; **nessuna** chiamata al BE nella scheda *Rete* del browser | Una chiamata parte = la lista non legge il permesso prima di caricare |
| **5.3.2** | *Preventivi*, *Promo articoli* | Liste normali | — |

---

## 6. Italiano e inglese

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **6.1** | Passa all'inglese dal profilo e ripassa a vista §3.1, §4.1, §4.2, §2.2 | Tradotti: limiti, approvazione, etichette dello stato del prezzo, dialog dei componenti, distinta | Una chiave grezza a video = manca in `en.json` |
| **6.2** | Torna all'italiano | — | — |

---

## 7. 🔴 I punti già noti, da confermare a video

- **Il reset del rifiuto sta solo nel BE del preventivo** (residuo del collaudo del 2026-10-24, in
  PROJECT_CONTEXT § «Aperto»): il 4.8 lo prova sul preventivo; su offerta, ordine e contratto non si
  prova qui.
- **Le prove «saltando l'interfaccia»** del piano di aprile (PATCH e DELETE diretti sulla distinta
  dalla console del browser) **non si fanno più**: la rotta di modifica e cancellazione della singola
  riga della distinta non esiste (`catalogo/api/urls.py`: solo lista, chiudi, chiusura, note). Le
  regole del DB le provano i pgTAP.
- **L'eccezione di riga del contratto si confronta col prezzo di listino** (D-10, decisa il 2026-12-17 «per il
  momento»): senza la variazione globale e senza la conversione alla periodicità della riga. Non è un difetto da
  segnalare; su una riga con periodicità diversa dal listino il confronto mette insieme importi di periodi diversi.

## 8. La versione di listino finita dalle date, e i prezzi bloccati

Dal 2026-12-17 una versione di listino ha due soli stati scritti, **bozza** e **attivata**; che sia finita lo
dicono le sue date, e nessun job la chiude più. A video lo stato è quello calcolato dal DB: **In bozza**,
**Futura**, **In vigore**, **Finita** (una versione è finita quando la sua fine è prima della data operativa).
Il contratto **segue il listino** e non una sua versione: una versione nuova cambia i prezzi dal suo primo giorno.
Fa eccezione il contratto (o l'offerta) a **prezzi bloccati**, che tiene la versione fissata per tutta la durata.

Da utente **Senior**, salvo dove detto.

**Il dato.** Un listino di prova, **diverso** da quello del ⛔ (qui le versioni si chiudono), con:

* `V1` attivata, finita **ieri**, con un prezzo di un articolo a 100;
* `V2` attivata dal giorno dopo la fine di `V1`, **senza fine**, lo stesso articolo a 110;
* un cliente della categoria del listino, con utility e azienda.

### 8.1 Lo stato visibile e «Prolunga»

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **8.1.1** | *Listini* → il listino di prova → tab delle versioni | `V1` **Finita**, `V2` **In vigore**; colore della cella e testata del dettaglio dicono lo stesso | Compare «Chiusa» o «Attiva» = un lettore legge ancora il codice dello stato e non le date |
| **8.1.2** | Ordina per stato | L'ordine è bozza, futura, in vigore, finita | — |
| **8.1.3** | Kebab di `V1` | La voce è **«Prolunga»** (non «Chiudi»), **spenta**: il listino ha già una versione dopo. Il motivo nel tooltip: «La versione è finita e il listino ne ha già una successiva…» | «Prolunga» acceso = la regola dell'ultima versione (D-2) non arriva al FE |
| **8.1.4** | Apri una riga di prezzo di `V1` | Campi spenti; il motivo dice che i prezzi di una versione finita sono la storia e non si cambiano | Riga modificabile = il guard della versione ferma non risponde |
| **8.1.5** | Su `V2` (in vigore, senza fine): «Chiudi» a ieri | Il dialogo «Chiudi versione»; con contratti che seguono il listino, l'avviso dei **contratti senza prezzi** (§8.4). Conferma: `V2` **Finita** | — |
| **8.1.6** | Ora `V2` è l'ultima ed è finita: kebab → **«Prolunga»** | Il dialogo «Prolunga versione», **senza data proposta**, con l'avviso «La versione è finita il … Prolungandola i suoi prezzi tornano in uso, anche per i giorni passati da allora» | Data già scritta nel campo = il default di «Chiudi» si è riusato |
| **8.1.7** | «Riapri senza fine» | Toast; `V2` torna **In vigore**, senza fine | — |
| **8.1.8** | Su `V2` con una fine futura scritta: «Chiudi» | In fondo al dialogo, accanto a Annulla e Conferma, c'è **«Togli la fine»**: toglie la data, `V2` resta **In vigore** senza fine | — |
| **8.1.9** | Crea `V3` in bozza dal giorno dopo, poi guarda lo stato | `V3` **In bozza**; attivata con l'inizio nel futuro diventa **Futura** | — |

### 8.2 L'attivazione di una bozza già finita (D-6)

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **8.2.1** | Una bozza con la fine **già passata** → «Attiva» | Il dialogo avverte: «La versione finisce il …, una data già passata: dal … non dà prezzi…» e chiede una conferma in più, «Attiva comunque la versione già finita» | Si attiva senza avviso = l'anteprima non porta lo stato d'arrivo |
| **8.2.2** | Conferma | Attivata, stato **Finita**; la versione precedente è chiusa come sempre (D-7) | — |
| **8.2.3** | Una bozza con fine futura → «Attiva» | Nessun avviso di versione finita; c'è solo, se serve, quello dei contratti senza prezzi | — |

### 8.3 Il legame di un kit che si chiude

Sul kit `ART-COMP-001` del ⛔, con un prezzo «di kit» (§3.4) su una versione **finita** e uno su una in vigore.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **8.3.1** | Distinta → «Chiudi riga» su `ART-LAV-OBB2`, a una data prima della fine dei suoi prezzi di kit | L'elenco dei prezzi coinvolti, con le versioni **finite** comprese e il loro stato visibile | Mancano le versioni finite = il dialogo filtra ancora sullo stato scritto |
| **8.3.2** | Conferma | La riga si chiude; i prezzi di kit oltre la data seguono la fine del legame (D-8) | — |

### 8.4 Il contratto che segue il listino, e i prezzi bloccati

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **8.4.1** | *Contratti* → nuovo, in bozza, **senza listino** | La spunta **«Prezzi bloccati»** è spenta e non si accende | — |
| **8.4.2** | Scegli il listino di prova; accendi «Prezzi bloccati»; salva e riapri | La spunta resta accesa | Spenta alla riapertura = il campo non torna dall'API |
| **8.4.3** | Togli il listino | La spunta si spegne da sola | Resta accesa e il salvataggio dà `E_VENDITE_VALIDATION` sul campo = il FE non la spegne (il DB la rifiuta comunque) |
| **8.4.4** | Lo stesso su un'**offerta** (*Offerte* → nuova): spunta, salva, emetti, accetta, passa a contratto | Il contratto nato dall'offerta ha «Prezzi bloccati» accesa | Spenta = il push non copia la scelta |
| **8.4.5** | Attiva un contratto a prezzi bloccati | La spunta non si cambia più (B-3); nelle righe compare **«Versione fissata»** | — |
| **8.4.6** | Attiva un contratto **non** bloccato | Nelle righe **non** compare «Versione fissata»: i prezzi sono quelli della versione in vigore alla data | — |
| **8.4.7** | Su `V2`, con contratti attivi non bloccati sul listino: «Chiudi» | L'avviso «N contratti che seguono questo listino restano senza prezzi, il primo dal …»; cambiando la data il conto si aggiorna. Non vieta | — |
| **8.4.8** | Stessa prova, con la rete staccata dagli strumenti del browser al cambio di data | «Conteggio non disponibile…; si può confermare lo stesso» | Il dialogo si blocca = l'errore dell'anteprima non è gestito |
| **8.4.9** | «Attiva» di una versione con una fine, sullo stesso listino | Lo stesso avviso dei contratti senza prezzi | — |
| **8.4.10** | Contratto a prezzi bloccati che **comincia più avanti**, con una versione nuova del listino già attivata da prima di quel giorno; attivalo e guarda le righe | C'è «Versione fissata» e **non** «Listino aggiornato a …» | Compare il banner = il confronto è fatto con la versione di oggi e non con quella del primo giorno del contratto |

### 8.5 L'offerta stampata

Tre offerte emesse: a prezzi bloccati, col listino senza prezzi bloccati, senza listino. Almeno una stampata con la
**copia di un emittente** (32 o 44 su dbdev), non solo con lo standard.

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **8.5.1** | Stampa l'offerta a prezzi bloccati | Nelle condizioni, dopo la frase sulla validità: «I prezzi restano quelli di questa versione del listino per tutta la durata del contratto.» | 409 `E_DOCUMENTI_VERSIONE_CONTESTO_DIVERSA` = il backend gira col builder in forma 3 (va ricaricato) o la versione del modello non è in forma 4 |
| **8.5.2** | Stampa quella col listino | «I prezzi seguono il listino: una versione nuova li cambia dal suo primo giorno.» | — |
| **8.5.3** | Stampa quella senza listino | Nessuna delle due frasi | — |

### 8.6 Le liste

| | Cosa fare | Cosa deve succedere | Se non succede |
| --- | --- | --- | --- |
| **8.6.1** | *Contratti* e *Offerte*: la lista standard | La colonna «Prezzi bloccati» **non** c'è di partenza | — |
| **8.6.2** | Accendila dal selettore delle colonne | Intestazione «Prezzi bloccati», valori Sì / No; si filtra, si ordina, si esporta | Si vede `vendite.….col_listino_versione_bloccata` = manca la chiave o la pagina non è ricaricata |
| **8.6.3** | Passa all'inglese | «Locked prices», e tradotti stato visibile, «Prolunga» e avvisi del §8.1-8.4 | Una chiave grezza = manca in `en.json` |

---

## 9. Registro

| Data | Che cosa |
| --- | --- |
| 2026-12-18 | Aggiunto il §8 dalla chiusura di `brief-db-listino-versione-chiusa-dalle-date` (passi 7g e la prova di stampa del §17.14): stato visibile, «Prolunga», D-6, il legame del kit, il contratto che segue il listino, i prezzi bloccati, l'offerta stampata, la colonna nelle liste; nel §7 D-10 |
| 2026-12-06 | Scritto dal piano di aprile (`sviluppo-listini-v5-test-ui.md`, archiviato), riletto sul codice: tolto il già passato e il coperto dal collaudo del 2026-10-24; il contratto senza A/B/C; la chiusura della distinta dal verbo del DB; il componente senza listino; le prove dalla console ritirate |
