## 📘 Documentazione Concettuale – Funzione `script.fn_guard_soggetto_ruolo`

> **Ultimo aggiornamento**: 21 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — la riga «questo soggetto ha questo ruolo» che il guard verifica
> * [config.tipi_ruoli](/dbzero/config/tabelle/tipi_ruoli) — il catalogo dei ruoli, col codice interno che il chiamante nomina
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_fornitori_guard_ruolo_fornitore](/dbzero/anagrafiche/funzioni/trgfn_fornitori_guard_ruolo_fornitore) — un guard della famiglia delle specializzazioni di ruolo, che delega qui
> * [anagrafiche.trgfn_identita_digitali_guard_coerenza](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_coerenza) — la veste, che chiede il ruolo giusto per il suo tipo
> * [anagrafiche.trgfn_billing_account_guard_soggetto_coerenza_istanza](/dbzero/anagrafiche/funzioni/trgfn_billing_account_guard_soggetto_coerenza_istanza) — il billing account, che chiede il ruolo cliente

---

### 🎯 Scopo Principale

Verifica che un legame soggetto–ruolo esista e sia del ruolo atteso, e, se il chiamante lo nomina, dello stesso soggetto; se tutto torna restituisce l'id del legame che ha ricevuto.

---

### Verifica, non scrive

Il guard non crea niente e non modifica niente: la riga di `anagrafiche.soggetti_ruoli` la crea chi scrive la specializzazione, prima. Il guard risponde solo «questo legame è del ruolo giusto», e restituisce l'id che gli è stato passato, così un trigger può riscrivere la colonna con il valore restituito.

---

### Chi lo chiama

* I guard di ruolo delle **specializzazioni** (fornitori, vettori, gestori, reseller, filiali bancarie, prestatori di pagamento, aziende emittenti, risorse umane): una riga che nomina un legame soggetto–ruolo deve nominarne uno del suo tipo.
* Il guard di coerenza della **veste**: la veste operatore chiede il ruolo di risorsa umana della persona (o quello del processo, per l'utente tecnico), la veste cliente il ruolo cliente, la veste fornitore il ruolo fornitore.
* Il guard del **billing account**, che chiede il ruolo cliente.

Il soggetto è facoltativo: chi lo passa vuole anche che il legame sia di quel soggetto; chi non lo passa (le specializzazioni, il billing account) lo ha già controllato da sé o non ne ha bisogno.

---

### Che cosa risponde

| Situazione | Esito |
| --- | --- |
| il codice del ruolo atteso non è nel catalogo | `E_COD_INT_RUOLO`: un difetto di configurazione del chiamante. La frase dice il codice cercato |
| il legame manca, non esiste, è di un altro ruolo o di un altro soggetto | `E_SOGGETTI_RUOLI` |
| il legame esiste, è del ruolo atteso e, se nominato, del soggetto | restituisce l'id del legame |

Un solo codice copre i casi del legame. La frase porta i tre valori guardati (l'id del legame, il soggetto e l'id del ruolo atteso), con `NULL` al posto di quello che non è stato passato: da lì si capisce quale dei casi è.

---

### Codici errore

* `E_SOGGETTI_RUOLI` — l'id del legame manca, o il legame non esiste, non è del ruolo atteso o non è del soggetto nominato.
* `E_COD_INT_RUOLO` — il codice del ruolo atteso non è nel catalogo dei ruoli.

---

### Test

* `db/pgtap/script/test-soggetto-ruolo-guard-e-creazione-v1.sql` — il legame giusto, col soggetto e senza; il codice di ruolo
  inesistente, l'id assente, il legame di un altro ruolo e quello di un altro soggetto, ognuno coi valori nella frase.
* `db/pgtap/anagrafiche/test-ruolo-acceso-v1.sql` — i guard di ruolo delle specializzazioni delegano tutti a questo.
* `db/pgtap/vendite/test-esecutivi-ba-coppia-v1.sql` — il billing account che pretende il ruolo cliente.

---

{% include-markdown "signature-core.md" %}
