## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_specializzazione_guard_soggetto_acceso`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.fornitori](/dbzero/anagrafiche/tabelle/fornitori), [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali), [anagrafiche.psp](/dbzero/anagrafiche/tabelle/psp), [anagrafiche.resellers](/dbzero/anagrafiche/tabelle/resellers), [anagrafiche.vettori](/dbzero/anagrafiche/tabelle/vettori) — le specializzazioni su cui è montato
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — il soggetto che deve essere acceso
> * [anagrafiche.risorse_umane](/dbzero/anagrafiche/tabelle/risorse_umane) — la specializzazione che non lo monta
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_soggetti_guard_ruoli_accesi](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_ruoli_accesi) — l'altro lato della regola
> * [dbops.trgfn_child_requires_active_parent](/dbzero/dbops/funzioni/trgfn_child_requires_active_parent) — il controllo generato che tiene la risorsa umana e il ruolo che nasce
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — «Lo spegnimento del soggetto»

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_specializzazione_guard_soggetto_acceso` è il guard che lascia accendere una specializzazione di
ruolo (fornitore, azienda, PSP, reseller, vettore, gestore) solo su un soggetto acceso: un ruolo acceso ha sempre il
soggetto acceso.

---

### Che cosa giudica

Una funzione sola, montata prima della scrittura su sei tabelle. Giudica la riga che **diventa** accesa per il
suo soggetto:

* nasce accesa;
* passa da spenta ad accesa;
* resta accesa ma cambia ruolo, e quindi soggetto.

Una riga spenta, o accesa che resta accesa sullo stesso ruolo, non si giudica: modificare un fornitore acceso non
chiede di nuovo il soggetto. Il ruolo che non esiste lo dice la chiave esterna.

Il **gestore** non ha un interruttore: è sempre acceso, perché un ruolo gestore è acceso quando la sua riga c'è.
La riga del gestore si giudica quindi quando nasce e quando cambia ruolo. Se la tabella ha l'interruttore lo dice
il catalogo, non un elenco di tabelle; l'interruttore si legge dalla riga, così la funzione compila anche sulla
tabella che non lo ha. Sul gestore il rifiuto porta il campo `soggetto_ruolo_id`, perché non c'è un `attivo` da
accendere.

---

### Il lucchetto condiviso

La riga del soggetto si legge con un lucchetto condiviso (`FOR SHARE`). Chi spegne il soggetto nello stesso
momento ne modifica la riga, e i due si mettono in fila: o la specializzazione si accende prima e lo spegnimento
la trova accesa, o il soggetto si spegne prima e la specializzazione lo trova spento.

---

### Le specializzazioni che non lo montano

* La **risorsa umana** è tenuta dal controllo generato dall'automazione `ATTIVO` sulla sua chiave verso il
  soggetto, al COMMIT.
* Il **ruolo senza interruttore** (cliente, istituto di credito, venditore, distributore, processo automatico)
  nasce solo su un soggetto acceso per il controllo generato su `anagrafiche.soggetti_ruoli`.

---

### Codici errore

* `E_RUOLO_SOGGETTO_SPENTO` — la specializzazione si accende su un soggetto spento; il campo nel contesto è
  `attivo`.

---

### Test

* `db/pgtap/anagrafiche/test-spegnimento-soggetto-v1.sql` (10, 12) — il vettore non si riaccende sul soggetto
  spento; si riaccendono il soggetto, poi il vettore.
* `db/pgtap/anagrafiche/test-gestore-soggetto-acceso-v1.sql` — il gestore non nasce sul soggetto spento; sul
  soggetto acceso nasce, e poi il soggetto non si spegne. Il gestore è uno per installazione: dove ce n'è già uno i
  casi del gestore vanno in `skip()` col motivo.

---

### Note di migrazione

* 2026-12-01 — nasce con le regole dello spegnimento del soggetto.

---

{% include-markdown "it/dbzero/anagrafiche/_soggetto-acceso.md" %}

---

{% include-markdown "signature-core.md" %}
