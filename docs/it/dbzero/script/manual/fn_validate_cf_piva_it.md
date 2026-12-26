## 📘 Documentazione Concettuale – Funzione `script.fn_validate_cf_piva_it`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.tipi_soggetto_dettaglio](/dbzero/config/tabelle/tipi_soggetto_dettaglio) — la natura di dettaglio, che dice il formato del codice fiscale e della partita IVA
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — il soggetto di cui si validano i codici
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_soggetti_valida_cf_piva_dispatch](/dbzero/anagrafiche/funzioni/trgfn_soggetti_valida_cf_piva_dispatch) — il trigger che la chiama per i soggetti italiani
> * [script.fn_valida_partita_iva](/dbzero/script/funzioni/fn_valida_partita_iva) — il controllo delle undici cifre
> * [script.fn_valida_codice_fiscale](/dbzero/script/funzioni/fn_valida_codice_fiscale) — il controllo del codice fiscale di persona
> * [script.fn_check_codice_fiscale_coerente](/dbzero/script/funzioni/fn_check_codice_fiscale_coerente) — la coerenza del codice coi dati della persona, giudicata da un altro guard
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — presenza, formato e coerenza del codice fiscale e della partita IVA

---

### 🎯 Scopo Principale

Valida il formato del codice fiscale, della partita IVA e della partita IVA di gruppo di un soggetto italiano, secondo i formati che la sua natura di dettaglio dichiara. Un valore non valido è un rifiuto col campo nel contesto.

Il suffisso `_it` dice che le regole sono quelle italiane. La chiama un solo punto, il trigger
`anagrafiche.trgfn_soggetti_valida_cf_piva_dispatch`, e solo quando lo stato del soggetto è l'Italia: uno stato
senza validatore passa. Il trigger gira alla nascita del soggetto e quando cambia uno dei dati che il controllo
giudica (codice fiscale, partita IVA, partita IVA di gruppo, stato, natura).

---

### La natura decide che cosa si controlla

La funzione legge dalla natura di dettaglio i due formati, `formato_cf` e `formato_piva`.

* **Natura assente o inesistente**: nessun controllo. Una natura che non c'è la rifiuta la chiave esterna del
  soggetto, non questa funzione.
* **Un campo vuoto non si controlla**: se il campo è obbligatorio lo dice un altro guard, quello della presenza.
* **Formato `NON_APPLICABILE`**: il campo non si controlla.

---

### Partita IVA: sempre le undici cifre

Quando la natura prevede la partita IVA, sia la partita IVA principale sia quella del gruppo d'acquisto devono
superare [`script.fn_valida_partita_iva`](/dbzero/script/funzioni/fn_valida_partita_iva): undici cifre e
l'ultima uguale al carattere di controllo. Il formato dichiarato dalla natura qui conta solo per dire se la
partita IVA c'è: le regole italiane ne hanno una forma sola.

---

### Codice fiscale: il validatore lo sceglie il formato

| `formato_cf` della natura | Come si giudica il codice fiscale |
| --- | --- |
| `ALFANUM_16` (persona fisica) | con [`script.fn_valida_codice_fiscale`](/dbzero/script/funzioni/fn_valida_codice_fiscale): sedici caratteri e carattere di controllo |
| `NUM_11` (persona giuridica) | con [`script.fn_valida_partita_iva`](/dbzero/script/funzioni/fn_valida_partita_iva): undici cifre, la stessa regola della partita IVA |
| un altro formato | nessun controllo del carattere di controllo: il valore passa |

La **coerenza** del codice fiscale coi dati della persona (cognome, nome, data e comune di nascita, sesso) non è
di questa funzione: la giudica il database, nel guard successivo `anagrafiche.trgfn_soggetti_guard_cf_coerente`,
con [`script.fn_check_codice_fiscale_coerente`](/dbzero/script/funzioni/fn_check_codice_fiscale_coerente). Un
codice malformato parla qui per primo, prima della coerenza.

---

### ⚠️ Che cosa oggi non copre

* La validità del codice fiscale di persona è «sedici lettere o cifre e il carattere di controllo»: il
  validatore non guarda che cosa sta in ciascuna posizione. Un codice con lettere dove andrebbero le cifre della
  data o del comune, o con una cifra al posto della lettera del mese, passa se il controllo torna; lo ferma solo
  la coerenza coi dati, e solo quando la data o il comune di nascita sono scritti sul soggetto.

---

### Codici errore

* `E_PIVA_NON_VALIDA` — la partita IVA o quella di gruppo non supera il controllo; il contesto dice quale campo.
* `E_CF_NON_VALIDO` — il codice fiscale non supera il controllo del suo formato; il contesto porta il campo e il
  formato.

---

### Test

* `db/pgtap/anagrafiche/test-soggetto-natura-identificativo-ruoli-v1.sql` — cambiare il codice fiscale lo
  rigiudica (`E_CF_NON_VALIDO`).
* `db/pgtap/anagrafiche/test-soggetti-cf-coerente-v1.sql` — il codice malformato parla prima della coerenza.

Nessun pgTAP prova il rifiuto della partita IVA (`E_PIVA_NON_VALIDA`) né il ramo `NUM_11` del codice fiscale.

---

### Note di migrazione

* 2026-12-20 — la pagina descrive il corpo di oggi: il validatore del codice fiscale si sceglie per formato, i
  codici errore hanno il prefisso `E_`, la natura inesistente non solleva più un errore tecnico ma lascia parlare
  la chiave esterna, la coerenza coi dati della persona la fa il database.

---

{% include-markdown "signature-core.md" %}
