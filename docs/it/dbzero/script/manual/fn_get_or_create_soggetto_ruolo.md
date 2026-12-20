## 📘 Documentazione Concettuale – Funzione `script.fn_get_or_create_soggetto_ruolo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — il legame soggetto ↔ ruolo che la funzione trova o crea
> * [config.tipi_ruoli](/dbzero/config/tabelle/tipi_ruoli) — il catalogo dei ruoli, cercato per codice interno
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_crea_specializzazione_ruolo](/dbzero/anagrafiche/funzioni/fn_crea_specializzazione_ruolo) — la madre delle specializzazioni, che passa da qui per il ruolo
> * [anagrafiche.fn_crea_cliente](/dbzero/anagrafiche/funzioni/fn_crea_cliente) — la madre del cliente
> * [script.fn_log_and_raise_error](/dbzero/script/funzioni/fn_log_and_raise_error) — il canale dei suoi errori
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — il collegamento soggetto ↔ ruolo e come nasce una specializzazione

---

### 🎯 Scopo Principale

Garantisce che un soggetto abbia un ruolo: dato il soggetto e il codice interno del ruolo, restituisce l'id del legame in `anagrafiche.soggetti_ruoli`, creandolo se non c'è.

È la porta con cui i verbi danno un ruolo a un soggetto esistente: chi ha bisogno del legame lo chiede qui, e non scrive da sé in `soggetti_ruoli`. Fa eccezione la fabbrica degli utenti tecnici, che inserisce il legame direttamente perché il soggetto è appena nato e non c'è niente da trovare.

---

### Un soggetto ha un ruolo al più una volta

La coppia (soggetto, tipo di ruolo) è unica nella tabella. La funzione cerca prima il legame; se c'è, ne
restituisce l'id e non tocca niente, quindi chiamarla due volte dà lo stesso risultato. Se non c'è, lo
inserisce con i metadati vuoti.

Due sessioni che creano lo stesso legame nello stesso momento non producono due righe: quella che arriva
seconda trova il vincolo di unicità, rilegge il legame nato dall'altra e ne restituisce l'id. Se dopo il
conflitto il legame non si trova, è un'anomalia e la funzione solleva `E_SOGGETTI_RUOLI_RACE`.

Il nuovo legame passa dai guard della tabella come ogni altra scrittura: un soggetto spento, un ruolo
che la natura del soggetto non ammette o gli indirizzi che il ruolo richiede li controllano loro, non
questa funzione.

---

### Chi la chiama

* Le madri che creano un ruolo su un soggetto esistente: `anagrafiche.fn_crea_cliente`,
  `anagrafiche.fn_crea_emittente_fiscale`, `anagrafiche.fn_crea_risorsa_umana` e
  `anagrafiche.fn_crea_specializzazione_ruolo`, da cui passano le specializzazioni (il reseller,
  per esempio, con `anagrafiche.fn_crea_reseller`).
* `anagrafiche.fn_applica_conferma_iscrizione`, quando un'iscrizione confermata dà il ruolo a chi si è
  iscritto.
* Il backend, per assegnare un ruolo a un soggetto dalla scheda anagrafica.
* La fixture pgTAP `dbops.fn_pgtap_crea_soggetto_ruolo`.

Non la chiamano i trigger delle tabelle di ruolo: il legame si crea nel verbo, prima della riga di
specializzazione.

---

### ⚠️ Che cosa oggi non copre

* **Restituisce un intero a 32 bit, ma l'id del legame è un intero a 64 bit.** Finché gli id restano sotto
  i due miliardi circa la differenza non si vede; oltre, la funzione non riesce più a restituire l'id
  e fallisce in ogni chiamante.
* Il nome della funzione che passa al canale degli errori è senza schema, diversamente dalle altre.

---

### Codici errore

* `E_SOGGETTO_NULL` — il soggetto non è indicato.
* `E_COD_INT_RUOLO` — il codice interno non indica nessun ruolo del catalogo (anche quando manca).
* `E_SOGGETTI_RUOLI_RACE` — dopo un conflitto sul vincolo di unicità il legame non si trova.

---

### Test

Nessun pgTAP la prova da sola: la esercitano i test delle madri che la chiamano (per esempio
`test-emittenti-fiscali.sql`, `test-risorse-umane.sql`, `test-reseller-per-azienda-v1.sql`,
`test-iscrizione-percorsi-v1.sql`) e i builder pgTAP che creano soggetti con un ruolo.

---

{% include-markdown "signature-core.md" %}
