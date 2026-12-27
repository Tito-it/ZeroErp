## 📘 Documentazione Concettuale – Funzione `script.fn_segment_key_uid`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe di commessa, con la loro chiave
>
> Approfondimento funzioni:
>
> * [script.fn_segment_key](/dbzero/script/funzioni/fn_segment_key) — il costruttore della chiave e la sua grammatica
> * [script.fn_segment_key_sorgente](/dbzero/script/funzioni/fn_segment_key_sorgente) — legge il tipo di documento
> * [script.fn_segment_key_riga](/dbzero/script/funzioni/fn_segment_key_riga) — legge la riga del documento
> * [vendite.fn_documento_uid_di_attivita](/dbzero/vendite/funzioni/fn_documento_uid_di_attivita) — il documento di un'attività, da cui il gruppo fatturabile
> * [vendite.trgfn_commesse_attivita_guard_sorgente_segment](/dbzero/vendite/funzioni/trgfn_commesse_attivita_guard_sorgente_segment) — il guard che confronta chiave e provenienza
>
> Guide:
>
> * [Guida Tecnica – API Commesse (DB layer)](/guide/gestione-commesse) — il push dei documenti verso la commessa

---

### 🎯 Scopo Principale

Legge dalla chiave di una riga di commessa l'identificativo universale del documento da cui viene.

La chiave porta sempre l'uid della testata, anche per i documenti che altrove si citano col loro id numerico: qui si legge
allo stesso modo per tutti.

---

### Accetta solo un uid scritto bene

Il secondo pezzo della chiave dev'essere un uid in forma canonica, con le minuscole. Altrimenti il risultato è assente: succede per le righe
scritte a mano, la cui chiave nomina la commessa e un numero, e per una chiave fuori grammatica. Non solleva e non
indovina.

I suffissi che altre righe aggiungono alla chiave, per esempio il componente di un kit, non disturbano la lettura.

---

### Test

* `db/pgtap/script/test-fn-segment-key-grammatica-v1.sql` — l'uid letto dalle chiavi del costruttore.

---

{% include-markdown "signature-core.md" %}
