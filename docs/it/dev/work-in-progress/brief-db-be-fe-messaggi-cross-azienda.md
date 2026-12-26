# Brief DB/BE/FE — I rifiuti che parlano di un'altra azienda: censimento e allineamento

## ⏭️ Chi riparte — aggiornato al 2026-12-26

**Riparte: DB**, col censimento di §3. Aperto, non iniziato. Il codice comune e la sede unica (§4) sono applicati, col primo
caso: `brief-be-fe-db-verifica-sicurezza-2026-12` §6.15 (2026-12-26).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | DB | il censimento: ogni rifiuto giudicato contro la regola | §3 | — |
| 2 | Tid | conferma l'elenco dei rifiuti da cambiare | §3, §4 | 1 |
| 3 | DB | l'allineamento, coi pgTAP | §4 | 2 |
| 4 | BE/FE | policy, ripieghi e frasi a video; il censimento dei messaggi scritti fuori dal DB | §5 | 3 per le frasi; il censimento può partire subito |
| 5 | Tid | archiviazione | — | 3, 4 |

**Decisioni aperte di Tid:** nessuna adesso; al passo 2 la conferma dell'elenco.
**Da committare:** niente.

**Brief vicini verificati:** `brief-be-fe-db-verifica-sicurezza-2026-12` (§6.14: la regola nasce lì; D-VS-13 e D-VS-14 restano
lì, il resto sta qui perché quel brief si possa chiudere); `brief-be-pratiche-perimetro-emittente-lato-python` (il perimetro
delle pratiche in lettura, non i messaggi); `brief-db-revisione-script-censimento` (la revisione dello schema `script`).

**Guide verificate:** `architettura-permessi-e-autorizzazioni` §6.5: scritta con la regola. `soggetti-e-ruoli-anagrafici` e
`dbzero/anagrafiche/_cambio-di-natura.md`, `_identificativo-fiscale.md`, `_soggetto-acceso.md`: descrivono i rifiuti di oggi, si
aggiornano nel giro che li cambia. Per gli altri domini, `scripts/guide_coinvolte.py` sugli oggetti che il censimento trova.

---

## 1. La regola (Tid, 2026-12-26)

Sta in `guide/architettura-permessi-e-autorizzazioni.md` §6.5, e non si ricopia qui. In breve: se la modifica renderebbe
sbagliato un dato di un'azienda che chi agisce non vede, si rifiuta con un messaggio generico, e la fa chi vede tutte le aziende
coinvolte o il `SUPER_ADMIN`, che leggono il motivo completo. Se all'altra azienda resta solo qualcosa da completare, passa in
silenzio.

## 2. Perché un brief

La regola generalizza D-VS-14. I rifiuti che la precedono sono nati uno alla volta, in domini diversi, e toccano DB, BE e FE.

## 3. Il censimento

Punto di partenza: la ricerca, il 2026-12-26, di «altra azienda», «altro emittente» e simili nel catalogo dei messaggi e nelle
funzioni `SECURITY DEFINER`. **Non è un elenco completo.**

**Da giudicare per primi** (letto il testo o la guida):

| Rifiuto | Che cosa dice oggi |
| --- | --- |
| `E_SOGGETTO_ID_FISCALE_ALTRA_AZIENDA` | che il soggetto «non è solo della tua azienda» |
| `E_SOGGETTO_RUOLI_ACCESI` | quanti e quali ruoli accesi, anche di aziende che chi agisce non vede |
| `E_BOM_CHIUSURA_PREZZI_ALTRE_AZIENDE` | quanti prezzi ci sono in listini che non può vedere |
| `E_UOM_CHIUSURA_CON_LISTINI_ATTIVI` | idem, e da quale data |
| `E_CAMBIO_NATURA_CON_DOCUMENTI` | il tipo del primo documento del soggetto, anche se è di un'azienda che chi agisce non vede (`anagrafiche.fn_soggetto_primo_documento` cerca in tutte) |

Gli altri due di `fn_check_cambio_natura_soggetto`, titoli IVA e indirizzi, sono D-VS-14, nell'altro brief.

**Come si trovano gli altri.** La parola nel messaggio non basta: un rifiuto può contare righe di altre aziende senza dirlo.
Si parte dalle funzioni che leggono sopra la sicurezza di riga (`SECURITY DEFINER`, e le trigger function che chiamano) e
sollevano un errore o rendono motivi, sui dati **comuni** alle aziende. Per ognuna: può fermare per una riga che chi agisce non
vede? Che cosa ne arriva al client, fra frase, codice, `dettaglio` e `valori`? Esito: conforme, da rendere generico, oppure da
togliere perché all'altra azienda resta solo qualcosa da completare.

**Fuori dal censimento:** i rifiuti in cui è chi agisce a nominare l'altra azienda, per esempio un listino o un lotto di
un'azienda diversa da quella del documento (`E_DOC_LISTINO_EMITTENTE_DIVERSO`, `E_MAG_LOTTO_DI_ALTRO_EMITTENTE`). Lo stesso
codice rientra se il dato indicato è fuori dal perimetro di chi agisce.

## 4. L'allineamento lato DB

**Costruito il 2026-12-26** col primo caso (D-VS-14, `20261226-43`): `script.fn_motivo_fuori_perimetro` riceve il motivo completo e
lo rende intero al SUPER_ADMIN e ai processi, generico agli altri; il codice è `E_MODIFICA_RISERVATA_AMMINISTRATORE`, la chiave
`common.azione_reason.riservata_amministratore`. Un rifiuto da allineare le passa il suo motivo. Il motivo vero oggi non resta nel
log (terzo punto qui sotto): se serve, si decide al passo 2.

Era la proposta:

* **Un codice solo e neutro** per tutti i rifiuti di questo tipo. Il codice arriva al client: un nome come
  `…_ALTRI_EMITTENTI` dice già ciò che la frase tace.
* **Una sede sola** che decide fra motivo completo e motivo generico, dato chi agisce e le aziende coinvolte.
* Il motivo vero resta nel log dell'errore, non nella risposta.
* D-VS-14 è il primo caso: se si costruisce prima, il codice e la sede nascono lì, già pensati per gli altri.

pgTAP, per ogni rifiuto cambiato: operatore di una sola azienda (generico), operatore con tutte le aziende coinvolte (completo),
`SUPER_ADMIN` (completo), motivo misto (completo solo sulla parte visibile).

## 5. Richiesta al BE/FE

* La policy e il ripiego del codice neutro; via le quantità dalle frasi dei motivi in `it.json` e `en.json`.
* Verificare che la risposta d'errore non porti al client il contesto scritto nel log.
* Il censimento dei messaggi scritti fuori dal DB, nei service e nelle frasi del frontend, che nominano altre aziende.
