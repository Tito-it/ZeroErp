## 📘 Documentazione Concettuale – Vista `vendite.vw_dash_competenza_mensile`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — gli stati della fattura
>
> Approfondimento viste:
>
> * [vendite.vw_dash_competenza_attivita](/dbzero/vendite/views/vw_dash_competenza_attivita) — le attività che riassume, e il criterio di ogni valore
> * [vendite.vw_dash_competenza_errori](/dbzero/vendite/views/vw_dash_competenza_errori) — gli errori del mese
>
> Guide:
>
> * [Cruscotti fatturazione](/guide/cruscotti-fatturazione) — la lente della competenza

---

### 🎯 Scopo Principale

Il riassunto mensile della lente della competenza: quante attività e quanto valore ci sono in ogni stadio, dalla commessa alla fattura.

Una riga è una combinazione di mese, stadio, stato della fattura, tipo di movimento e motivo per cui un'attività emessa non è in fattura. Chi la mostra
somma le righe che gli servono.

---

### ⭐ Righe, non colonne

Gli stati della fattura, i movimenti e i motivi sono **dati**, e qui restano valori di una riga. Una colonna per ognuno li scriverebbe dentro la vista, e
ignorerebbe il primo valore nuovo che nasce.

⚠️ Per questo uno stesso stadio può uscire su più righe. Chi fa un totale le somma; chi elenca le voci le raggruppa, o mostrerà lo stesso stato due
volte.

---

### Che cosa contano le misure

| Colonna | Regola |
| --- | --- |
| `n_attivita`, `valore_tot` | quante attività, e quanto valgono, **senza quelle trattenute** |
| `n_attivita_trattenute`, `valore_trattenuto` | le attività trattenute, a parte: il loro gruppo è trattenuto da un lotto, e un altro giro non può prenderle |
| `valore_fatturato_tot` | l'imponibile delle righe di fattura, per confrontarlo col valore atteso |
| `n_in_ritardo`, `valore_in_ritardo` | le attività emesse in ritardo sul loro mese |
| `stato_fattura_codice_interno` | c'è solo per lo stadio «fatturata», e manca se la fattura non ha uno stato |

⚠️ Un mese con sole attività trattenute ha la riga, con il conteggio a zero e il trattenuto valorizzato.

---

### ⭐ Perché il tipo di movimento divide le righe

Il residuo di un mese è una somma **con segno**. Senza questa divisione le rettifiche si compensano con le fatture ancora da emettere: una nota di credito e
una fattura dello stesso importo danno zero, e il cruscotto direbbe «tutto coperto» con due documenti da produrre. La compensazione nasconde lavoro.

Vale anche per gli oneri, che sono una terza cosa ancora.

---

### ⭐ Perché il motivo divide le righe

Lo stadio «emessa non fatturata» raccoglie situazioni con rimedi opposti:

* `GIRO_IN_CORSO` — un lotto la sta lavorando: si aspetta;
* `RESIDUO` — la fattura non c'è più e nessun giro la riprenderà: si riporta da emettere;
* `SENZA_ATTIVITA_FATTURABILE` — un'anomalia: non c'è niente su cui agire, e va segnalata.

Un numero solo direbbe il falso in due versi: farebbe cercare un guasto dove passa lavoro sano, o nasconderebbe il lavoro perso dentro un passaggio
normale. Fuori da quello stadio il motivo è vuoto. Il criterio sta nella vista delle attività: questa raggruppa e basta.

---

### Chi vede che cosa

Perimetro e visibilità sono quelli della vista delle attività. ⚠️ Senza un utente nella sessione non c'è nessuna riga.

I mesi senza attività non compaiono: li aggiunge chi mostra il calendario.

---

### Test

* `db/pgtap/vendite/test-vw-dash-competenza-v1.sql` — gli stadi e le misure.
* `db/pgtap/vendite/test-fn-list-commessa-attivita-provenienza-v1.sql` — il tipo di movimento, e una riga sola per ogni combinazione.
* `db/pgtap/vendite/test-motivo-non-fatturata-v1.sql` — il motivo.

---

### Note di migrazione

* 2026-08-20 — il tipo di movimento entra fra le dimensioni.
* 2026-08-26 — entra il motivo.
* 2026-09-12 — esce il motivo `IN_ATTESA_LOTTO`: nessun caso lo produce più.

---

{% include-markdown "signature-core.md" %}
