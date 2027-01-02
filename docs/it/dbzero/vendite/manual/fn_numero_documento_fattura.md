## 📘 Documentazione Concettuale – Funzione `vendite.fn_numero_documento_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — dove anno, serie e numero stanno in tre colonne
>
> Approfondimento viste:
>
> * [vendite.vw_fatture_lista](/dbzero/vendite/views/vw_fatture_lista) — la lista delle fatture, che lo mostra
>
> Approfondimento funzioni:
>
> * [vendite.fn_documento_lineage_nodi](/dbzero/vendite/funzioni/fn_documento_lineage_nodi) — il grafo dei documenti, che lo mostra sui nodi
>
> Guide:
>
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — come si scrive l'identità di ogni documento

---

### 🎯 Scopo Principale

Dice come si scrive il numero di una fattura: il numero, un trattino e la serie.

È la sede unica di quella scrittura, per ogni lista, grafo o pagina che mostri il numero di una fattura.

---

### Perché la fattura ne ha bisogno

Per una bolla, un ordine o un reso la colonna del numero è già la stringa che si legge, `DDT0000031`. Per la fattura il
numero è un **contatore**, e l'identità sta in tre colonne: anno, serie e numero.

⛔ Il contatore nudo non è sbagliato, è **ambiguo**: nello stesso anno possono esistere una fattura 1 e una nota di
credito 1, e in una lista sarebbero indistinguibili.

---

### La regola, e i suoi tre casi

| Caso | Che cosa esce |
| --- | --- |
| numero 103, serie `VX2` | `103 - VX2` |
| numero 1, serie assente, vuota o di soli spazi | `1`, senza un trattino orfano |
| non ancora numerata | niente, anche se la serie c'è |

* ⛔ **L'anno resta fuori di proposito**: accanto c'è sempre la data, e ripeterlo lo direbbe due volte.
* ⛔ **«Niente» è un valore assente, non una stringa vuota.** Il primo dice «non c'è», e chi mostra usa la sua scritta,
  per esempio «non numerato». La seconda disegnerebbe una casella vuota.

---

### ⚠️ I due modi silenziosi di sbagliarla

Sono il motivo per cui la sede è una sola: chi riscrive la regola a mano non ha ragione di ricordarli.

1. **La serie che manca.** In SQL una concatenazione con un valore assente annulla tutto: il numero **sparisce**, senza
   nessun errore.
2. **La serie vuota ma presente.** Esce un trattino orfano.

---

### Due scelte tecniche, e perché

* **Prende i valori, non l'id della fattura.** Con l'id dovrebbe leggere la riga, e in una lista sarebbe una lettura per
  ogni fattura. Così è pura, il pianificatore la assorbe nella query, e si prova senza costruire un documento.
* **Non è dichiarata «vuota se manca un parametro»**, ed è la scelta che regge metà della regola: la serie assente è un
  caso normale, e la risposta giusta è il numero da solo. Quella dichiarazione, messa per abitudine, lo spegnerebbe senza
  far fallire nessun controllo di forma.

---

### ⛔ Non è la stringa per lo SDI

Il tracciato della fattura elettronica compone anno, serie e numero senza separatori, per una macchina. Sono due contratti
con due destinatari diversi, e restano separati: unirli vorrebbe dire scoprire, il giorno in cui uno cambia, di averli
legati.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/vendite/test-fn-numero-documento-fattura.sql` — i tre casi, i tre modi di non avere una serie, e le due
  proprietà che dal risultato non si vedono. Tutto senza costruire documenti.

---

{% include-markdown "signature-core.md" %}
