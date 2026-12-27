## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_soggetti_guard_ruoli_accesi`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — la tabella su cui è montato, e il suo `attivo`
> * [config.tipi_ruoli](/dbzero/config/tabelle/tipi_ruoli) — i nomi dei ruoli nella frase
> * [anagrafiche.fornitori](/dbzero/anagrafiche/tabelle/fornitori), [anagrafiche.resellers](/dbzero/anagrafiche/tabelle/resellers) — i ruoli con una riga per azienda, sotto row level security
>
> Approfondimento viste:
>
> * [anagrafiche.vw_soggetti_ruoli_stato](/dbzero/anagrafiche/views/vw_soggetti_ruoli_stato) — quali ruoli sono accesi
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_ruolo_per_azienda_visibile_a_chi_agisce](/dbzero/anagrafiche/funzioni/fn_ruolo_per_azienda_visibile_a_chi_agisce) — se la frase può nominare il fornitore o il reseller
> * [anagrafiche.trgfn_specializzazione_guard_soggetto_acceso](/dbzero/anagrafiche/funzioni/trgfn_specializzazione_guard_soggetto_acceso) — l'altro lato della regola
> * [dbops.trgfn_prevent_deactivate_if_children](/dbzero/dbops/funzioni/trgfn_prevent_deactivate_if_children) — gli altri blocchi dello spegnimento
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — «Lo spegnimento del soggetto»

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_soggetti_guard_ruoli_accesi` è il guard di `anagrafiche.soggetti` che rifiuta lo spegnimento di
un soggetto che ha ancora un ruolo acceso: un ruolo acceso ha sempre il soggetto acceso.

---

### Scatta solo da acceso a spento

Il montaggio scatta solo quando `attivo` passa da vero a falso. Riaccendere il soggetto non chiede niente, e una
modifica che lascia il soggetto spento non si giudica di nuovo.

Quali ruoli sono accesi lo chiede a `anagrafiche.vw_soggetti_ruoli_stato`, e non ha una regola sua. La vista non
legge il soggetto: mentre il soggetto si spegne, la risposta sui ruoli non cambia.

---

### ⚠️ Vede i ruoli di tutte le aziende

La funzione è `SECURITY DEFINER`. La vista dei ruoli gira coi permessi di chi la legge, e il fornitore e il
reseller hanno una riga per azienda sotto row level security: l'operatore di un'azienda non vede quelli accesi
dell'altra sullo stesso soggetto. Con i permessi di chi spegne, il ruolo gli risulterebbe spento e il soggetto si spegnerebbe
sotto il fornitore o il reseller dell'altra azienda. Il guard legge come il proprietario, che la policy non filtra: il soggetto
è di tutte le aziende, e il suo spegnimento le guarda tutte.

---

### La frase dice quanti e quali, fra quelli che chi agisce vede

Il rifiuto porta il numero dei ruoli accesi e i loro nomi, in ordine e senza ripetizioni: chi spegne sa quale
ruolo spegnere prima. Il campo nel contesto è `attivo`.

Contano solo i ruoli che chi spegne vede: non il cliente di un'altra azienda, né il fornitore o il reseller acceso solo presso altre. Quando
restano accesi solo quelli, lo spegnimento si ferma lo stesso, ma il motivo passa da
[script.fn_motivo_fuori_perimetro](/dbzero/script/funzioni/fn_motivo_fuori_perimetro): un operatore legge `E_MODIFICA_RISERVATA_AMMINISTRATORE`, il SUPER_ADMIN e un processo il motivo completo.

Il guard parla per i ruoli. Le risorse umane attive, i titoli IVA attivi, le istanze e le pratiche fermano lo
spegnimento con i blocchi generati dall'automazione `ATTIVO`, con un loro codice.

---

### Su quale oggetto

Il rifiuto porta come bersaglio il soggetto che chi agisce sta modificando, mai un oggetto di un'altra azienda. Da lì parte la
richiesta all'amministratore, quando il motivo è riservato ([Gestione pratiche](/guide/gestione-pratiche)).

---

### Codici errore

* `E_SOGGETTO_RUOLI_ACCESI` — il soggetto ha ancora dei ruoli accesi; la frase dice quanti e quali.
* `E_MODIFICA_RISERVATA_AMMINISTRATORE` — restano accesi solo ruoli che chi agisce non vede.

---

### Test

* `db/pgtap/anagrafiche/test-spegnimento-soggetto-v1.sql` (2, 7, 8, 9, 13) — sul soggetto restano solo i blocchi
  di istanze, pratiche, risorse umane e titoli IVA; un vettore acceso ferma lo spegnimento, e la frase dice quanti
  e quali; spento il vettore, il soggetto si spegne coi suoi contatti, indirizzi e dati societari; un cliente, che
  non ha interruttore, lo ferma.
* `db/pgtap/anagrafiche/test-reseller-per-azienda-v1.sql` (14, 16) — il soggetto non si spegne finché ha un
  reseller acceso presso l'altra azienda, anche per l'operatore che quel reseller non lo vede; il guard è
  `SECURITY DEFINER`.
* `db/pgtap/rls/test-rls-rifiuti-altra-azienda-v1.sql` (9-11) — il cliente di un'altra azienda, letto da lei, da un'altra e dal
  SUPER_ADMIN.

---

### Note di migrazione

* 2026-12-01 — nasce con le regole dello spegnimento del soggetto: prima lo fermavano anche le sue parti
  (contatti, dati societari, indirizzi, conti), che da allora restano col soggetto spento.
* 2026-12-19 — diventa `SECURITY DEFINER` quando il reseller entra in row level security per azienda.
* 2026-12-26 — la frase conta e nomina i soli ruoli che chi agisce vede.

---

{% include-markdown "it/dbzero/anagrafiche/_soggetto-acceso.md" %}

---

{% include-markdown "signature-core.md" %}
