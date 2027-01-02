## 📘 Documentazione Concettuale – Funzione `vendite.fn_offerta_proietta_stato_revisione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — le offerte e la loro catena di revisioni
> * [config.stati_doc_offerte](/dbzero/config/tabelle/stati_doc_offerte) — le marche di superamento e di emissione
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_offerte_commerciali_revisione](/dbzero/vendite/funzioni/trgfn_offerte_commerciali_revisione) — la chiama quando nasce una revisione
> * [vendite.trgfn_offerte_commerciali_rientro_padre](/dbzero/vendite/funzioni/trgfn_offerte_commerciali_rientro_padre) — la chiama quando una revisione si annulla o si cancella
> * [vendite.trgfn_offerte_commerciali_guard_transizione](/dbzero/vendite/funzioni/trgfn_offerte_commerciali_guard_transizione) — giudica i due passaggi
> * [vendite.fn_annulla_offerta](/dbzero/vendite/funzioni/fn_annulla_offerta) — la conferma prima di annullare una revisione
> * [vendite.fn_preventivo_proietta_stato_smistamento](/dbzero/vendite/funzioni/fn_preventivo_proietta_stato_smistamento) — la proiezione gemella del preventivo
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — i passaggi di processo
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — le revisioni

---

### 🎯 Scopo Principale

Porta un'offerta nello stato che le sue revisioni **vive** dicono. Lo stato di un'offerta rivista è una conseguenza delle sue revisioni, non una scelta di chi scrive.

---

### La regola

| L'offerta | Le sue revisioni | Diventa |
| --- | --- | --- |
| non superata | almeno una viva | superata |
| superata | nessuna viva | emessa |
| in ogni altro caso | | resta com'è |

Viva è una revisione non annullata: ⭐ **una revisione annullata, o che non c'è più, non rimpiazza nessuno**.

---

### Chi la fa scattare

Non la chiede nessun operatore. La causa la prendono i trigger della testata, su ogni strada:

* la **nascita** di una revisione;
* l'**annullo** di una revisione;
* la **cancellazione** di una revisione ancora in bozza e vuota.

L'annullo che fa tornare emessa l'offerta precedente si conferma prima, perché è un legame. La cancellazione no: una bozza vuota non ha legami da confermare.

---

### Chi giudica

La funzione scrive, ma il passaggio lo giudica il guard di transizione. Una revisione inserita su un'offerta in bozza chiederebbe un superamento che la matrice non ammette, ed è rifiutata (`E_OFFERTA_TRANSIZIONE_NON_AMMESSA`). Anche la regola «si torna
emessi solo senza una revisione viva» resta nel guard, per chiunque scriva.

Quali stati siano il superamento e l'emissione lo dice il vocabolario.

---

### Perché gira coi diritti del proprietario

Lo stato dipende da tutte le revisioni, non da quelle che vede chi ne crea o ne annulla una. E la porta che protegge la colonna di stato si apre solo ai verbi.

---

### ⚠️ Che cosa oggi non copre

* **Legge lo stato dell'offerta senza bloccarla.** Due revisioni create insieme possono nascere entrambe, e la seconda chiamata trova l'offerta già superata senza accorgersene (OC-8).

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — l'offerta non è indicata.
* `E_CONFIG_MANCANTE` — il vocabolario non ha esattamente uno stato attivo di superamento, o non ne ha uno di emissione.

Un'offerta che non c'è non è un errore: non succede niente.

---

### Test

* `db/pgtap/vendite/test-offerta-al-modello-v1.sql` — i due passaggi.
* `db/pgtap/vendite/offerte_commerciali/test_offerte_commerciali_revisione_trigger.sql` — la nascita di una revisione.
* `db/pgtap/vendite/offerte_commerciali/test-offerte-rientro-padre-revisione-annullata.sql` — il rientro.
* `db/pgtap/vendite/offerte_commerciali/test-trgfn-offerte-revisione-guard-config.sql` — il vocabolario incompleto.

---

### Note di migrazione

* 2026-10-26 — nasce coi verbi dell'offerta: prima i due trigger scrivevano lo stato da sé (brief-modello-documento-vendita).
* 2026-11-08 — anche la cancellazione di una revisione riporta indietro l'offerta; prima restava superata (brief-db-sorgente-documento-e-riga).

---

{% include-markdown "signature-core.md" %}
