## 📘 Documentazione Concettuale – Funzione `vendite.fn_annulla_reso`

> **Ultimo aggiornamento**: 12 dicembre 2026

> 👀 **Vedi anche**
>
> [vendite.fn_conferma_reso](/dbzero/vendite/funzioni/fn_conferma_reso) (simmetrica) ·
> [vendite.resi_righe_riconsegne](/dbzero/vendite/tabelle/resi_righe_riconsegne) ·
> [vendite.resi_righe_accrediti](/dbzero/vendite/tabelle/resi_righe_accrediti) ·
> [vendite.fn_annulla_accredito_riga_reso](/dbzero/vendite/funzioni/fn_annulla_accredito_riga_reso)
> (la strada da prendere prima)

---

### 🎯 Scopo Principale

(rev 2026-07-13)

**Verbo** (`SECURITY DEFINER`: la testata si prende nel perimetro di chi agisce) che annulla un reso e **storna** gli effetti,
simmetrica a `fn_conferma_reso`. Stati ammessi: quelli da cui la matrice
`config.transizioni_stati_reso` ha il passaggio verso lo stato di annullo (con il seed `DRAFT` e
`CONFERMATO`); dagli altri `E_RESO_STATO_NON_ANNULLABILE`. Il rifiuto legge la stessa riga della
matrice del guard del permesso (`script.fn_doc_passaggio`); da uno stato già di annullo parla prima
il guard (`E_DOC_GIA_NELLO_STATO`).

### Logica

1. **I motivi della check**, prima di qualunque scrittura: il verbo solleva il primo di
   [script.fn_check_reso_annullabile](/dbzero/script/funzioni/fn_check_reso_annullabile), la
   stessa che spegne il pulsante «Annulla». In tutti e tre i casi c'è **un effetto già
   partito**, che l'annullo del documento non saprebbe riportare indietro:
   - un reso già **ri-spedito** (righe nel ponte `resi_righe_riconsegne`) **non** è annullabile —
     lo storno di una ri-spedizione emessa è fuori perimetro (`E_RESO_ANNULLO_CON_RICONSEGNE`);
   - *(rev 2026-08-19)* un reso già **accreditato** (almeno una riga in `resi_righe_accrediti`)
     **non** è annullabile (`E_RESO_ANNULLO_CON_ACCREDITO`). L'accredito ha già creato una
     rettifica a quantità negativa che il giro di fatturazione raccoglie da solo: annullare il
     reso senza disfarla farebbe uscire **una nota di credito per un reso che non esiste più**.
     Il messaggio dice la strada: annullare prima l'accredito sulla riga, poi il reso;
   - *(rev 2026-12-12)* la **merce** che il reso ha caricato è già ripartita: lo storno dei suoi
     carichi, sommati per posizione, toglierebbe più di quanto la posizione ha adesso
     (`E_RESO_ANNULLO_MERCE_USCITA`, coi numeri della disponibilità). Vale anche a magazzino
     ritirato, che è vuoto: il motivo resta la merce.
2. Transizione verso lo stato di **annullo** del vocabolario (la colonna `is_abortito` di
   [config.stati_doc_reso](/dbzero/config/tabelle/stati_doc_reso), `ANNULLATO` nel seed).
3. **Solo se il reso era emesso** (la colonna `emissione` dello stato di partenza: la conferma è
   l'emissione, e gli effetti nascono lì) — storno: l'addendo reso decade (l'helper filtra i CONFERMATI) →
   **ri-proiezione stato ordine** (`PARZIALMENTE_EVASO`/`EVASO`); e **ri-flip DDT** `RESO →
   CONSEGNATO` se non è più reso totale (transizione seedata nella matrice DDT).
4. **Sempre**, da qualunque stato — il magazzino: storna i carichi che il reso ha a registro
   ([magazzino.fn_storna_movimenti_sorgente](/dbzero/magazzino/funzioni/fn_storna_movimenti_sorgente)).
   Che cosa c'è da stornare lo decide il registro: un reso mai confermato non ha movimenti, e un
   reso senza carichi si annulla anche a magazzino ritirato. Che la merce ci sia ancora lo ha già
   detto la check (passo 1); un blocco di altri non ferma lo storno.

Un annullo in bozza non ha effetti (nulla era stato applicato). `RESO` e `CONSEGNATO` della bolla
sono destinazioni del processo, e si nominano col codice.

### ⚠️ La guardia dell'accredito: cosa guarda e cosa non guarda (rev 2026-08-19)

Il predicato è **l'esistenza della riga di ponte**, non lo stato delle rettifiche. Se
l'accredito è ormai troppo tardi per essere disfatto lo dice la sua madre
(`fn_annulla_accredito_riga_reso`, con `E_ACCREDITO_ANNULLO_NON_AMMESSO`): ricalcolare qui
«tutte NON_EMESSA» sarebbe una **seconda copia della stessa regola**, destinata a divergere.

**Si rifiuta, non si cascata.** L'annullo dell'accredito pretende un *motivo obbligatorio* e la
traccia del perché vive solo in `commesse_attivita_log`: una cascata automatica dovrebbe
inventarselo. E se anche una sola rettifica non è più `NON_EMESSA`, l'annullo del reso non deve
avvenire **affatto** — non avvenire a metà.

⭐ **Vincolo reciproco, su tre posti** (C-3), con
[script.fn_check_rinuncia_reversibile](/dbzero/script/funzioni/fn_check_rinuncia_reversibile) e
[vendite.fn_annulla_accredito_riga_reso](/dbzero/vendite/funzioni/fn_annulla_accredito_riga_reso):
la guardia **si auto-ripara** perché l'annullo dell'accredito *cancella* le righe di ponte. Se un
giorno quell'annullo diventasse un *soft-delete*, questo ramo continuerebbe a vedere la riga e
vieterebbe per sempre l'annullo di un reso ormai annullabile, **in silenzio**. I tre posti si
cambiano insieme.

**Il verso opposto era già chiuso**: accreditare un reso *annullato* non passa, perché
`vw_resi_da_accreditare` si costruisce su `vw_resi_righe_effettive`, che filtra i soli
`CONFERMATO` — la riga esce dalla coda e `fn_accredita_riga_reso` risponde
`E_ACCREDITO_NON_IN_CODA`.

Verifica: `db/pgtap/vendite/test-annulla-reso-gate-accredito-v1.sql` (8 asserzioni) e, per la
merce ripartita e il magazzino ritirato, `db/pgtap/vendite/test-check-reso-annullabile-v1.sql`.

---

### Il ri-flip conta solo la merce

(rev 3-11-2026, `20261103-32`, brief `brief-db-addebito-trasporto-ordine` §8.1)

Il ri-flip `RESO → CONSEGNATO` usa lo stesso predicato del flip di
[`fn_conferma_reso`](fn_conferma_reso.md), e come lui conta solo le righe di
**merce** della bolla
([`script.fn_natura_e_merce`](/dbzero/script/funzioni/fn_natura_e_merce)): un
onere non si rende e non pesa sul «reso totale». Le due madri cambiano insieme.

Verifica: `db/pgtap/vendite/test-bolla-onere-partita-reso-v1.sql`.
