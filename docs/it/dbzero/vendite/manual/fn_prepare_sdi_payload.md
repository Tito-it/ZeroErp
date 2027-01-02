## 📘 Documentazione Concettuale – Funzione `vendite.fn_prepare_sdi_payload`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto
> * [vendite.fatture_sdi](/dbzero/vendite/tabelle/fatture_sdi) — i tentativi che apre
> * [vendite.correzioni_fatture](/dbzero/vendite/tabelle/correzioni_fatture) — le fatture che salta
> * [config.stati_sdi](/dbzero/config/tabelle/stati_sdi) — gli stati di un tentativo
>
> Approfondimento funzioni:
>
> * [vendite.fn_chiudi_correzione_fattura](/dbzero/vendite/funzioni/fn_chiudi_correzione_fattura) — apre il tentativo della fattura corretta
> * [vendite.fn_dichiara_fatture_inviate](/dbzero/vendite/funzioni/fn_dichiara_fatture_inviate) — la strada col permesso per dire che una fattura è uscita
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — i tentativi di invio allo SDI

---

### 🎯 Scopo Principale

Apre in `vendite.fatture_sdi` i tentativi di invio delle fatture di un lotto, e restituisce i dati delle fatture per cui ne ha aperto uno.

Prepara, non spedisce: nessun file esce da qui.

---

### Quali fatture ricevono un tentativo

* **Di norma** solo quelle che non ne hanno. Rilanciare un processo interrotto non crea doppioni.
* **Con la forzatura** (`p_force_new_tentativo`) anche quelle il cui ultimo tentativo è **da inviare** o **scartato**. ⛔ Mai sopra uno in
  invio, inviato o consegnato: che una fattura è inviata lo dice l'ultimo tentativo, e uno nuovo la farebbe risultare non inviata.
* **La fattura con una correzione aperta si salta**: è vuota, e il suo tentativo lo apre la chiusura della correzione.

Ogni tentativo prende il numero successivo della sua fattura, a partire da 1.

---

### Il totale che restituisce

È il totale a pagare della testata, con fondi e arrotondamento: si legge, non si ricostruisce dai riepiloghi.

---

### ⚠️ Che cosa oggi non copre

* **Lo stato di partenza è un parametro.** Di norma è «da inviare», ma la funzione accetta qualunque stato attivo del vocabolario, e non chiede
  un permesso. Chi la chiamasse con «inviata» aprirebbe un tentativo già uscito; la tabella gli chiede solo che la fattura sia numerata
  (FA-6).
* **Il codice del documento non è il numero parlante.** Incolla anno, serie e numero senza separatori, mentre il numero come si legge sulla
  fattura ha una sede sua, `vendite.fn_numero_documento_fattura` (FA-31).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto mancante o non positivo, o stato mancante.
* `E_VALORE_MANCANTE` — il lotto non c'è, o non si vede.
* `E_CODICE` — lo stato non è nel vocabolario, o non è attivo.
* `E_SDI_TENTATIVO_FATTURA_SENZA_NUMERO` — dalla tabella: uno stato diverso da «da inviare» su una fattura senza numero.

---

### Test

* `db/pgtap/vendite/test-fn-prepare-sdi-payload-v1.sql` — i rifiuti, il primo tentativo, la forzatura, il totale.
* `db/pgtap/vendite/test-correzione-fattura-v1.sql` — la fattura in correzione.

---

### Note di migrazione

* 2026-08-04 — la numerazione dei tentativi parte sempre da 1: prima il primo tentativo, senza forzatura, prendeva zero e violava il vincolo.

---

{% include-markdown "signature-core.md" %}
