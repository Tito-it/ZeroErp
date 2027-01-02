## 📘 Documentazione Concettuale – Tabella `vendite.recuperi_numeri_fatture`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.recuperi_numeri](/dbzero/vendite/tabelle/recuperi_numeri) — l'atto di recupero a cui la riga appartiene
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — il documento che portava il numero
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il recupero dei numeri di fatture non inviate

---

### 🎯 Scopo Principale

Dice quali fatture ha liberato un atto di recupero: una riga per fattura, col registro, l'anno, la serie, il numero e
la data che la fattura portava, e il cliente a cui era intestata.

Come l'atto, è in sola aggiunta e non scade. La vede chi vede il suo atto.

---

### ⚠️ La fattura e il lotto sono nominati senza legame

`fattura_id` e `lotto_id` sono gli id che fattura e lotto avevano al momento del recupero. **Non hanno una chiave
esterna**, di proposito.

Il lotto liberato torna in bozza e si rigenera, e la rigenerazione può cancellare la fattura e farne nascere un'altra.
Un legame avrebbe due esiti, tutti e due sbagliati: fermare la rigenerazione, oppure togliere la riga a un registro
che non deve perdere niente.

Per questo i valori che servono a rispondere stanno copiati nella riga. Chi cerca «la fattura 185 del 2026» la trova
qui anche quando in `vendite.fatture` quel numero appartiene ormai a un altro documento.

---

### Due anni, non uno

* `anno` è l'anno fiscale che la fattura portava.
* `contatore_anno` è l'anno del contatore che le aveva dato il numero: vale `0` quando il registro numera in
  continuo, senza azzerare a gennaio.

---

{% include-markdown "signature-core.md" %}
