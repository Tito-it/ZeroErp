## 📘 Documentazione Concettuale – Tabella `config.stati_pdp`

> **Ultimo aggiornamento**: 30 novembre 2026

> 👀 **Vedi anche**
>
Approfondimento Tabelle:
>
[config.stati_cliente](/dbzero/config/tabelle/stati_cliente)
> [anagrafiche.pdp](/dbzero/anagrafiche/tabelle/pdp)
>
Approfondimento funzioni/trigger:
>
[anagrafiche.trgfn_pdp_set_default_stato](/dbzero/anagrafiche/funzioni/trgfn_pdp_set_default_stato)
> [anagrafiche.fn_guard_pdp_in_servizio](/dbzero/anagrafiche/funzioni/fn_guard_pdp_in_servizio)
> [anagrafiche.fn_check_pdp_occupato](/dbzero/anagrafiche/funzioni/fn_check_pdp_occupato)
> [anagrafiche.fn_cliente_del_pdp](/dbzero/anagrafiche/funzioni/fn_cliente_del_pdp)
> [dbops.trgfn_tx_id_managed](/dbzero/dbops/funzioni/trgfn_tx_id_managed)
> [script.trgfn_storico_generic](/dbzero/script/funzioni/trgfn_storico_generic)

La tabella **`config.stati_pdp`** definisce il **dominio degli stati tecnici** applicabili ai **punti di prelievo (PDP)**, separando in modo chiaro lo **stato fisico/tecnico del punto** dallo **stato commerciale del cliente** (`config.stati_cliente`).

È il riferimento unico per determinare se un PDP è tecnicamente:

* in esercizio,
* staccato per interventi tecnici,
* definitivamente dismesso.

Se un PDP ha un cliente **non** lo dice lo stato: lo dice il periodo dei clienti.

---
### 🎯 Scopo Principale
* **Dominio degli stati tecnici del PDP**
  Fornisce il catalogo centralizzato degli stati tecnici ammessi per i punti di prelievo, utilizzato da `anagrafiche.pdp.stato_pdp_id`.

* **Separazione tra stato tecnico e stato commerciale**
  Mantiene distinto lo **stato tecnico** del punto (infrastruttura) dallo **stato commerciale** del cliente (`config.stati_cliente`), evitando duplicazioni e incoerenze.

* **Supporto a logiche di processo e integrazioni**
  Il campo `meta` (JSONB) permette di estendere ogni stato con metadati, mapping verso codici esterni (es. distributore, sistemi tecnici) o flag specifici di dominio.

* **Gestione ordinata in UI**
  I campi `attivo` e `ordine` consentono di controllare facilmente quali stati siano selezionabili e in quale sequenza mostrarli nelle interfacce applicative.

Il catalogo è un seed: le righe le scrive il mirror dal file `80_data/sql/config/stati_pdp.csv`, con chiave
`codice_interno`.

---

### Stati Tecnici Attualmente Definiti

Gli stati sono tre, e dicono **solo ciò che i clienti non dicono**: se il punto è in esercizio, staccato o
dismesso. L'occupazione (il PDP ha un cliente?) non è uno stato.

| Stato | Codice | Ordine | Significato |
| --- | --- | --- | --- |
| `ESE` | `IN_ESERCIZIO` | 10 | Presente e utilizzabile. È lo stato di nascita |
| `DTEC` | `DISATTIVO_TECNICO` | 30 | Staccato: lavori, sospensione tecnica, stacco per morosità |
| `DISM` | `DISMESSO` | 40 | Dismesso: derivazione rimossa, rete non più attiva |

Di seguito il significato **funzionale** di ciascuno stato:

#### 1️⃣ `ESE` / `IN_ESERCIZIO`

> **Punto tecnicamente presente e utilizzabile.**

* L'infrastruttura (derivazione/contatore/attacco) è presente e tecnicamente funzionante.
* Il punto può avere un cliente oppure no: lo stato non cambia quando un cliente si attiva o si chiude.
* È lo stato di nascita: un PDP creato senza stato nasce `ESE`
  (`anagrafiche.trgfn_pdp_set_default_stato`). Se la riga `ESE` manca dal catalogo, la nascita risponde
  `E_CODICE`.

Uso tipico:

* nuovo PDP, attivazione, subentro, cessazione commerciale → `stato_pdp = IN_ESERCIZIO`, sempre.

---

#### 2️⃣ `DTEC` / `DISATTIVO_TECNICO`

> **Punto tecnicamente staccato, ma ancora esistente come infrastruttura.**

Esempi:

* sospensione per lavori programmati,
* stacco tecnico conseguente a morosità,
* chiusura valvola/sigillo senza rimozione del punto.

Caratteristiche:

* Il PDP fisicamente esiste ma **non eroga**.
* Lo decide la rete, anche su un PDP senza cliente.
* Dal punto di vista commerciale il cliente può essere in stato di **sospensione** o situazioni analoghe; la componente tecnica viene esplicitata qui.
* Lo stato è pensato come **temporaneo**, con possibilità di ritorno a `ESE` o di transizione a dismissione definitiva.

Uso tipico:

* intervento tecnico di stacco/riattacco:

  * stacco → `DISATTIVO_TECNICO`
  * riattacco → torna `IN_ESERCIZIO`; solo dopo un cliente sospeso si riattiva.

---

#### 3️⃣ `DISM` / `DISMESSO`

> **Punto dismesso o non più utilizzabile: infrastruttura rimossa o rete non più attiva.**

* Rappresenta lo **stato finale** di un PDP che non può più essere utilizzato per future attivazioni senza interventi infrastrutturali significativi.
* Lo decide la rete, anche su un PDP senza cliente.
* Tipici scenari:

  * derivazione rimossa,
  * tratta di rete dismessa,
  * punto fisico definitivamente eliminato.

Uso tipico:

* dopo chiusura definitiva e rimozione punto → il PDP viene marcato `DISMESSO` e rimane solo a scopo storico/di tracciamento.

---

### Su un PDP fuori servizio non nasce una fornitura

`DTEC` e `DISM` il software li tratta allo stesso modo. Su un PDP staccato o dismesso:

* non nasce un'istanza, e un'istanza non ci passa;
* un cliente non nasce, non ci passa e non si attiva o riattiva.

Il rifiuto è `E_PDP_FUORI_SERVIZIO` (`anagrafiche.fn_guard_pdp_in_servizio`). La fornitura che c'è resta: un
cliente sospeso su un PDP staccato è il caso normale. Un cliente che nasce già chiuso o annullato passa: non
occupa il punto da oggi in poi. Per riattivare, il punto torna prima `ESE`.

---

### L'occupazione si legge dal periodo dei clienti

Se il PDP ha un cliente, in un giorno, lo dice il periodo dei clienti con quel PDP:

* `anagrafiche.fn_check_pdp_occupato` risponde sì o no, e vede i clienti di tutte le aziende: il punto è
  fisico, e lo occupa anche un cliente che l'operatore non vede;
* `anagrafiche.fn_cliente_del_pdp` risponde quale cliente, fra quelli che chi chiede vede.

Un'attivazione o una chiusura con data futura valgono dal loro giorno, senza che nessuno riscriva lo stato.

---

### Collegamenti con Altre Tabelle

* **`anagrafiche.pdp`**
  Il campo `stato_pdp_id` è una FK verso `config.stati_pdp.id` e rappresenta lo **stato tecnico corrente** del punto di prelievo. A livello di dominio:

  * gli eventi sul cliente (`anagrafiche.clienti`) non cambiano lo stato del PDP,
  * i processi tecnici (lavori, dismissioni) portano il PDP in `DISATTIVO_TECNICO` o `DISMESSO`, e lo riportano in `IN_ESERCIZIO`.

* **`config.stati_cliente`**
  Contiene gli **stati commerciali** dei clienti (attivo, sospeso, chiuso, ecc.). La separazione tra questo dominio e `config.stati_pdp` evita ambiguità tra **stato del contratto** e **stato fisico del punto**.

* **`dbops.trgfn_tx_id_managed` / `script.trgfn_storico_generic`**
  Il campo `tx_id` integra la tabella nei meccanismi generici di audit; lo storico lo dà il registro `config.storico_set_storicizza`, dove la tabella è in classe `C` (continuo).

---

### Vantaggi Operativi

* **Chiarezza architetturale**
  Uno stato tecnico unico e centralizzato per i PDP evita conflitti e duplicazioni con gli stati cliente.

* **Supporto a processi misti tecnico–commerciali**
  Le applicazioni possono combinare:

  * `stato_cliente` (commerciale), e
  * `stato_pdp` (tecnico),
    per ottenere una vista completa della fornitura (es. cliente attivo ma PDP disattivo per lavori).

* **Estendibilità controllata**
  Nuovi stati tecnici (se necessari in futuro) possono essere aggiunti in `config.stati_pdp` senza impatti strutturali sulle tabelle operative.

* **Coerenza con gli standard Zero ERP**
  Audit (`data_insert`, `user_insert`, `data_update`, `user_update`) e `tx_id` allineano la tabella alle best practice già adottate per gli altri cataloghi di dominio.

---

### Diagramma ER relazioni

```mermaid
%%{init: {'er': {'layoutDirection': 'TB'}}}%%
erDiagram
    stati_pdp       ||--o{ pdp : has

    stati_pdp {
        bigint id PK
    }

    pdp {
        bigint id PK
        bigint stato_pdp_id FK
    }
```

---

### Diagramma ER attributi

```mermaid
%%{init: {'er': {'layoutDirection': 'TB'}}}%%
erDiagram
    stati_pdp {
        bigint   id PK
        varchar  codice_interno
        varchar  codice
        text     descrizione
        boolean  attivo
        integer  ordine
        jsonb    meta
        timestamptz data_insert
        text     user_insert
        timestamptz data_update
        text     user_update
        uuid     tx_id
    }
```

---

### Test

* `db/pgtap/anagrafiche/test-pdp-in-servizio-e-occupazione-v1.sql` — caso 4: il catalogo è `ESE`, `DTEC`,
  `DISM` e basta; caso 5: un PDP senza stato nasce `ESE`; casi 9-12: l'occupazione letta dal periodo e lo
  stato che non segue il cliente; casi 13-16: istanza e cliente su un PDP fuori servizio.
* `db/pgtap/anagrafiche/test-create-pdp.sql` — i PDP nascono `ESE`.

---

### Note di migrazione

* 2026-11-30 — gli stati sono `ESE`, `DTEC` e `DISM`. `ATT` e `DISP` sono ritirati: i PDP che li avevano sono
  passati a `ESE`, e l'occupazione si legge dal periodo dei clienti. Su un PDP `DTEC` o `DISM` non nasce né si
  attiva una fornitura. Il catalogo è un seed con mirror.

---

{% include-markdown "signature-core.md" %}

---
