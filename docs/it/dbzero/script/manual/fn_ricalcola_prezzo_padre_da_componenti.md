## 📘 Documentazione Concettuale – Funzione `script.fn_ricalcola_prezzo_padre_da_componenti`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_righe_componenti](/dbzero/vendite/tabelle/preventivi_righe_componenti) — una delle cinque tabelle di componenti
> * [vendite.ddt_righe_componenti](/dbzero/vendite/tabelle/ddt_righe_componenti) — l'unica dove il prezzo di un componente può mancare
>
> Approfondimento funzioni:
>
> * [script.trgfn_componenti_ricalcola_padre](/dbzero/script/funzioni/trgfn_componenti_ricalcola_padre) — il trigger che la chiama, su ogni modifica di un componente
> * [vendite.trgfn_riga_documento_provenienza_prezzo](/dbzero/vendite/funzioni/trgfn_riga_documento_provenienza_prezzo) — svuota l'origine quando il prezzo del kit resta vuoto
>
> Guide:
>
> * [Gestione Listini e Pricing](/guide/gestione-listini) — il prezzo di un kit dai suoi componenti
> * [La distinta dei kit](/guide/distinta-dei-kit) — come la distinta arriva nei documenti

---

### 🎯 Scopo Principale

Ricalcola il prezzo della riga di un kit dai suoi componenti attivi e ne dichiara la provenienza: il prezzo sta sui
componenti. La chiama il trigger dei componenti, su preventivi, ordini, contratti, DDT ed eccezioni d'offerta.

---

### Il prezzo del kit: tre casi

| Componenti attivi | Prezzo della riga del kit |
| --- | --- |
| nessuno | zero |
| almeno uno senza prezzo | vuoto: «non si sa» |
| tutti con un prezzo | la somma di prezzo per coefficiente |

⭐ **Un prezzo parziale non esiste.** Su `vendite.ddt_righe_componenti` il prezzo di un componente può mancare (un
kit che viaggia senza vendersi). Una somma che saltasse il componente scoperto darebbe un prezzo sbagliato al posto
di un prezzo assente: il kit a prezzo assente lo ferma il controllo all'emissione, un kit a prezzo parziale passerebbe
e arriverebbe in fattura. Per lo stesso motivo il caso vuoto non si trasforma in zero.

Sulle altre quattro tabelle il prezzo del componente è obbligatorio, e il caso vuoto non si presenta.

---

### La provenienza: COMPONENTI, senza listino

Insieme al prezzo la funzione scrive sulla riga del kit l'origine `COMPONENTI` e svuota versione di listino, riga di
listino e contesto del risolutore: la provenienza del prezzo sta su ciascun componente. Quando il prezzo resta vuoto,
l'origine la svuota `vendite.trgfn_riga_documento_provenienza_prezzo`.

---

### Una funzione per cinque documenti

Lo schema, la tabella della riga, la tabella dei componenti e la colonna che li lega arrivano come argomenti e
entrano nell'istruzione come identificatori quotati. La funzione scrive, e non è `STABLE`.

---

### ⚠️ Che cosa oggi non copre

* **I componenti sotto una riga che non porta un prezzo proprio.** Su contratti ed eccezioni d'offerta una riga di
  adesione o di esclusione deve avere il prezzo vuoto, e lo tiene un vincolo della tabella. La regola «niente
  componenti sotto un'adesione o un'esclusione» sta solo nei verbi che creano i componenti della riga di contratto e
  dell'eccezione d'offerta: nessun trigger dei componenti la tiene. Un componente scritto per altra strada sotto una di quelle righe fa scrivere qui un
  prezzo, e l'operazione finisce nel rifiuto grezzo del vincolo o, sull'esclusione, in un errore che parla d'altro.

---

### Test

* `db/pgtap/script/test-componenti-helpers-v1.sql` — la somma dei componenti attivi, il componente spento escluso.
* `db/pgtap/vendite/test-ddt-componenti-senza-prezzo-v1.sql` — un componente senza prezzo lascia vuoto il prezzo del
  kit, non la somma degli altri.
* `db/pgtap/vendite/test-provenienza-prezzo-riga-documento-v1.sql` — il prezzo del kit dalla somma dei componenti è
  `COMPONENTI`, senza listino.

---

### Note di migrazione

* 2026-08-19 — la formula era la somma con lo zero come ripiego: un componente senza prezzo veniva saltato. Ora un
  componente scoperto lascia vuoto il prezzo del kit.

---

{% include-markdown "signature-core.md" %}
