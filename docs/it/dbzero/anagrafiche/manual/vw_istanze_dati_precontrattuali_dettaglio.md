## 📘 Documentazione Concettuale – Vista `anagrafiche.vw_istanze_dati_precontrattuali_dettaglio`

> **Ultimo aggiornamento**: 30 novembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.istanze_dati_precontrattuali](/dbzero/anagrafiche/tabelle/istanze_dati_precontrattuali) — la tabella di partenza, con la sua RLS
> * [config.classi_utenze](/dbzero/config/tabelle/classi_utenze) — la classe d'utenza
> * [config.tipi_utenze](/dbzero/config/tabelle/tipi_utenze) — il tipo d'utenza, letto dalla classe
> * [config.utilities](/dbzero/config/tabelle/utilities) — la utility della riga e quella del PDP
>
> Approfondimento viste:
>
> * [anagrafiche.vw_istanze_utilities_dettaglio](/dbzero/anagrafiche/views/vw_istanze_utilities_dettaglio) — l'istanza, il titolare, il PDP e l'indirizzo

---

### 🎯 Scopo Principale

`anagrafiche.vw_istanze_dati_precontrattuali_dettaglio` mostra i dati precontrattuali di una coppia
(istanza, utility) con la decodifica della utility, della classe e del tipo d'utenza e con il dettaglio
dell'istanza.

---

### Che cosa porta

* **I dati della riga**: la utility della riga (`utility_id`, con `utility_codice`, `utility_descrizione` e
  `utility_codice_interno`), la classe d'utenza con codice e descrizione, i due parametri, `meta`.
* **Il tipo d'utenza**, che non sta sulla riga: si legge dalla classe.
* **L'istanza**, per intero da `vw_istanze_utilities_dettaglio`: titolare, PDP, indirizzo. La utility del
  PDP ha il prefisso `pdp_utility_` (`pdp_utility_id`, `pdp_utility_codice`, …) e non va confusa con quella
  della riga: su un'istanza con più utility ogni riga mostra la sua, mentre quella del PDP è la stessa per
  tutte, ed è vuota se l'istanza non ha un PDP. I campi tecnici dell'istanza hanno il prefisso `istanza_`
  (`istanza_tx_id`, `istanza_data_insert`, …).

---

### Chi la vede

La vista è `security_invoker`: la RLS dei dati precontrattuali vale anche qui, e un operatore vede solo le
righe delle coppie il cui billing account è di un'azienda del suo perimetro.

---

### Test

* `db/pgtap/rls/test-rls-istanze-dati-precontrattuali-v1.sql` — la vista è `security_invoker` e non scavalca
  la regola della tabella.
* `db/pgtap/anagrafiche/test-dati-precontrattuali-nominati-v1.sql` — casi 3-4: `utility_id` è la utility
  della riga, e `istanza_dati_utility_id` non c'è più.

---

### Note di migrazione

* 2026-11-30 — `utility_*` è la utility della riga; quella del PDP passa a `pdp_utility_*`.
  `istanza_dati_utility_id` non c'è più.

---

{% include-markdown "signature-core.md" %}
