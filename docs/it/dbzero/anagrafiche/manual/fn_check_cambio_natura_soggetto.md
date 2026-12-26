## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_check_cambio_natura_soggetto`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — il soggetto di cui cambia la natura
> * [config.tipi_soggetto_dettaglio](/dbzero/config/tabelle/tipi_soggetto_dettaglio) — le nature, con la macro-tipologia, il formato della partita IVA e la policy dei dati societari
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_soggetti_guard_cambio_natura](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_cambio_natura) — il guard che solleva il primo motivo
> * [anagrafiche.fn_nature_proponibili_soggetto](/dbzero/anagrafiche/funzioni/fn_nature_proponibili_soggetto) — il picker delle nature, sulla stessa regola
> * [anagrafiche.fn_soggetto_primo_documento](/dbzero/anagrafiche/funzioni/fn_soggetto_primo_documento) — il documento che blocca il cambio d'identità fiscale
> * [anagrafiche.fn_soggetto_primo_documento_visibile](/dbzero/anagrafiche/funzioni/fn_soggetto_primo_documento_visibile) — quello che il motivo può nominare
> * [anagrafiche.fn_titoli_iva_non_ammessi](/dbzero/anagrafiche/funzioni/fn_titoli_iva_non_ammessi) — i titoli IVA visibili che la natura nuova non ammette
> * [anagrafiche.fn_titoli_iva_non_ammessi_conta](/dbzero/anagrafiche/funzioni/fn_titoli_iva_non_ammessi_conta) — quanti sono in tutto
> * [anagrafiche.fn_indirizzi_ruoli_non_ammessi_conta](/dbzero/anagrafiche/funzioni/fn_indirizzi_ruoli_non_ammessi_conta) — gli indirizzi dei ruoli che la natura vieta, visibili e no
> * [script.fn_motivo_fuori_perimetro](/dbzero/script/funzioni/fn_motivo_fuori_perimetro) — chi legge per intero il motivo su un dato che non vede
> * [anagrafiche.fn_regime_pa_campo_non_ammesso](/dbzero/anagrafiche/funzioni/fn_regime_pa_campo_non_ammesso) — il predicato dei flag del regime PA
> * [anagrafiche.fn_tipo_indirizzo_ammesso_per_natura](/dbzero/anagrafiche/funzioni/fn_tipo_indirizzo_ammesso_per_natura) — il predicato degli indirizzi
> * [anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo](/dbzero/anagrafiche/funzioni/fn_nature_dettaglio_ammesse_per_ruolo) — le nature che i ruoli del soggetto ammettono, la regola della nascita del ruolo
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — il soggetto, la natura e i ruoli

---

### 🎯 Scopo Principale

`anagrafiche.fn_check_cambio_natura_soggetto` dice perché un soggetto non può passare a una natura di
dettaglio: restituisce l'elenco ordinato dei motivi, vuoto quando il cambio si può fare o quando la natura
non cambia. Non scrive e non solleva niente sul cambio: il rifiuto è del guard, la proposta è del picker.

---

### ⭐ La sede unica della regola

La regola del cambio di natura sta qui e solo qui. La leggono il guard su `anagrafiche.soggetti`, che solleva
il primo motivo, e il picker `anagrafiche.fn_nature_proponibili_soggetto`, che spegne le nature che hanno
motivi: per costruzione il picker propone ciò che il guard accetta. La regola, con l'elenco dei motivi e chi
controlla il resto, è nel blocco qui sotto.

Ogni motivo porta il **codice** dell'errore, il **motivo macchina** e la sua chiave di traduzione (che il
frontend usa per spiegare la natura spenta), il **dettaglio** (soggetto, natura proposta, il campo da
evidenziare nel form e, secondo il motivo, quanti titoli, indirizzi o ruoli) e i **valori** della frase.

---

### I valori proposti e quelli salvati

* La **natura di partenza** è quella salvata del soggetto, la **natura nuova** quella passata.
* **Partita IVA, cliente PA e split payment** sono quelli passati, cioè i valori che il salvataggio porta:
  chi li corregge insieme alla natura non ha il motivo. Il guard passa i valori della riga nuova, il picker
  quelli salvati.
* Una natura nuova che non esiste non ha motivi: la rifiuta la chiave esterna.
* Il **giorno** con cui si giudicano titoli, indirizzi e ruoli è il giorno operativo.

---

### Chi vede che cosa

La funzione gira coi permessi di chi la chiama. I titoli IVA hanno la visibilità per azienda: il motivo dei
titoli visibili conta e nomina quelli che chi agisce vede; che ce ne siano di altre aziende lo dice la differenza
con il conteggio totale, letto sopra la visibilità. Gli indirizzi dei ruoli li conta
`anagrafiche.fn_indirizzi_ruoli_non_ammessi_conta`, in ogni azienda, divisi fra i ruoli che chi agisce vede e gli altri.

I motivi sui dati che chi agisce non vede passano da `script.fn_motivo_fuori_perimetro` e stanno in coda: il SUPER_ADMIN
e un processo li leggono completi, gli altri ne leggono uno solo e generico.

Anche i documenti si cercano sopra la visibilità: un documento di un'altra azienda blocca, e il motivo ne dice il tipo.

---

{% include-markdown "it/dbzero/anagrafiche/_cambio-di-natura.md" %}

---

### ⚠️ Che cosa oggi non copre

* **La prima natura di chi non ne ha mai avuta una.** Da nessuna natura la funzione non guarda né la
  macro-tipologia né i documenti, che hanno bisogno di una natura di partenza; gli altri motivi si giudicano
  sulla natura d'arrivo. Il caso non si costruisce svuotando la natura, perché una natura scritta non si
  svuota. E chi non ha natura non riceve ruoli, tranne quello dei processi automatici.
* **Il motivo dei documenti non distingue l'azienda.** Nomina il tipo del documento che blocca anche quando il
  documento è di un'azienda che chi agisce non vede.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — il soggetto non è passato.
* `E_SOGGETTO_NOT_FOUND` — il soggetto non esiste.

I codici dei motivi (quelli del blocco) la funzione non li solleva: li restituisce.

---

### Test

* `db/pgtap/anagrafiche/test-cambio-natura-soggetto-v1.sql` — la regola su casi costruiti: la natura che non
  cambia, l'altra macro-tipologia da sola, i documenti con una natura senza partita IVA costruita apposta, la
  partita IVA proposta o tolta, il soggetto mancante o non passato.
* `db/pgtap/anagrafiche/test-soggetti-titoli-iva-tipo-soggetto-v1.sql` — i titoli non ammessi, anche quelli di
  un'altra azienda.
* `db/pgtap/anagrafiche/test-soggetti-regime-pa-v1.sql` — i flag del regime PA dentro la stessa
  macro-tipologia.
* `db/pgtap/anagrafiche/test-fn-elimina-dati-societari-v1.sql` — il motivo dei dati societari, che sparisce
  dopo l'eliminazione.
* `db/pgtap/anagrafiche/test-fornitore-privato-indirizzi-v1.sql` — il motivo degli indirizzi del ruolo, coi
  suoi valori. Il motivo degli indirizzi del soggetto è provato sul predicato, non su righe vere.
* `db/pgtap/rls/test-rls-cambio-natura-altra-azienda-v1.sql` — chi legge che cosa quando la natura vieta un indirizzo
  o un titolo di un'altra azienda: l'operatore, l'altra azienda, il SUPER_ADMIN, la tendina.
* `db/pgtap/anagrafiche/test-reseller-non-privato-v1.sql` (14-16) — il motivo dei ruoli: la ditta individuale
  reseller verso privato, coi suoi valori e il suo campo; nessun motivo per la ditta senza ruoli che lo vietano;
  il privato non proponibile, per quel motivo.

---

### Note di migrazione

* 2026-11-14 — nasce con il modello «il cambio non pulisce niente» (`brief-db-cambio-natura-soggetto-conferma-e-pulizia`,
  D-5 … D-11). Sostituisce la regola delle nature modificabili che stava nel backend (stessa macro-tipologia)
  e assorbe il guard dei titoli IVA al cambio, ritirato. Il motivo degli indirizzi dei ruoli si aggiunge il
  2026-11-16.
* 2026-12-20 — il motivo dei ruoli, `E_CAMBIO_NATURA_RUOLI_NON_AMMESSI` (`20261219-69`): la regola della nascita
  del ruolo, `anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo`, per ogni ruolo del soggetto, acceso o spento.
  Morde dentro la stessa macro-tipologia: la ditta individuale reseller non diventa privato.
* 2026-12-26 — anche il documento e il ruolo cliente di un'altra azienda passano dalla sede unica.
* 2026-12-26 — i motivi sui dati di un'azienda che chi agisce non vede diventano generici, in coda
  (`brief-be-fe-db-verifica-sicurezza-2026-12`, D-VS-14).

---

{% include-markdown "signature-core.md" %}
