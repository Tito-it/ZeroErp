## 📘 Documentazione Concettuale – Tabella `anagrafiche.pdp`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.indirizzi_dettaglio](/dbzero/anagrafiche/tabelle/indirizzi_dettaglio) — il luogo a cui il PDP è ancorato
> * [config.utilities](/dbzero/config/tabelle/utilities) — la utility del punto
> * [config.stati_pdp](/dbzero/config/tabelle/stati_pdp) — gli stati tecnici
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — le forniture che si legano al punto
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — i clienti del punto, per periodo
> * [storico.pdp](/dbzero/storico/tabelle/pdp) — le versioni di prima
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_pdp_set_default_stato](/dbzero/anagrafiche/funzioni/trgfn_pdp_set_default_stato) — lo stato di nascita
> * [anagrafiche.fn_check_pdp_occupato](/dbzero/anagrafiche/funzioni/fn_check_pdp_occupato) — il PDP è occupato in un giorno?
> * [anagrafiche.fn_cliente_del_pdp](/dbzero/anagrafiche/funzioni/fn_cliente_del_pdp) — quale cliente, in un giorno
> * [anagrafiche.fn_guard_pdp_in_servizio](/dbzero/anagrafiche/funzioni/fn_guard_pdp_in_servizio) — su un PDP fuori servizio non nasce una fornitura
>
> Guide:
>
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — istanze e PDP

---

### 🎯 Scopo Principale

`anagrafiche.pdp` registra i punti di prelievo: punti fisici ancorati a un indirizzo, con un codice univoco
globale (POD, PDR o altro), una utility e uno stato tecnico. Il PDP esiste prima dei clienti e dopo di loro.

---

### Un punto fisico non si sposta e non cambia nome

Il codice `pdp` è unico in tutto il database (`uq_pdp_codice`). Codice, indirizzo e utility non si
modificano dopo la nascita: li tiene il blocco di colonna generato (`trg_pdp_a03_lock_columns_upd`, registro
`dbops.automation_lock_columns`), con `E_CODICE_NON_MODIFICABILE` sul codice ed `E_PDP_PUNTO_IMMUTABILE` su
indirizzo e utility. Un punto in un altro luogo o per un altro servizio è un altro PDP. Un luogo ha al più
un PDP per utility (`uq_pdp_addr_utility`), e la chiave unica (`id`, `indirizzo_dettaglio_id`) serve la
chiave esterna composta con cui l'istanza si lega solo a un PDP del suo indirizzo.

L'indirizzo e lo stato devono essere attivi, controllati al COMMIT. `attivo` serve al PDP creato per
errore: un PDP non si disattiva finché un cliente lo nomina, di qualunque stato e periodo
(`E_ATTIVO_BLOCK_CHILDREN_EXIST`).

---

### Lo stato tecnico dice ciò che i clienti non dicono

| Stato | Significato |
| --- | --- |
| `ESE` | In esercizio: presente e utilizzabile. È lo stato di nascita |
| `DTEC` | Staccato: lavori, sospensione tecnica, stacco per morosità |
| `DISM` | Dismesso: derivazione rimossa, rete non più attiva |

Un PDP nasce `ESE` quando chi lo crea non dice altro. `DTEC` e `DISM` li decide la rete, anche su un PDP
senza cliente, e li governano processi loro; il software li tratta allo stesso modo. Su un PDP staccato o
dismesso non nasce un'istanza, e un cliente non nasce, non ci passa e non si attiva o riattiva
(`E_PDP_FUORI_SERVIZIO`); la fornitura che c'è resta. Un cliente che nasce già chiuso passa: non occupa da
oggi in poi.

---

### Il cliente del punto lo dice il periodo dei clienti

Se un PDP ha un cliente non lo dice lo stato: lo dicono le righe di `clienti` con quel PDP e il loro
periodo, il giorno che si chiede. Due clienti sullo stesso PDP non si sovrappongono
(`E_PDP_OCCUPATO`, e il vincolo `ex_clienti_no_overlap_stesso_pdp`). `anagrafiche.fn_check_pdp_occupato` risponde se il PDP è occupato,
anche da un cliente di un'altra azienda; `anagrafiche.fn_cliente_del_pdp` risponde quale cliente, fra quelli
che chi chiede vede. Un'attivazione o una chiusura con data futura valgono dal loro giorno, senza che
nessuno riscriva niente. Il PDP sulla riga del cliente è la copia di quello della sua istanza.

---

### Storico

Ogni modifica e cancellazione lascia la versione di prima in `storico.pdp`: la tabella è nel registro
`config.storico_set_storicizza`, classe `C` (continuo).
`meta` è un oggetto JSONB libero, sempre presente.

---

### ⚠️ Che cosa oggi non copre

* **Un PDP che ha avuto un cliente non si disattiva più.** Il blocco conta anche i clienti chiusi e
  annullati, che restano sulla tabella, e risponde «togli le righe». Il rimedio vero per un punto che smette
  è lo stato `DISM`; `attivo` resta per il PDP creato per errore.

---

### Codici errore

* `E_CODICE_NON_MODIFICABILE` — cambio del codice.
* `E_PDP_PUNTO_IMMUTABILE` — cambio dell'indirizzo o della utility.
* `E_PDP_FUORI_SERVIZIO` — un'istanza o un cliente su un PDP staccato o dismesso.
* `E_ATTIVO_BLOCK_CHILDREN_EXIST` — disattivazione di un PDP che un cliente nomina.
* `E_CODICE` — alla nascita senza stato, manca lo stato `ESE` nel catalogo.

---

### Test

* `db/pgtap/anagrafiche/test-pdp-in-servizio-e-occupazione-v1.sql` — lo stato di nascita, il punto che non
  cambia, l'occupazione letta dal periodo, il PDP fuori servizio.
* `db/pgtap/anagrafiche/test-create-pdp.sql` — i PDP nascono `ESE`.
* `db/pgtap/anagrafiche/test-trgfn-pdp-a10-guard.sql` — codice e indirizzo non si cambiano.
* `db/pgtap/dbops/test-trgfn-prevent-deactivate-if-children-pdp.sql` — lo stato tecnico disattivato con PDP
  attivi.

---

### Note di migrazione

* 2026-11-30 — via `cliente_id` e la vista `vw_pdp`; via gli stati `DISP` e `ATT` (i PDP sono passati a
  `ESE`): l'occupazione si legge dal periodo. Il blocco di colonna copre anche indirizzo e utility, e il guard
  scritto a mano è ritirato.
* 2026-10-14 — lo stato del PDP seguiva l'occupazione per periodo; prima seguiva lo stato del cliente.
* Il NOT NULL di `meta` porta ancora il nome della colonna di prima, `extra_info` (`pdp_extra_info_not_null`).

---

{% include-markdown "signature-core.md" %}
