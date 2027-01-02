## 📘 Documentazione Concettuale – Tabella `vendite.listini_versioni`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini](/dbzero/vendite/tabelle/listini) — la testata, da cui viene il perimetro
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — i prezzi degli articoli semplici
> * [vendite.listini_righe_componenti](/dbzero/vendite/tabelle/listini_righe_componenti) — i prezzi dei componenti dei kit
> * [vendite.listini_kit](/dbzero/vendite/tabelle/listini_kit) — la periodicità dei kit
> * [config.stati_doc_listino_versioni](/dbzero/config/tabelle/stati_doc_listino_versioni) — il vocabolario degli stati
> * [config.transizioni_stati_listino_versioni](/dbzero/config/tabelle/transizioni_stati_listino_versioni) — i passaggi ammessi
>
> Approfondimento viste:
>
> * [vendite.vw_listini_versioni_azioni](/dbzero/vendite/views/vw_listini_versioni_azioni) — perché un'azione della versione è spenta
>
> Approfondimento funzioni:
>
> * [vendite.fn_listino_versione_in_vigore](/dbzero/vendite/funzioni/fn_listino_versione_in_vigore) — quale versione vale in un giorno
> * [vendite.fn_attiva_versione_listino](/dbzero/vendite/funzioni/fn_attiva_versione_listino) — «Attiva»
> * [vendite.fn_programma_chiusura_versione_listino](/dbzero/vendite/funzioni/fn_programma_chiusura_versione_listino) — «Chiudi», e la riapertura
> * [vendite.fn_clona_versione_listino](/dbzero/vendite/funzioni/fn_clona_versione_listino) — «Clona»
> * [vendite.fn_elimina_versione_listino](/dbzero/vendite/funzioni/fn_elimina_versione_listino) — «Elimina»
> * [vendite.trgfn_listini_versioni_guard_per_stato](/dbzero/vendite/funzioni/trgfn_listini_versioni_guard_per_stato) — che cosa si cambia in ogni stato
> * [vendite.trgfn_listini_versioni_guard_transizione_stato](/dbzero/vendite/funzioni/trgfn_listini_versioni_guard_transizione_stato) — i passaggi di stato
> * [vendite.trgfn_listini_versioni_guard_uom_periodo](/dbzero/vendite/funzioni/trgfn_listini_versioni_guard_uom_periodo) — il periodo e le unità di misura
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — dal listino alla sua azienda
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — la vita di una versione
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — stati, passaggi e verbi

---

### 🎯 Scopo Principale

Una riga di `vendite.listini_versioni` è un periodo di prezzi di un listino: dice da quando a quando valgono tutti i prezzi che contiene.

Le righe prezzo **non hanno date proprie**: prendono il periodo dalla versione. Per cambiare i prezzi in un nuovo periodo si crea una versione nuova,
di solito clonando quella in uso, e la si attiva.

---

### ⭐ Per ogni giorno al più una versione

Le versioni attivate dello stesso listino non si sovrappongono, nemmeno se sono finite (`ex_listini_versioni_no_overlap`). Le bozze restano fuori: si
preparano in anticipo accanto alla versione in uso. La domanda «quale versione vale in questa data» ha una sede sola,
`vendite.fn_listino_versione_in_vigore`.

⚠️ L'id dello stato «attivata» è scritto nel predicato del vincolo, perché un vincolo non può leggere un'altra tabella. Un test lo confronta col
codice del vocabolario.

Nello stesso listino il codice della versione è unico.

---

### Lo stato scritto: in bozza o attivata

Lo stato segue il modello del documento: una versione nasce sempre in bozza, il passaggio sta nella matrice, e lo scrive solo il verbo
dell'attivazione, che nella stessa operazione chiude le versioni precedenti.

L'attivazione si ferma se la versione è spenta, se non ha prezzi, se una quota fissa a canone non ha la periodicità, o se un prezzo è in un'unità che
in un giorno del periodo non si converte.

---

### ⭐ Futura, in vigore, finita: lo dicono le date

Nessuno scrive che una versione è finita: lo è dal giorno dopo la sua fine. Le domande sono tre, ognuna con la sua sede:

| Domanda | Dove |
| --- | --- |
| la fine è passata? | [script.fn_validita_finita](/dbzero/script/funzioni/fn_validita_finita) |
| che cosa vede l'operatore? | [vendite.fn_listino_versione_stato_visibile](/dbzero/vendite/funzioni/fn_listino_versione_stato_visibile): in bozza, futura, in vigore, finita |
| la versione è ferma, anche nella fine? | [vendite.fn_listino_versione_ferma](/dbzero/vendite/funzioni/fn_listino_versione_ferma): è finita, e il listino ha una versione attivata successiva |

Una versione finita che è l'**ultima** del listino si può riaprire: la fine si sposta da oggi in avanti, o si toglie. Finché è finita i suoi prezzi
restano fermi. Una bozza preparata dopo non conta come successiva, una versione futura sì.

---

### Che cosa si cambia

| La versione è | Si cambia | Si elimina |
| --- | --- | --- |
| in bozza | tutto | sì, se nessun documento la usa |
| attivata | la sola fine, dai verbi | no |
| ferma | niente | no |

Anche i prezzi si scrivono solo in bozza, con una sola eccezione: la **rettifica**, che corregge col motivo un prezzo sbagliato della versione in
vigore, finché nessun documento l'ha usato. Una versione attivata non è quindi del tutto immutabile, ma ogni correzione lascia la sua traccia.

---

### Il periodo e le unità di misura

Il periodo non si allunga né si sposta su giorni in cui l'unità di un suo prezzo non si converte per l'articolo. Vale anche per i verbi. Accorciare non
scopre niente, e passa. La regola intera sta nella pagina di [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe).

---

### ⛔ Il perimetro arriva dal listino

La tabella non porta l'azienda, e **non deve portarla**: una versione non può essere di un'azienda diversa da quella del suo listino, quindi una
colonna qui sarebbe una seconda scrittura dello stesso fatto, e due scritture prima o poi dissentono. Il listino è obbligatorio: una versione senza
perimetro non esiste.

Le difese sono due, come sul listino: la policy `rls_listini_versioni_ef_whitelist`, che nasconde, e il guard dell'emittente, che rifiuta e spiega.

⚠️ In modifica il guard parla solo se cambia il **listino** della versione: è il caso peggiore, spostarla sotto il listino di un altro. Le altre
modifiche le ferma la policy, che valuta ogni riga. Sono due presidi con due compiti.

---

### ⛔ Listino e versione non si scrivono nella stessa istruzione

La policy della versione legge il listino com'era all'inizio dell'istruzione. Se il listino nasce nella stessa istruzione, da una parte sorella, per la
policy non esiste, e la scrittura è rifiutata. Servono due istruzioni: prima il listino, poi la versione.

⚠️ C'è un secondo caso, più insidioso. Alcuni controlli sul padre sono **differiti**: non scattano all'inserimento ma alla verifica finale, e leggono
con l'utente attivo in quel momento. Chi cambia utente fra la scrittura e la conferma riceve «padre non attivo» su un listino perfettamente attivo. I
vincoli differiti si chiudono nei panni di chi ha scritto.

---

### Che cosa il modello non fa

* **Un prezzo solo a metà periodo non si cambia**: si crea una versione nuova, che porta con sé anche tutte le righe invariate.
* **Non c'è una valuta**: una versione, e quindi un listino, è in una valuta sola.
* **Il prezzo è unitario e costante**: niente scaglioni né formule.

---

### Codici errore

* `E_LISTINO_VERSIONE_CAMPO_NON_MODIFICABILE`, `E_LISTINO_VERSIONE_FINE_SOLO_DAL_VERBO` — una modifica che lo stato non ammette.
* `E_LISTINO_VERSIONE_NON_ELIMINABILE`, `E_LISTINO_VERSIONE_CITATA` — un'eliminazione che non si fa.
* `E_VERSIONE_STATO_TRANSIZIONE_INVALIDA` — un passaggio fuori dalla matrice.
* `E_VENDITE_LISTINO_VERSIONE_OVERLAP` — due versioni attivate nello stesso periodo.
* `E_LISTINO_UOM_NON_CONVERTIBILE` — il periodo copre un giorno in cui l'unità di un prezzo non si converte.

---

### Test

* `db/pgtap/vendite/test-listino-versione-al-modello-v1.sql` — stati, passaggi, verbi, la porta.
* `db/pgtap/vendite/test-listino-versione-finita-dalle-date-v1.sql` — la versione finita e la riapertura.
* `db/pgtap/vendite/test-listino-versione-in-vigore-v1.sql` — al più una versione per giorno.
* `db/pgtap/vendite/test-listino-uom-periodo-v1.sql` — il periodo e le unità.

---

### Note di migrazione

* 2026-09-05 — arrivano la policy e il guard del perimetro.
* 2026-10-28 — lo stato passa sul modello del documento: vocabolario, matrice, verbo.
* 2026-12-16 — lo stato «chiusa» è ritirato, e con lui il lavoro notturno che lo scriveva: che una versione sia finita lo dicono le date.

---

{% include-markdown "signature-core.md" %}
