## 📘 Documentazione Concettuale – Tabella `config.tipi_token_monouso`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> * [config.token_monouso](/dbzero/config/tabelle/token_monouso) — il token, che porta il tipo in `tipo`
> * [anagrafiche.fn_emetti_invito_veste](/dbzero/anagrafiche/funzioni/fn_emetti_invito_veste) — emette solo i tipi d'invito
> * [anagrafiche.fn_emetti_reset_password](/dbzero/anagrafiche/funzioni/fn_emetti_reset_password) — spegne i tipi che il reset spegne
> * [config.fn_spegni_token_pendenti](/dbzero/config/funzioni/fn_spegni_token_pendenti) — il gesto che li spegne
> * [script.trgfn_padri_esistenti](/dbzero/script/funzioni/trgfn_padri_esistenti) — il rifiuto del tipo che non esiste, prima della chiave esterna
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — i tipi di token di ogni porta

---

### 🎯 Scopo Principale

La tabella **`config.tipi_token_monouso`** elenca i **tipi di token monouso**: ogni token di
`config.token_monouso` ha un tipo di questo elenco. Per ogni tipo dice le due cose che i verbi gli
chiedono: se è il link dell'invito di una veste, e se la richiesta di reset della password lo spegne.

Un tipo nasce col software: è una riga del seed, scritta insieme al codice che emette e consuma quel
token. L'applicazione la legge soltanto.

---

### Colonne e vincoli

* **`codice_interno`** (fino a 50 caratteri, maiuscolo): il tipo, come lo scrivono i verbi e lo nomina
  il backend. È **unico**, **non si modifica**, e lo punta `config.token_monouso.tipo`. Un tipo che
  l'elenco non ha si rifiuta con `E_PADRE_INESISTENTE`, prima della chiave esterna.
* **`descrizione`**: a che cosa serve il link.
* **`invito`**: il token è il link dell'invito di una veste. Solo questi li emette
  `anagrafiche.fn_emetti_invito_veste`; ogni altro tipo risponde `E_SCRIPT_CHIAMATA_NON_VALIDA`.
* **`spento_dal_reset`**: la richiesta di reset della password spegne i token ancora pendenti della
  credenziale di questo tipo. Falso: il reset lo lascia valido.

Le due domande sono distinte: un tipo può non essere un invito e restare valido dopo un reset. Per
ogni tipo nuovo le due risposte si scrivono sulla sua riga.

---

### I tipi del seed

| Tipo | Invito | Il reset lo spegne |
| --- | --- | --- |
| `INVITO_OPERATORE`, `INVITO_PORTALE`, `INVITO_SHOP` | sì | no |
| `ATTIVAZIONE_OPERATORE_CROSS`, `ATTIVAZIONE_PORTALE_CROSS`, `ATTIVAZIONE_SHOP_CROSS` | sì | no |
| `RESET_PASSWORD` | no | sì: vale l'ultimo link |
| `ISCRIZIONE` | no | no: il token è della domanda, non di una credenziale |

---

### Test

* `db/pgtap/anagrafiche/test-invito-solo-tipi-d-invito-v1.sql` — un tipo che non è un invito non diventa il
  link di una veste.
* `db/pgtap/anagrafiche/test-reset-spegne-solo-i-suoi-token-v1.sql` — il reset spegne i suoi link, non il
  token di un tipo che non lo dice.
* `db/pgtap/config/test-token-sede-unica-v1.sql` (19) — un tipo che l'elenco non ha si rifiuta.
* `db/pgtap/config/test-token-postura-app-v1.sql` (7, 8) — l'applicazione legge l'elenco e non lo scrive.

---

{% include-markdown "signature-core.md" %}
