## 📘 Documentazione Concettuale – Funzione `vendite.fn_listino_versione_alla_data`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — le versioni fra cui sceglie
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — dove sta la versione fissata dei prezzi bloccati
>
> Approfondimento funzioni:
>
> * [vendite.fn_listino_versione_in_vigore](/dbzero/vendite/funzioni/fn_listino_versione_in_vigore) — la versione in vigore in un giorno
> * [vendite.fn_listino_versione_operativa](/dbzero/vendite/funzioni/fn_listino_versione_operativa) — la versione su cui si lavora adesso
> * [vendite.fn_contratto_canone_pezzi](/dbzero/vendite/funzioni/fn_contratto_canone_pezzi) — i periodi di un canone
> * [vendite.fn_contratto_kit_componenti](/dbzero/vendite/funzioni/fn_contratto_kit_componenti) — i componenti di un kit addebitato
> * [vendite.fn_contratto_prezzo_scarto](/dbzero/vendite/funzioni/fn_contratto_prezzo_scarto) — perché una voce resta senza prezzo
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — il contratto segue il listino, salvo i prezzi bloccati

---

### 🎯 Scopo Principale

Dice quale versione di listino dà i prezzi a un documento **in un certo giorno**: quella fissata sulla testata, se c'è; altrimenti quella in
vigore quel giorno.

---

### La fissata vince sempre, anche finita

La versione è scritta sulla testata in due casi: il contratto a **prezzi bloccati** e l'offerta **emessa**. Il cliente ha un impegno su quei
prezzi, e la fine della versione non lo toglie. Chi non ha una versione fissata **segue** il listino: in giorni diversi può avere versioni, e
prezzi, diversi.

---

### ⭐ Due domande, due funzioni

| La domanda | La funzione |
| --- | --- |
| quanto costa ciò che addebito **quel giorno**? | questa, con la data dell'addebito |
| su quale versione lavoro **adesso**, per comporre il documento? | `vendite.fn_listino_versione_operativa` |

⛔ La versione di adesso non si usa per un addebito: un canone di un mese passato prenderebbe i prezzi di oggi.

---

### Quando non c'è risposta

Senza listino, o se quel giorno il listino non ha una versione in vigore, non risponde niente. Non è un errore: è il listino finito, o il
vuoto fra due versioni, e chi chiama decide che cosa farne.

Lavora sui **valori** della testata, non sul suo id: la può chiamare anche un controllo che ha in mano la riga non ancora salvata.

---

### Test

* `db/pgtap/vendite/test-listino-versione-in-vigore-v1.sql` — la regola «la fissata, altrimenti quella in vigore» sta qui, e chi la vuole la
  chiede a lei.
* `db/pgtap/vendite/test-contratto-prezzi-bloccati-v1.sql` — il contratto bloccato tiene i suoi prezzi a versione finita; l'altro segue.

---

### Note di migrazione

* 2026-12-17 — nasce dalla versione operativa, per rispondere a qualunque data e non solo a oggi.

---

{% include-markdown "signature-core.md" %}
