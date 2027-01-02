## 📘 Documentazione Concettuale – Tabella `vendite.articoli_spesa`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — gli articoli, ognuno con la sua voce di spesa
> * [vendite.articoli_gruppi](/dbzero/vendite/tabelle/articoli_gruppi) — il gruppo di voce
> * [vendite.articoli_tipologie](/dbzero/vendite/tabelle/articoli_tipologie) — il tipo di voce

---

### 🎯 Scopo Principale

Il catalogo delle voci di spesa: una classificazione degli articoli pensata per i riepiloghi di una bolletta, come l'energia, il gas o gli
oneri.

È la terza classificazione dell'articolo, accanto al gruppo e al tipo di voce, e indipendente da loro. A differenza delle altre due non
delimita i titoli IVA: cambiarla non ha effetto sull'imposta.

---

### Una voce in uso non si spegne

Si spegne una voce che non serve più, senza cancellarla. Finché un articolo attivo la usa, lo spegnimento è rifiutato. Il codice è unico, e
si scrive in maiuscolo.

---

### ⚠️ Che cosa oggi non copre

* **Il testo per la fattura non arriva su nessuna fattura.** `descrizione_fattura` nasce come testo da mostrare al cliente, distinto dalla
  descrizione interna. Si può scrivere, ma nessuna stampa, vista o calcolo la legge (TR-20).
* **Nessun documento riepiloga per voce di spesa.** La voce si vede sulla scheda dell'articolo, e lì si ferma.

---

{% include-markdown "signature-core.md" %}
