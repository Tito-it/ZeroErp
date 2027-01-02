## 📘 Documentazione Concettuale – Funzione `vendite.fn_componi_numero_documento`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — da dove vengono prefisso, suffisso e cifre
>
> Approfondimento funzioni:
>
> * [vendite.fn_assegna_numero_documento](/dbzero/vendite/funzioni/fn_assegna_numero_documento) — chi la chiama, dopo aver controllato le cifre
>
> Guide:
>
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — «La composizione si prova in una riga»

---

### 🎯 Scopo Principale

Compone la stringa di un numero di documento: prefisso, corpo, progressivo completato con gli zeri, suffisso.

Per esempio `DDT` e il progressivo 123 su sette cifre danno `DDT0000123`; `CMM-`, il corpo `ACME-2026-` e il progressivo
7 su nove cifre danno `CMM-ACME-2026-000000007`; un suffisso `/A` senza prefisso dà `0000001/A`.

---

### ⭐ È pura, ed è il motivo per cui esiste da sola

Riceve dei valori e restituisce una stringa. Non legge, non scrive, e non sa che cosa sia un documento.

Per verificare che un numero esca formattato bene non serve quindi fabbricare un documento intero, con le sue righe e le
sue transizioni: basta una riga di prova coi valori che si vogliono. Essendo pura, il pianificatore la può anche
assorbire nella query.

---

### Il corpo: la parte che varia

Prefisso, cifre e suffisso sono di tutte le famiglie. Il corpo nomina ciò che cambia: può essere vuoto, portare l'anno,
o la sigla dell'azienda e l'anno. Che cosa ci va lo decide chi chiama.

---

### ⚠️ Il separatore non è un parametro, ed è una decisione

Se serve, si scrive **dentro il prefisso** (`CMM-`). Con un campo a parte, un prefisso vuoto lascerebbe il separatore
orfano in testa, e chi spezza quel codice sul trattino troverebbe un primo pezzo vuoto.

Resta un trattino dentro il corpo, fra sigla, anno e progressivo: quello è del documento e non della forma, e nasce dove
si costruisce il corpo.

---

### ⛔ Le cifre in più si tagliano: il controllo sta in chi chiama

Il riempimento con gli zeri **taglia** un progressivo più lungo delle cifre: `100` su due cifre diventa `10`. La funzione
non lo impedisce, perché è pura e sollevare un errore scrive nel log. Lo impedisce chi la chiama, che si ferma prima di
comporre. Un chiamante nuovo deve fare lo stesso controllo.

Se le cifre non si passano, valgono sette.

---

### ⚠️ Senza progressivo, nessun numero

Se il progressivo manca il risultato è vuoto, non un numero a metà: chi compone senza progressivo sta sbagliando.

⭐ Gli altri pezzi invece possono mancare: un registro senza prefisso o senza suffisso è un caso legittimo. Per questo la
funzione **non** è dichiarata «vuota se manca un parametro»: quella scorciatoia trasformerebbe tutti quei casi in un
numero assente.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/vendite/test-numero-prefisso-registro-v1.sql` — la composizione su una tabella di casi, senza documenti.

---

{% include-markdown "signature-core.md" %}
