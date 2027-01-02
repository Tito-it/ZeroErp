## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_listini_righe_comp_guard_immutabilita_v5`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_righe_componenti](/dbzero/vendite/tabelle/listini_righe_componenti) — la tabella su cui è montato
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro delle azioni
>
> Approfondimento viste:
>
> * [vendite.vw_listini_versioni_azioni](/dbzero/vendite/views/vw_listini_versioni_azioni) — il pulsante, che dice lo stesso motivo
>
> Approfondimento funzioni:
>
> * [script.fn_check_listino_riga_scrivibile](/dbzero/script/funzioni/fn_check_listino_riga_scrivibile) — la regola, comune a righe, componenti e kit
> * [vendite.trgfn_listini_righe_guard_stato](/dbzero/vendite/funzioni/trgfn_listini_righe_guard_stato) — il gemello sulle righe
> * [catalogo.fn_chiudi_legame_distinta](/dbzero/catalogo/funzioni/fn_chiudi_legame_distinta) — apre la porta per accorciare
> * [catalogo.trgfn_articoli_componenti_prolunga_prezzi](/dbzero/catalogo/funzioni/trgfn_articoli_componenti_prolunga_prezzi) — apre la porta per allungare
>
> Guide:
>
> * [La distinta dei kit](/guide/distinta-dei-kit) — un legame coi suoi prezzi
> * [Gestione listini](/guide/gestione-listini) — che cosa si cambia in ogni stato

---

### 🎯 Scopo Principale

Fa sì che i prezzi dei componenti di un kit si scrivano **solo in bozza**, come le righe di listino.

In una versione attivata, in vigore, futura o finita, non si aggiungono, non si modificano e non si eliminano, per nessuna colonna, `attivo` compreso.
Spegnere un prezzo cambierebbe il prezzo del kit nel listino in uso: si clona la versione, si corregge la bozza e la si attiva. Una bozza si elimina
con tutto quello che contiene.

---

### La regola non sta qui

Il guard solleva il primo motivo di `script.fn_check_listino_riga_scrivibile`, la stessa che spegne il pulsante
(`prezzi_bundle_blocco_reason`): pulsante ed errore non possono dire due cose diverse.

Scatta prima di ogni inserimento, modifica ed eliminazione, in fase a05: parla prima dei controlli sui valori. Una versione che non si legge non si
giudica: parlano la chiave esterna e la policy.

---

### ⭐ La porta del legame: la sola eccezione

Il prezzo di un componente sta dentro il periodo del suo legame di distinta. Se la sua fine non si potesse mai toccare, un kit prezzato in una versione
già attiva non potrebbe perdere un componente finché quella versione esiste. Per questo c'è un'eccezione, stretta:

* si apre con la variabile di transazione `zeroerp.legame_distinta_chiudi`, che porta l'id del legame di **quella** riga, **e** solo per il proprietario
  della tabella. Dall'applicazione non si apre, nemmeno impostando la variabile;
* cambia **la sola fine**, e solo per accorciarla o per portarla **alla stessa fine del legame**. Se cambia altro, il rifiuto è quello di sempre.

La aprono in due, e la richiudono dopo aver scritto i prezzi:

* il verbo che **chiude** un legame, che chiede i permessi sul catalogo e sui listini e la conferma dell'operatore;
* il trigger che segue un legame che si **allunga**.

---

### Il verbo nel registro

I prezzi dei componenti si scrivono direttamente: il backend riscrive quelli di un kit tutti insieme. Chi rifiuta è questo guard, e per questo nel
registro è lui il verbo dell'azione `PREZZI_BUNDLE_LISTINO`.

---

### Codici errore

* `E_RIGA_LISTINO_VERSIONE_CHIUSA` — una scrittura in una versione finita.
* `E_RIGA_LISTINO_VERSIONE_NON_IN_BOZZA` — una scrittura in una versione attivata e non finita.

---

### Test

* `db/pgtap/vendite/test-listino-riga-scrivibile-v1.sql` — guard, regola e pulsante rispondono uguale.
* `db/pgtap/vendite/test-listino-prezzi-kit-periodo-del-legame-v1.sql` — la porta, quando un legame si allunga.
* `db/pgtap/catalogo/test-chiudi-legame-con-prezzi-v1.sql` — la porta, quando un legame si chiude.
* `db/pgtap/dbops/test-immutabilita-parla-per-prima-v1.sql` — l'ordine fra i guard.

---

### Note di migrazione

* 2026-11-15 — fuori dalla bozza non cambia più niente. Prima restavano libere le colonne diverse da prezzo, IVA e validità, e l'eliminazione si
  sostituiva spegnendo la riga: un prezzo si toglieva così da una versione attiva.

---

{% include-markdown "signature-core.md" %}
