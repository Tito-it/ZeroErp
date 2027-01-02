## 📘 Documentazione Concettuale – Vista `vendite.vw_dash_commesse_respinte`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_log](/dbzero/vendite/tabelle/fatturazione_lotti_log) — il diario del lotto, da cui legge
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il giro in cui è successo
>
> Approfondimento viste:
>
> * [vendite.vw_dash_competenza_errori](/dbzero/vendite/views/vw_dash_competenza_errori) — gli errori vivi, con l'elenco delle stesse commesse
>
> Guide:
>
> * [Cruscotti fatturazione](/guide/cruscotti-fatturazione) — gli errori della lente della competenza

---

### 🎯 Scopo Principale

Quali commesse un giro di fatturazione ha respinto, e perché. Non «quante ne sono fallite», ma quali: è la sola forma su cui qualcuno può agire.

Il giro lavora una commessa alla volta, e se una fallisce prosegue con le altre. Il passo si chiude con un errore parziale, e il motivo di ogni
commessa resta nel diario del lotto: da qui si legge.

---

### Che cosa dice una riga

La commessa, il codice e la frase del rifiuto, il motivo, quando è successo, il lotto con il suo stato e il suo mese, e l'azienda.

Il **motivo** (`dettaglio`) è la frase di dominio, per esempio quale dato manca alla commessa.

⭐ **`respinta_il` è una data, non uno stato.** Una colonna «respinta» resterebbe accesa anche dopo che un giro successivo ha ripreso la
commessa, e chi legge non saprebbe di guardare una fotografia vecchia.

---

### ⛔ Perché legge il diario e non il riepilogo del passo

Anche il riepilogo del passo porta un elenco di commesse fallite, e sembra la sorgente ovvia. Ma è **troncato** alle prime, perché è solo una
traccia: con una commessa in più, quella sparirebbe senza che niente lo dica.

Il diario è completo, e porta la commessa in un campo suo. Ci si aggancia per chiave, non leggendo il numero dentro la frase, che cambia il giorno che
qualcuno la riscrive meglio.

---

### ⚠️ Zero righe non vuol dire «nessuna respinta»

Il perimetro delle aziende sta dentro la vista. Senza un utente nella sessione il perimetro è vuoto, e la vista con lui: in dubbio non si mostra. Chi
la interroga a mano imposta prima l'utente.

---

### ⚠️ Che cosa oggi non copre

* **Una commessa può comparire più volte nello stesso giro.** Il diario scrive una riga per ogni **documento** che la commessa alimenta nel lotto,
  perché ognuno si possa togliere dal giro. La vista non le riunisce: una commessa che alimenta due fatture esce due volte, con lo stesso motivo.

---

### Test

* `db/pgtap/vendite/test-vw-dash-commesse-respinte-v1.sql` — tutte le respinte, anche quando sono più di quelle del riepilogo, e la ricerca
  della commessa per chiave.

---

{% include-markdown "signature-core.md" %}
