## 📘 Documentazione Concettuale – Trigger function `script.trgfn_componenti_check_prezzo_obbligatorio`

> **Ultimo aggiornamento**: 21 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — il legame di distinta, col flag `obbligatorio`
> * [vendite.preventivi_righe_componenti](/dbzero/vendite/tabelle/preventivi_righe_componenti) — una delle cinque tabelle di componenti su cui è montata
> * [vendite.ddt_righe_componenti](/dbzero/vendite/tabelle/ddt_righe_componenti) — il montaggio che guarda solo i DDT che vendono
>
> Approfondimento funzioni:
>
> * [script.trgfn_componenti_guard_obbligatorio](/dbzero/script/funzioni/trgfn_componenti_guard_obbligatorio) — l'altra regola del componente obbligatorio: non si spegne e non si cancella
> * [script.trgfn_componenti_guard_coerenza_bom](/dbzero/script/funzioni/trgfn_componenti_guard_coerenza_bom) — il legame di distinta, giudicato prima di questo guard
> * [vendite.fn_check_ddt_riga_richiede_prezzo](/dbzero/vendite/funzioni/fn_check_ddt_riga_richiede_prezzo) — la condizione del montaggio sui DDT
>
> Guide:
>
> * [La distinta dei kit](/guide/distinta-dei-kit) — che cosa dice un legame
> * [Gestione Listini e Pricing](/guide/gestione-listini) — il prezzo dei componenti di un kit

---

### 🎯 Scopo Principale

Rifiuta il prezzo zero su un componente di kit che la distinta dice obbligatorio. Un componente facoltativo può
costare zero (un servizio incluso), e il prezzo negativo resta ammesso per tutti (sconti, abbuoni).

---

### Lo zero è rifiutato solo all'obbligatorio

La funzione legge dal legame di distinta del componente se è obbligatorio, e rifiuta quando lo è e il prezzo è zero.
Un legame che non si trova vale come obbligatorio: nel dubbio vince la regola severa. Un prezzo vuoto non è zero, e
passa: il prezzo mancante è una regola d'altri.

È montata `BEFORE INSERT OR UPDATE` del prezzo e del legame, nella fase dei guard, sui componenti di preventivi,
ordini, DDT, contratti ed eccezioni d'offerta. Sui DDT il montaggio scatta solo quando il documento vende
(`vendite.fn_check_ddt_riga_richiede_prezzo`): un kit che viaggia senza vendersi non chiede prezzo.

Su ogni tabella il guard di coerenza col legame di distinta gira prima di questo: un legame sbagliato è rifiutato
là.

---

### Codici errore

* `E_DOC_COMPONENTE_OBBLIGATORIO_PREZZO_ZERO` — il componente è obbligatorio e il prezzo è zero; il messaggio nomina
  il codice del componente, e il dettaglio porta il campo `prezzo_unitario`.

---

### Test

* `db/pgtap/vendite/test-preventivi-righe-componenti-v1.sql` — il montaggio sui componenti del preventivo.
* `db/pgtap/vendite/test-contratti-righe-componenti-v1.sql` — il montaggio sui componenti del contratto.
* `db/pgtap/dbops/test-punti-canale-campo-v1.sql` — il codice sollevato porta il campo nel dettaglio.

---

### Note di migrazione

* 2026-05-13 — prende il posto del vincolo che vietava lo zero su ogni componente: era troppo stretto per i
  componenti facoltativi.

---

{% include-markdown "signature-core.md" %}
