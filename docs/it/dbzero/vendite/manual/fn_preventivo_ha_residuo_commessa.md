## 📘 Documentazione Concettuale – Funzione `vendite.fn_preventivo_ha_residuo_commessa`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento viste:
>
> * [vendite.vw_preventivi_righe_smistabili_commessa](/dbzero/vendite/views/vw_preventivi_righe_smistabili_commessa) — quali righe contano: il predicato sta lì
>
> Approfondimento funzioni:
>
> * [vendite.fn_preventivo_ha_residuo_ordine](/dbzero/vendite/funzioni/fn_preventivo_ha_residuo_ordine) — la gemella della merce
> * [vendite.fn_preventivo_proietta_stato_smistamento](/dbzero/vendite/funzioni/fn_preventivo_proietta_stato_smistamento) — accettato o evaso, dai due residui
> * [script.fn_available_actions_preventivo](/dbzero/script/funzioni/fn_available_actions_preventivo) — il pulsante dell'invio in commessa
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — lo smistamento

---

### 🎯 Scopo Principale

Dice se il preventivo ha ancora servizi da mandare in commessa, cioè se l'invio in commessa avrebbe effetto.

È la metà «servizi» di una coppia: la merce la guarda `vendite.fn_preventivo_ha_residuo_ordine`. Una riga va da una parte sola, secondo la
sua natura di vendita.

---

### ⭐ Il predicato non sta qui

La funzione chiede soltanto se la vista delle righe smistabili ha almeno una riga per questo preventivo. È la stessa vista da cui legge
l'elenco dell'invio in commessa: pulsante, invio e stato del preventivo non possono dire cose diverse.

Dalla vista vengono anche i suoi limiti: contano solo le righe con quantità maggiore di zero e prezzo non negativo.

---

### Che cosa se ne fa chi la chiama

* la capability del preventivo accende l'invio in commessa, e quando è spento per mancanza di righe lo dice;
* la proiezione dello stato porta il preventivo a `EVASO` quando non resta residuo né qui né sulla merce, e lo riporta accettato quando
  uno dei due ne ha di nuovo.

⚠️ **Lo stato del documento non si guarda qui.** Un preventivo in bozza con dei servizi ha un residuo: che si possa inviare solo da
accettato lo decide chi chiama.

Non c'è nessun requisito sulla testata: cliente e utility ci sono sempre.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — identificativo del preventivo assente, zero o negativo.

---

### Test

* `db/pgtap/vendite/test-fn-preventivo-ha-residuo-commessa-v1.sql` — preventivo misto, solo merce, righe già mandate (emesse, non emesse, a
  componenti), riga di commessa annullata che torna da mandare.

---

### Note di migrazione

* 2026-10-10 — cade il requisito di «testata completa»: cliente e utility sono diventati obbligatori sul preventivo.
* 2026-10-12 — il passaggio a evaso, prima del backend, è della proiezione nel database (brief-db-annullo-a-valle-riapre-a-monte).

---

{% include-markdown "signature-core.md" %}
