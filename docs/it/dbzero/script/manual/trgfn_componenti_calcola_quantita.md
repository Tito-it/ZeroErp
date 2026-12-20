## 📘 Documentazione Concettuale – Trigger function `script.trgfn_componenti_calcola_quantita`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_righe_componenti](/dbzero/vendite/tabelle/preventivi_righe_componenti) — una delle cinque tabelle di componenti su cui è montata
> * [vendite.offerte_commerciali_eccezioni_componenti](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni_componenti) — i componenti di un kit forzato in un'offerta
>
> Approfondimento funzioni:
>
> * [script.trgfn_componenti_propaga_qta](/dbzero/script/funzioni/trgfn_componenti_propaga_qta) — l'altra metà: quando cambia la quantità della riga, riscrive i componenti
> * [script.trgfn_qta_from_operativa](/dbzero/script/funzioni/trgfn_qta_from_operativa) — calcola la quantità della riga del kit, che questa legge
>
> Guide:
>
> * [La distinta dei kit](/guide/distinta-dei-kit) — come la distinta arriva nei documenti
> * [Gestione Listini e Pricing](/guide/gestione-listini) — i componenti di un kit nel ciclo dei documenti

---

### 🎯 Scopo Principale

Calcola la quantità di un componente di kit come coefficiente della distinta per la quantità della riga del kit, a
ogni inserimento e a ogni modifica del componente. La quantità del componente non è un campo libero: quella che arriva
da chi scrive viene sempre sostituita.

---

### La quantità del componente segue la riga del kit

Il componente porta il coefficiente copiato dalla distinta quando il kit entra nel documento. La funzione legge la
quantità della riga del kit e scrive sul componente il prodotto dei due, senza confrontarlo con il valore ricevuto:
è una riscrittura incondizionata.

Le due metà della regola stanno in due trigger:

* questa, `BEFORE INSERT OR UPDATE` sulla tabella dei componenti, per il componente che nasce o che cambia;
* `script.trgfn_componenti_propaga_qta`, `AFTER UPDATE` sulla riga del kit, per i componenti già scritti quando
  cambia la quantità del kit.

---

### Una funzione, cinque montaggi

La funzione non sa su quale documento lavora: i tre argomenti del montaggio le dicono lo schema, la tabella della
riga del kit e la colonna che collega il componente alla sua riga. È montata, nella fase `_m50_`, sui componenti di
preventivi, ordini, DDT, contratti ed eccezioni d'offerta.

L'ordine rispetto agli altri trigger della tabella lo decide il nome, e non è lo stesso sulle cinque tabelle: sulle
eccezioni d'offerta tutti i guard dei componenti girano prima del calcolo; su preventivi, ordini, DDT e contratti
il guard del prezzo obbligatorio, quello dei componenti obbligatori e la provenienza del prezzo hanno un prefisso
accorciato e girano dopo il calcolo, dopo l'audit e dopo il `tx_id`. Il calcolo non dipende da loro.

---

### ⚠️ Che cosa oggi non copre

* **La riga del kit senza quantità.** Su contratti, eccezioni d'offerta e preventivi la quantità della riga può
  essere vuota (una fonte della quantità a valle). In quel caso la funzione scrive sul componente il coefficiente
  come se la riga valesse uno. I verbi che creano i componenti del contratto e dell'offerta, invece, su una riga
  senza quantità non creano componenti, e la propagazione, quando la quantità del kit diventa vuota dopo, viene riscritta da questa funzione
  con lo stesso coefficiente per uno. Il componente dichiara così una quantità che la riga del kit non ha.

---

### Test

* `db/pgtap/script/test-componenti-helpers-v1.sql` — il calcolo all'inserimento di un componente.
* `db/pgtap/vendite/test-componenti-propaga-qta-da-operativa-v1.sql` — il ricalcolo quando cambia la quantità
  della riga del kit.
* `db/pgtap/vendite/test-preventivi-righe-componenti-v1.sql` — il montaggio sui componenti del preventivo.

---

{% include-markdown "signature-core.md" %}
