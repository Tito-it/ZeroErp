## 📘 Documentazione Concettuale – Tabella `vendite.listini`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — i periodi del listino
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — i prezzi
> * [config.listini_tipologie](/dbzero/config/tabelle/listini_tipologie) — la natura delle voci
> * [config.listini_tipologie_utilities](/dbzero/config/tabelle/listini_tipologie_utilities) — quali tipologie ammette ogni utility
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_listini_guard_tipologia_utility](/dbzero/vendite/funzioni/trgfn_listini_guard_tipologia_utility) — la coppia utility e tipologia
> * [vendite.trgfn_listini_guard_spegnimento_storia](/dbzero/vendite/funzioni/trgfn_listini_guard_spegnimento_storia) — un listino con storia non si spegne
> * [vendite.fn_listino_ha_storia](/dbzero/vendite/funzioni/fn_listino_ha_storia) — che cosa vuol dire «storia»
> * [vendite.fn_listini_selezionabili](/dbzero/vendite/funzioni/fn_listini_selezionabili) — quali listini può scegliere un documento
> * [vendite.fn_resolve_prezzo_listino_v2](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2) — il risolutore dei prezzi
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — i listini e gli stadi del prezzo

---

### 🎯 Scopo Principale

`vendite.listini` è la testata di un listino prezzi: il codice, la descrizione, l'utility, la tipologia delle voci e l'azienda che lo
usa.

Non porta né date né prezzi: il tempo sta nelle versioni (`vendite.listini_versioni`), i prezzi nelle righe di ogni versione. Così il
listino resta lo stesso mentre i suoi prezzi cambiano, e chi lo cita (un contratto, la matrice delle categorie) lo segue.

---

### Che cosa dice una testata

* **Utility**: ogni listino appartiene a una utility. I listini commerciali generici usano l'utility «Base».
* **Tipologia**: la natura delle voci (consumo, quota fissa, imposta, onere, prodotto, servizio). Un articolo entra solo nei listini della
  sua tipologia. La coppia di utility e tipologia deve essere accesa nella matrice `config.listini_tipologie_utilities`.
* **Emittente**: l'azienda. Un listino vale per una sola azienda, e un documento usa solo i listini della propria.
* **Attivo**: un listino spento non si propone per i documenti nuovi.

Per la stessa utility, tipologia ed emittente ci possono essere più listini: li distingue il codice.

---

### ⛔ Il listino ha un perimetro, con due difese

Un operatore vede e scrive solo i listini delle aziende del suo perimetro. Le difese sono due, e servono entrambe:

| Difesa | Che cosa fa |
| --- | --- |
| la policy `rls_listini_ef_whitelist` | **nasconde** ciò che è di altre aziende |
| il guard `trg_listini_a10_guard_emittente_scope_ins_upd` | **rifiuta e spiega** (`E_SCOPE_EMITTENTE`) |

⭐ Una policy senza guard lascerebbe scoperto il caso in cui la sicurezza per riga non si applica: una funzione `SECURITY DEFINER` del
proprietario della tabella scriverebbe qui senza che nessuno guardi l'emittente.

Versioni, righe, componenti e kit prendono il perimetro dal listino a cui appartengono.

⛔ **Un listino e la sua prima versione non si scrivono nella stessa istruzione**: la policy della versione legge il listino com'era
all'inizio dell'istruzione, e non lo trova. Servono due istruzioni
([vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni)).

---

### ⭐ Un listino con storia non si spegne

Se ha almeno una versione attivata, anche finita, l'interruttore `attivo` è rifiutato con `E_LISTINO_CON_STORIA_NON_SPEGNIBILE`: quel
listino ha dato prezzi ai documenti. Si chiude con la **fine validità** della versione in vigore.

Un listino **senza storia** si spegne. La regola generica «prima i figli, poi il padre» chiede però di spegnere prima le sue bozze.

---

### ⚠️ Che cosa oggi non copre

* **Il codice è unico fra tutte le aziende** (`uq_listini_codice`). Un operatore che sceglie un codice già usato da un'altra azienda
  riceve il rifiuto per una riga che non vede (LI-6).

---

### Codici errore

* `E_LISTINO_TIPOLOGIA_UTILITY` — l'utility non ammette quella tipologia.
* `E_LISTINO_CON_STORIA_NON_SPEGNIBILE` — si prova a spegnere un listino con storia.
* `E_SCOPE_EMITTENTE` — il listino è di un'azienda fuori dal perimetro di chi scrive.

---

### Test

* `db/pgtap/vendite/test-listino-spegnimento-storia-v1.sql` — la storia e lo spegnimento.
* `db/pgtap/vendite/test-doc-listino-documento-v1.sql` — il listino di un documento è della sua utility e della sua azienda.

---

### Note di migrazione

* 2026-04-12 — utility e tipologia prendono il posto del campo `dominio`, che aveva due soli valori scritti come testo.
* 2026-04-15 — ritirata la tabella `vendite.listini_associazioni`: quale listino vale per chi lo dicono il contratto e la matrice
  `anagrafiche.categorie_clienti_listini`.
* 2026-09-05 — arrivano la policy e il guard del perimetro. Prima un operatore vedeva e scriveva i prezzi di tutte le aziende.

---

{% include-markdown "signature-core.md" %}
