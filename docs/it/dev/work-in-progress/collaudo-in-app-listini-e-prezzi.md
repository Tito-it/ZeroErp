# Collaudo in-app · Listini e prezzi: i kit, l'approvazione del prezzo, la sola lettura

> **Ultimo aggiornamento**: 6 dicembre 2026

> **Cos'è.** Il copione della validazione a video del pricing (listini, contratti, promo,
> distinta dei kit, prezzo manuale e sua approvazione): si tiene aperto accanto
> all'applicazione e si spunta, dall'alto in basso. Non è il piano: il *perché* sta in
> [sviluppo-listini-v5.md](../work-done/2026/sviluppo-listini-v5.md) (il modello),
> [modello-componenti-bom.md](../manual/modello-componenti-bom.md) (i kit),
> [brief-db-componenti-relaxed-override.md](../work-done/2026/brief-db-componenti-relaxed-override.md)
> (il componente senza listino) e nella doc del DB di
> [vendite.contratti](/dbzero/vendite/manual/contratti) e
> [vendite.promo_articoli](/dbzero/vendite/manual/promo_articoli).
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
> **Stato**: ✏️ scritto il 2026-12-06 rileggendo il codice; **da eseguire**.
> **Ambiente**: sviluppo (`dbdev`).
> **Utenti**: tre, descritti nel ⛔ qui sotto. ⚠️ **Non il super admin** per i §4 e §6: passa
> senza azioni, e i casi dei permessi sarebbero verdi per costruzione.
> **Dove**: Amm. Software → *Categorie clienti*, *Matrice categorie listini*; Catalogo → *Articoli*;
> Vendite → *Listini*, *Contratti*, *Promo articoli*, *Preventivi*, *Approvazioni prezzo*.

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

## 8. Registro

| Data | Che cosa |
| --- | --- |
| 2026-12-06 | Scritto dal piano di aprile (`sviluppo-listini-v5-test-ui.md`, archiviato), riletto sul codice: tolto il già passato e il coperto dal collaudo del 2026-10-24; il contratto senza A/B/C; la chiusura della distinta dal verbo del DB; il componente senza listino; le prove dalla console ritirate |
