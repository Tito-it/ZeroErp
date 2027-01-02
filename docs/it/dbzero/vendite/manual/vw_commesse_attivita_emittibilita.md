## 📘 Documentazione Concettuale – Vista `vendite.vw_commesse_attivita_emittibilita`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe che la vista giudica
> * [vendite.stati_commessa](/dbzero/vendite/tabelle/stati_commessa) — dice se la testata è emittibile
> * [vendite.correzioni_fatture](/dbzero/vendite/tabelle/correzioni_fatture) — la correzione aperta, che trattiene il suo lavoro
>
> Approfondimento viste:
>
> * [vendite.vw_documenti_trattenuti_da_lotto](/dbzero/vendite/views/vw_documenti_trattenuti_da_lotto) — quali documenti sono in mano a un lotto ancora in gioco
>
> Approfondimento funzioni:
>
> * [vendite.fn_classe_emittibilita_per_giro](/dbzero/vendite/funzioni/fn_classe_emittibilita_per_giro) — la stessa classe, vista dal lotto che chiede
> * [vendite.fn_gruppo_fatturabile_key_di_attivita](/dbzero/vendite/funzioni/fn_gruppo_fatturabile_key_di_attivita) — la chiave del documento a cui la riga appartiene
> * [vendite.fn_list_emittibili_lane](/dbzero/vendite/funzioni/fn_list_emittibili_lane) — le corsie da aprire
> * [vendite.fn_list_commesse_emittibili](/dbzero/vendite/funzioni/fn_list_commesse_emittibili) — le commesse da visitare
> * [vendite.fn_emit_attivita_fatturabili_da_commessa](/dbzero/vendite/funzioni/fn_emit_attivita_fatturabili_da_commessa) — le righe da emettere
> * [vendite.fn_diagnostica_gruppi_fatturabili](/dbzero/vendite/funzioni/fn_diagnostica_gruppi_fatturabili) — perché un documento non parte
>
> Guide:
>
> * [Gestione commesse](/guide/gestione-commesse) — il ciclo della commessa e delle sue righe
> * [Fatturazione](/guide/fatturazione) — il giro che prende le righe

---

### 🎯 Scopo Principale

La sede unica della domanda «questa riga di commessa può entrare in un giro di fatturazione, e se no perché?». Una riga per
ogni riga di commessa, con una sola classe che dice se è pronta o che cosa la ferma.

---

### ⭐ Perché il criterio sta in una vista sola

Chi **filtra** le righe da fatturare e chi **spiega** perché una riga non parte devono dare la stessa risposta. Se il criterio è
scritto in due posti, prima o poi divergono senza un errore: il giro non prende una riga e la diagnosi la dice pronta.

Per questo la classe si decide qui. La corsia, la scoperta delle commesse, l'emissione e la diagnosi la leggono, e nessuna
la ricalcola.

---

### Le sei classi, in ordine di precedenza

Una riga può avere più di un impedimento: la classe dice il primo, in quest'ordine.

| Classe | Che cosa vuol dire |
| --- | --- |
| `EMESSA` | la riga è già passata alla fatturazione |
| `ANNULLATA` | la riga è stata tolta dal giro, e non ci torna |
| `RIFIUTATA` | l'approvazione è stata negata |
| `NON_APPROVATA` | la riga aspetta l'approvazione |
| `TRATTENUTA` | la riga sarebbe pronta, ma un lotto o una correzione aperta se la tiene |
| `PRONTA` | niente la ferma |

⚠️ L'ordine conta. Una riga `TRATTENUTA` è per costruzione approvata e non emessa, e su questo poggia
`vendite.fn_classe_emittibilita_per_giro`, che al lotto che la trattiene la restituisce come `PRONTA`. Se `NON_APPROVATA` venisse
dopo, quel lotto si prenderebbe una riga mai approvata.

---

### Chi trattiene una riga

* **Un lotto ancora in gioco** che ha in carico lo stesso documento: un lotto che non ha ancora congelato i suoi documenti, e da cui
  il documento non è stato escluso. Trattiene le righe del documento fino alla propria competenza, compresa.
* **Una correzione di fattura aperta**, a nome del lotto di quella fattura. Trattiene le attività che le stavano sopra, di qualunque
  mese, e le altre righe dello stesso documento fino alla competenza della correzione.

⭐ **Fino alla competenza, non solo nel mese uguale**: la selezione di un lotto è cumulativa. Un lotto di settembre lavora anche
agosto, quindi trattiene la riga di agosto; non trattiene quella di ottobre, che non prenderebbe.

`trattenuta_da_lotti` dice da quali lotti, in ordine, ed è vuota se nessuno trattiene. È valorizzata anche quando la classe è
un'altra: una riga non approvata di un documento in lavorazione resta `NON_APPROVATA`, e il lotto si legge lo stesso.

La vista non sa chi sta chiedendo. Per il lotto che trattiene la riga, quella riga è il suo lavoro da riprendere: la differenza la
applica `vendite.fn_classe_emittibilita_per_giro`.

---

### ⛔ Lo stato della commessa non entra nella classe

`classe_emittibilita` descrive la **riga**, `commessa_emittibile` la **testata**. Sono due fatti diversi e restano su due colonne:
una riga approvata in una commessa in `BOZZA` è `PRONTA`, con la testata non emittibile.

Così la diagnosi può dire la cosa utile: «le righe ci sono, è la commessa che va resa pronta». Chi decide che cosa fatturare deve
guardare tutte e due, e dichiararlo.

---

### Che cosa la vista non decide

Il perimetro della domanda è di chi la fa: il tetto di competenza, il cliente, l'utility, l'azienda, il tipo di documento, la corsia
immediata o differita, i documenti scelti. La vista porta le colonne per filtrarli e non ne applica nessuno.

Vede solo ciò che vede chi interroga: la sicurezza di riga delle tabelle resta attiva (`security_invoker`).

---

### ⚠️ Che cosa oggi non copre

* **Il posticipo.** La vista non guarda `posticipa_al`: una riga rimandata a una data futura risulta `PRONTA`, e l'emissione la
  prende. La selezione del lotto invece la scarta, e la riga resta `EMESSA` senza una fattura (CO-1).

---

### Test

* `db/pgtap/vendite/test-vw-commesse-attivita-emittibilita-v1.sql` — le sei classi, la testata che resta fuori dalla classe, il
  lotto in gioco che trattiene e quello chiuso che no, la competenza cumulativa nei due versi, l'elenco dei lotti.
* `db/pgtap/vendite/test-pull-non-prende-trattenuti-v1.sql` — scoperta ed emissione non prendono le righe di un altro lotto e
  riprendono le proprie; una riga non approvata di un documento trattenuto resta `NON_APPROVATA`.
* `db/pgtap/vendite/test-correzione-fattura-v1.sql` — la correzione aperta.

---

### Note di migrazione

* 2026-09-09 — nasce dopo che la corsia e la diagnosi, che avevano ognuna la propria copia del criterio, avevano smesso di dire la
  stessa cosa.

---

{% include-markdown "signature-core.md" %}
