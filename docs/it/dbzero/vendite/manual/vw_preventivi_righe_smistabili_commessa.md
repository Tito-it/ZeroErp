## 📘 Documentazione Concettuale – Vista `vendite.vw_preventivi_righe_smistabili_commessa`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) — le righe
> * [config.nature_vendita](/dbzero/config/tabelle/nature_vendita) — merce o servizio
>
> Approfondimento viste:
>
> * [vendite.vw_preventivi_righe_smistabili_ordine](/dbzero/vendite/views/vw_preventivi_righe_smistabili_ordine) — la gemella della merce
>
> Approfondimento funzioni:
>
> * [vendite.fn_list_preventivi_da_pushare](/dbzero/vendite/funzioni/fn_list_preventivi_da_pushare) — l'elenco dell'invio in commessa
> * [vendite.fn_preventivo_ha_residuo_commessa](/dbzero/vendite/funzioni/fn_preventivo_ha_residuo_commessa) — se resta qualcosa da inviare
> * [script.fn_get_stato_push_segment](/dbzero/script/funzioni/fn_get_stato_push_segment) — se una riga è già in commessa
> * [script.fn_segment_key](/dbzero/script/funzioni/fn_segment_key) — la chiave con cui la si cerca
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — lo smistamento

---

### 🎯 Scopo Principale

Elenca le righe di preventivo che si possono ancora mandare in commessa: i servizi una tantum non ancora inviati.

---

### ⭐ La regola sta qui, e solo qui

L'elenco dell'invio e la domanda «resta qualcosa da inviare?» leggono questa vista, e dalla seconda dipendono il pulsante e lo stato del
preventivo. Nessuno ricostruisce il filtro per conto suo.

---

### Quando una riga c'è

* è attiva, con quantità maggiore di zero e prezzo non negativo;
* è un servizio: la sua natura ha per destinazione la commessa. Una riga **senza natura**, di prima che la natura esistesse, si tratta come
  un servizio;
* non è già in commessa.

Le condizioni sul documento (che sia accettato, il mese di competenza) non stanno qui: le mette chi legge.

---

### «Già in commessa» lo dice il classificatore comune

Una riga è già inviata quando in commessa c'è una riga viva con la sua chiave, compresi i componenti di un kit e le rettifiche. Conta
l'**invio**, non la fatturazione: `EVASO` vuol dire «tutto smistato», non «tutto fatturato». Se contasse la fatturazione, il preventivo non
diventerebbe mai evaso all'invio, perché le righe di commessa nascono non emesse.

⭐ **Una riga di commessa annullata non occupa.** Annullata la commessa, la riga del preventivo torna da mandare e ricompare qui.

---

### La merce non c'è

Va in un ordine, e ha la sua vista gemella. La vista applica il perimetro di chi la interroga.

---

### ⚠️ Che cosa oggi non copre

* **Un servizio con quantità negativa, o con prezzo negativo, non va da nessuna parte.** Non è da mandare e non è nemmeno residuo: il
  preventivo diventa evaso senza che quella riga arrivi in commessa, e nessuno lo dice (PR-2). Il pannello dello smistamento invece continua
  a mostrarla come residua (PR-7).

---

### Test

* `db/pgtap/vendite/test-fn-preventivo-ha-residuo-commessa-v1.sql` — righe emesse, non emesse, a componenti e annullate.
* `db/pgtap/vendite/test-fn-list-preventivi-da-pushare-righe-ids-v1.sql` — l'invio di alcune righe.
* `db/pgtap/vendite/test-annullo-commessa-v1.sql` — la riga che torna da mandare.

---

### Note di migrazione

* 2026-06-28 — il residuo si misura sull'invio; prima sulla fatturazione, e il preventivo restava accettato.
* 2026-10-12 — «già in commessa» viene dal classificatore comune; prima una riga annullata occupava per sempre
  (brief-db-annullo-a-valle-riapre-a-monte).

---

{% include-markdown "signature-core.md" %}
