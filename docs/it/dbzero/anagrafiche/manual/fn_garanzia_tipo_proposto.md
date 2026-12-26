## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_garanzia_tipo_proposto()`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> * [config.tipi_garanzia](/dbzero/config/manual/tipi_garanzia) — il catalogo dei tipi di garanzia
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — la colonna `garanzia_tipo`, il cui valore predefinito la chiama
> * [script.fn_tipo_contatto_proposto_id](/dbzero/script/manual/fn_tipo_contatto_proposto_id) — la gemella, per il tipo di contatto
> * [script.fn_get_parameter_di_sessione](/dbzero/script/manual/fn_get_parameter_di_sessione) — la cascata degli override, col contesto della sessione

---

### 🎯 Scopo Principale

**Il tipo di garanzia che si propone quando chi crea un cliente non lo dice.** Ritorna il
`codice_interno` di `config.tipi_garanzia` indicato dal parametro `GARANZIA_TIPO_PROPOSTO` (in
dotazione `D`, il deposito cauzionale).

È una **proposta**: il parametro passa per la cascata degli override di
[`script.fn_get_parameter_di_sessione`](/dbzero/script/manual/fn_get_parameter_di_sessione), letta con
[`script.fn_parametro_obbligatorio_di_sessione`](/dbzero/script/manual/fn_parametro_obbligatorio_di_sessione).
Valgono gli override per utente, per gruppo, per l'azienda attiva e per chi chiede. Così
un'azienda può proporre la fideiussione per i clienti che crea.

---

### Chi la chiama

Il valore predefinito di `anagrafiche.clienti.garanzia_tipo`, con `p_chi` uguale a
`anagrafiche.clienti.garanzia_tipo`: vale per ogni nascita di un cliente che non porta il tipo.
`anagrafiche.fn_crea_cliente` toglie le chiavi nulle, quindi un tipo assente e un tipo `null` alla
nascita sono la stessa cosa. Un override «per funzione» con quel nome vale solo per questa colonna.

---

### Valida e non ripiega

| Caso | Esito |
| --- | --- |
| parametro assente o vuoto | `E_CONFIG_MANCANTE`, da [script.fn_parametro_obbligatorio_di_sessione](/dbzero/script/manual/fn_parametro_obbligatorio_di_sessione) |
| il codice non indica nessun tipo | `E_DEFAULT_ERRATO`, dal giudizio comune `script.fn_parametro_riga_proposta_id` |

Mai un ripiego su un codice scritto nel corpo. Il registro `config.parameter_fk_surrogate` controlla
già, quando si scrive il parametro o un suo override, che il codice sia un tipo esistente
(`E_PARAMETER_DEFAULT_VALUE_INVALID`). Qui il controllo resta come rete, per un tipo tolto dopo.
Un tipo spento o ritirato non si giudica qui: lo rifiutano i controlli della chiave esterna del
cliente, come per un tipo scritto a mano.

---

### Note di migrazione

Prende il posto del valore predefinito `'D'` scritto nella colonna (decisione D-1 b di Tid,
1-12-2026).

2026-12-23 — il rifiuto del codice senza tipo passa al giudizio comune delle funzioni del valore proposto
(`script.fn_parametro_riga_proposta_id`), che cerca il tipo dove il registro dichiara.
