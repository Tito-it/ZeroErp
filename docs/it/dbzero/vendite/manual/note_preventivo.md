## 📘 Documentazione Concettuale – Tabella `vendite.note_preventivo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.note](/dbzero/vendite/tabelle/note) — la tabella madre: tipi di ancora, posizioni, stampa
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — il documento
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) — le righe
>
> Guide:
>
> * [Le righe del documento](/guide/righe-del-documento) — le note di riga, e dove passano

---

### 🎯 Scopo Principale

È la partizione di `vendite.note` con le note dei preventivi: testi sul documento intero o su una sua riga.

Le regole comuni a tutte le note stanno nella pagina della tabella madre.

---

### Che cosa ha di suo

* Una nota sta su un preventivo che esiste, e se è di riga su una riga che esiste: cancellati loro, sparisce.
* Si tocca solo finché il preventivo è in bozza, tranne il segno che la manda o no in stampa.
* Una riga con una nota non si spegne.
* Le note di riga passano alla revisione e alla riga d'ordine, quelle del documento no.

---

{% include-markdown "signature-core.md" %}
