## 📘 Documentazione Concettuale – Tabella `vendite.attivita_consumi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il cliente a cui il consumo si addebita
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — la riga di commessa che ne nasce
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura a cui il consumo può essere legato
> * [catalogo.unita_misura](/dbzero/catalogo/tabelle/unita_misura) — l'unità della misura
>
> Approfondimento funzioni:
>
> * [vendite.fn_list_consumi_da_pushare](/dbzero/vendite/funzioni/fn_list_consumi_da_pushare) — i consumi da mandare in commessa
>
> Guide:
>
> * [Gestione commesse](/guide/gestione-commesse) — il push dei documenti in commessa

---

### 🎯 Scopo Principale

La testata di un consumo utility (gas, luce, acqua): quanto ha consumato un cliente in un periodo, e se il calcolo è riuscito. È il
documento d'origine della riga di commessa con cui il consumo si fattura.

---

### ⚠️ Una tabella in costruzione

C'è il totale del periodo, non il dettaglio: fasce, minimi e componenti di tariffa cambiano da un'utility all'altra, e non hanno ancora
una tabella. Un consumo diventa per ora una sola riga di commessa, con la quantità totale e senza prezzo.

---

### Che cosa dice un consumo

* **Di chi è**: il billing account, sempre.
* **Di quando è**: il mese di competenza, sempre; l'inizio e la fine del periodo misurato, che possono mancare.
* **Quanto**: il consumo totale e la sua unità, che possono mancare.
* **Com'è andato il calcolo**: riuscito (`OK`), con un avviso (`WARNING`) o fallito (`ERRORE`). In commessa vanno solo i riusciti.
* **Se è già su una fattura**: `fattura_id` lega il consumo a un documento. Un consumo legato non va in commessa.

Le modifiche si conservano nello storico.

---

### Il legame con la fatturazione

La strada normale passa dalla commessa: la riga di commessa cita il consumo come suo documento d'origine, e un consumo citato non si
cancella. `vendite.attivita_fatturabili` ha anche una colonna propria verso il consumo, `attivita_consumi_id`, che l'emissione non
scrive.

---

### ⚠️ Che cosa oggi non copre

* **Il periodo che manca.** La tabella ammette un consumo senza inizio o fine, ma la riga di commessa li pretende: quel consumo non
  riesce a entrare in commessa (CO-8).

---

{% include-markdown "signature-core.md" %}
