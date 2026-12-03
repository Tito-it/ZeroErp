## 📘 Documentazione Concettuale – Tabella `config.tipi_garanzia`

> **Ultimo aggiornamento**: 3 dicembre 2026
>
> 👀 **Vedi anche**
>
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — il cliente, che porta il tipo in `garanzia_tipo`
> * [anagrafiche.fn_garanzia_tipo_proposto](/dbzero/anagrafiche/manual/fn_garanzia_tipo_proposto) — il tipo proposto quando nessuno lo dice
> * [script.trgfn_padri_esistenti](/dbzero/script/funzioni/trgfn_padri_esistenti) — il rifiuto del tipo che non esiste, prima della chiave esterna
> * [Generazione di un cliente](/guide/generazione-cliente) — il cliente e i suoi dati commerciali
> * [Mandare in pensione una voce di catalogo](/guide/uso-di-obsoleto) — il ritiro con `obsoleto_dal`

---

### 🎯 Scopo Principale

La tabella **`config.tipi_garanzia`** elenca i **tipi di garanzia** che un cliente presta:
in dotazione il deposito cauzionale (`D`) e la fideiussione (`F`). Il cliente porta il tipo nella
colonna `garanzia_tipo`, che punta al `codice_interno` di questa tabella.

Un tipo nuovo è una riga, aggiunta dal pannello di configurazione: non serve un aggiornamento del
software, e il modulo del cliente lo propone da solo, perché legge le opzioni da qui.

---

### Colonne e vincoli

* **`codice_interno`** (fino a 40 caratteri): il codice stabile che il cliente nomina. È **unico**
  e **non si modifica** dopo la nascita.
* **`codice`** e **`descrizione`**: il codice leggibile e il nome a video, dell'installazione.
  Il codice si salva in maiuscolo.
* **`ordine`**: l'ordine nella tendina.
* **`attivo`**: falso vuol dire che il tipo non esiste più per nessuno. Un tipo che un cliente usa
  non si spegne.
* **`obsoleto_dal`**: il **ritiro**. Dalla data il tipo non si sceglie più per un cliente nuovo né
  per un cambio, e resta sui clienti che lo hanno.

---

### Il tipo proposto

Quando chi crea un cliente non dice il tipo, il database scrive il tipo **proposto**: il parametro
`GARANZIA_TIPO_PROPOSTO`, che contiene un `codice_interno` (in dotazione `D`) e ammette gli override
per utente, gruppo, azienda o funzione. Lo legge
[anagrafiche.fn_garanzia_tipo_proposto](/dbzero/anagrafiche/manual/fn_garanzia_tipo_proposto),
chiamata dal valore predefinito della colonna. Il registro `config.parameter_fk_surrogate` rifiuta un
parametro che indica un codice assente da questa tabella.

---

### I rifiuti

| Caso | Codice |
| --- | --- |
| il cliente nomina un tipo che non esiste | `E_PADRE_INESISTENTE`, col campo `garanzia_tipo` (il trigger della chiave inesistente) |
| il cliente passa a un tipo ritirato, o nasce con lui | `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` |
| il cliente passa a un tipo spento | `E_ATTIVO_PADRE_NON_ATTIVO` |
| si spegne un tipo che un cliente usa | `E_ATTIVO_BLOCK_SI_RITIRA`: si ritira con una data |

---

### Dati iniziali

Il seed crea `D` e `F` ed è **di primo impianto, per riga**: una riga che l'installazione ha
modificato dal pannello non riceve più niente dal seed. La tabella ha lo storico continuo, come gli
altri cataloghi del pannello.

---

### Relazioni

* **FK in ingresso**: `anagrafiche.clienti.garanzia_tipo` → `config.tipi_garanzia(codice_interno)`
  (`fk_clienti_tipi_garanzia`, `RESTRICT`).
