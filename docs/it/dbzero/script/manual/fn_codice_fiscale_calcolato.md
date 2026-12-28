## 📘 Documentazione Concettuale – Funzione `script.fn_codice_fiscale_calcolato`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — i dati della persona da cui si calcola
>
> Approfondimento funzioni:
>
> * [script.fn_codice_fiscale_cognome](/dbzero/script/funzioni/fn_codice_fiscale_cognome) — i tre caratteri del cognome
> * [script.fn_codice_fiscale_nome](/dbzero/script/funzioni/fn_codice_fiscale_nome) — i tre caratteri del nome
> * [script.fn_codice_fiscale_data](/dbzero/script/funzioni/fn_codice_fiscale_data) — anno, mese, giorno e sesso
> * [script.fn_codice_fiscale_luogo](/dbzero/script/funzioni/fn_codice_fiscale_luogo) — il codice del comune o dello stato di nascita
> * [script.fn_codice_fiscale_controllo](/dbzero/script/funzioni/fn_codice_fiscale_controllo) — il carattere di controllo
> * [script.fn_check_codice_fiscale_coerente](/dbzero/script/funzioni/fn_check_codice_fiscale_coerente) — il confronto di un codice scritto con gli stessi dati
>
> Guide:
>
> * [Soggetti e Ruoli Anagrafici](/guide/soggetti-e-ruoli-anagrafici#il-codice-fiscale-corrisponde-alla-persona) — il codice fiscale e i dati della persona

---

### 🎯 Scopo Principale

Calcola il codice fiscale italiano di una persona da cognome, nome, sesso, data e comune di nascita.

Il modulo del soggetto la usa per **proporre** il codice a chi scrive un'anagrafica. Non lo scrive da nessuna parte: lo
accetta o lo cambia l'operatore.

---

### Mette insieme le parti, non le calcola

Ogni parte del codice ha la sua funzione, che è la sede unica della sua regola. Questa le chiama in ordine e aggiunge il
carattere di controllo. Le stesse parti le legge
[`script.fn_check_codice_fiscale_coerente`](/dbzero/script/funzioni/fn_check_codice_fiscale_coerente): un codice proposto
è quindi coerente coi dati da cui nasce.

---

### ⛔ Un dato che manca è un rifiuto, non un'ipotesi

Le parti, da sole, rendono un valore assente quando il dato manca. Qui l'assenza diventa un errore col nome del campo,
perché un codice a metà non si propone. Vale anche per il sesso: solo `M` o `F`, perché ogni altro valore darebbe in
silenzio il codice di un uomo.

I controlli vanno in ordine e si fermano al primo: cognome, nome, sesso, data, comune, codice del luogo.

---

### ⚠️ È il codice base

* **Non tiene conto dell'omocodia.** Quando due persone hanno gli stessi dati, l'Agenzia delle Entrate dà a una un codice
  con lettere al posto di alcune cifre. Dai dati non si ricava: fa fede il codice sul documento.
* **Non guarda se il codice è già di un altro soggetto**: il doppione lo dice l'indice unico, quando si scrive.

---

### Codici errore

| Codice | Quando |
| --- | --- |
| `E_CF_CALCOLO_COGNOME_MANCANTE` | il cognome manca o non ha lettere |
| `E_CF_CALCOLO_NOME_MANCANTE` | il nome manca o non ha lettere |
| `E_CF_CALCOLO_SESSO_NON_VALIDO` | il sesso non è `M` o `F` |
| `E_CF_CALCOLO_DATA_NASCITA_MANCANTE` | la data di nascita manca |
| `E_CF_CALCOLO_COMUNE_MANCANTE` | il comune manca o non esiste |
| `E_CF_CALCOLO_LUOGO_SENZA_CODICE` | il catalogo non conosce il codice del luogo |

---

### Test

* `db/pgtap/script/test-codice-fiscale-calcolato-v1.sql` — codici scritti a mano per un uomo, una donna e una persona
  nata all'estero, un comune senza codice, i codici d'errore a catalogo.

---

{% include-markdown "signature-core.md" %}
