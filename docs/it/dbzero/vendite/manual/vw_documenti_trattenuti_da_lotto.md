## 📘 Documentazione Concettuale – Vista `vendite.vw_documenti_trattenuti_da_lotto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_esiti](/dbzero/vendite/tabelle/fatturazione_lotti_esiti) — i documenti che un lotto ha preso in carico, e com'è andata
>
> Approfondimento viste:
>
> * [vendite.vw_lotti_fase](/dbzero/vendite/views/vw_lotti_fase) — quando un lotto è ancora in gioco
> * [vendite.vw_commesse_attivita_emittibilita](/dbzero/vendite/views/vw_commesse_attivita_emittibilita) — chi la legge per dire «questa riga è trattenuta»
>
> Approfondimento funzioni:
>
> * [vendite.fn_classe_emittibilita_per_giro](/dbzero/vendite/funzioni/fn_classe_emittibilita_per_giro) — un lotto non si trattiene da solo i propri documenti
> * [script.fn_check_documento_escludibile_da_giro](/dbzero/script/funzioni/fn_check_documento_escludibile_da_giro) — la porta d'uscita, sullo stesso criterio
> * [vendite.fn_escludi_documento_da_giro](/dbzero/vendite/funzioni/fn_escludi_documento_da_giro) — il gesto che libera un documento trattenuto
>
> Guide:
>
> * [Cruscotti fatturazione](/guide/cruscotti-fatturazione) — come si vede un documento trattenuto

---

### 🎯 Scopo Principale

Risponde a «questo documento è trattenuto da un lotto ancora in gioco?», in una sede sola: una riga per ogni documento e per ogni
lotto che lo trattiene.

Serve perché un secondo giro non si riprenda un documento che un altro lotto sta ancora lavorando, e perché il cruscotto possa
dire quale lotto lo tiene.

---

### Quando un documento è trattenuto

* Il lotto lo ha fra i suoi **esiti**, qualunque esito sia: anche un documento andato bene resta del suo lotto finché il lotto è in
  gioco.
* L'esito non è `ESCLUSO`: un documento uscito dal giro non è più trattenuto.
* Il lotto è **pre-fiscale**, cioè non ha ancora congelato i suoi documenti.

⛔ «In gioco» si legge solo da `vendite.vw_lotti_fase`, mai da un elenco di stati. Un lotto definitivo non è annullato, ma è
**chiuso**, e non trattiene; lo stesso vale per uno inviato. Chi scrivesse «non annullato» terrebbe trattenuto per sempre ogni
documento regolarmente fatturato.

---

### ⭐ Trattenuto vuol dire che si può ancora uscire

La vista e la porta d'uscita (`script.fn_check_documento_escludibile_da_giro`) usano lo stesso criterio. Se divergessero,
esisterebbe un documento trattenuto senza un modo per liberarlo.

---

### ⚠️ Il mese lo lega chi legge

La selezione di un lotto è cumulativa: un lotto di settembre lavora anche agosto, non ottobre. La vista espone il mese del lotto e
non decide: chi la aggancia a una riga chiede che il mese del lotto sia **uguale o successivo** a quello della riga. Un'uguaglianza
lascerebbe fuori gli arretrati.

---

### ⚠️ Un documento può avere più righe

Lo stesso documento può stare in due lotti in gioco: la vista lo mostra, non lo nasconde. Chi ne vuole una sola ordina e sceglie.

---

### Che cosa non dice

Che il lavoro sia in corso è una domanda diversa da com'è finito: se una riga sorgente è libera, allocata o emessa lo dice
`script.fn_get_stato_push_segment`.

La vista gira coi permessi di chi la legge (`security_invoker`): i lotti fuori dal perimetro non compaiono.

---

### Test

* `db/pgtap/vendite/test-documento-trattenuto-da-lotto-v1.sql` — lotto vivo, annullato, definitivo e inviato; documento escluso;
  documento in due lotti.
* `db/pgtap/vendite/test-pull-non-prende-trattenuti-v1.sql` — il prelievo non prende i documenti di un altro lotto.

---

{% include-markdown "signature-core.md" %}
