## 📘 Documentazione Concettuale – Funzione `script.fn_check_codice_fiscale_coerente`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — il codice fiscale e i dati della persona che si confrontano
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_soggetti_guard_cf_coerente](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_cf_coerente) — il guard che la solleva a ogni scrittura del soggetto
> * [script.fn_valida_codice_fiscale](/dbzero/script/funzioni/fn_valida_codice_fiscale) — la forma del codice, che si giudica prima
> * [script.fn_codice_fiscale_cognome](/dbzero/script/funzioni/fn_codice_fiscale_cognome) — i tre caratteri del cognome
> * [script.fn_codice_fiscale_nome](/dbzero/script/funzioni/fn_codice_fiscale_nome) — i tre caratteri del nome
> * [script.fn_codice_fiscale_data](/dbzero/script/funzioni/fn_codice_fiscale_data) — anno, mese, giorno e sesso
> * [script.fn_codice_fiscale_luogo](/dbzero/script/funzioni/fn_codice_fiscale_luogo) — il codice del comune o dello stato di nascita
> * [script.fn_codice_fiscale_controllo](/dbzero/script/funzioni/fn_codice_fiscale_controllo) — il carattere di controllo
> * [script.fn_codice_fiscale_calcolato](/dbzero/script/funzioni/fn_codice_fiscale_calcolato) — il codice proposto, composto dalle stesse parti
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici#il-codice-fiscale-corrisponde-alla-persona) — il codice fiscale corrisponde alla persona

---

### 🎯 Scopo Principale

Dice perché un codice fiscale italiano di persona non corrisponde ai dati scritti sul soggetto: rende l'elenco dei motivi, vuoto quando il codice torna. Non solleva: il rifiuto lo scrive chi la chiama.

La regola del dominio (che cosa si confronta, quando, chi può scrivere un codice incoerente) la racconta la guida
[Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici#il-codice-fiscale-corrisponde-alla-persona):
questa pagina dice come la funzione la applica.

---

### Una famiglia di funzioni, una parte ciascuna

Il codice fiscale di persona è fatto di parti, e ogni parte ha la sua funzione, che è la sede unica della sua
regola:

| Parte | Funzione |
| --- | --- |
| tre caratteri del cognome | `script.fn_codice_fiscale_cognome` |
| tre caratteri del nome | `script.fn_codice_fiscale_nome` |
| anno, lettera del mese, giorno (più quaranta per le donne) | `script.fn_codice_fiscale_data` |
| codice del comune di nascita, o dello stato per chi è nato all'estero | `script.fn_codice_fiscale_luogo` |
| carattere di controllo | `script.fn_codice_fiscale_controllo` |

Le stesse parti le compongono `script.fn_codice_fiscale_calcolato`, che propone il codice dai dati, e la fixture
dei pgTAP `dbops.fn_pgtap_cf_libero`. Le parti sono dettagli: le descrive il loro commento nella scheda, e non
hanno una pagina propria. Questa funzione le confronta con il codice scritto.

---

### Si confronta solo il dato presente

Per ogni parte la funzione chiede alla sua funzione il valore atteso, lo confronta con quello letto dal codice e,
se sono diversi, aggiunge un motivo. Un dato che manca sul soggetto non produce un valore atteso, e quella parte
non si giudica.

* **Omocodia.** Nelle posizioni delle cifre (anno, giorno, numero del comune) una lettera dell'omocodia vale la
  sua cifra: un codice omocodico coerente è coerente.
* **Sesso.** Un giorno oltre quaranta è di una donna. Si giudica solo quando il sesso del soggetto è `M` o `F`.
* **Data.** Si confrontano anno, mese e giorno, tolto l'eventuale quaranta: la differenza di sesso la dice il
  motivo del sesso, non quello della data.
* **Luogo.** Si giudica solo se il codice letto è il codice catastale di un comune o di uno stato a catalogo: un
  comune soppresso, che il catalogo non conosce più, non rende il codice incoerente.
* **Forma.** Un codice che non è di sedici lettere e cifre non si giudica: rende l'elenco vuoto, perché la forma
  è di [`script.fn_valida_codice_fiscale`](/dbzero/script/funzioni/fn_valida_codice_fiscale), che parla prima.

Ogni motivo porta il codice d'errore, il dato che non torna, il valore atteso e quello letto, e i valori per il
messaggio. I motivi escono nell'ordine cognome, nome, data, sesso, luogo.

---

### Chi la legge

* Il guard `anagrafiche.trgfn_soggetti_guard_cf_coerente`, alla nascita del soggetto e a ogni cambio del codice o
  di un dato che lo compone, solleva il primo motivo. Guarda solo i soggetti italiani con natura di formato
  `ALFANUM_16`, e lascia passare il SUPER_ADMIN.
* Il backend, nel controllo del codice fiscale del form del soggetto, mostra tutti i motivi come referto.

Stato e natura li decide chi chiama: la funzione confronta un codice e dei dati, senza sapere di quale soggetto
sono.

---

### ⚠️ Che cosa oggi non copre

* Con la data o il comune di nascita assenti, le posizioni della data o del luogo non si confrontano, e la forma
  del codice non guarda che cosa sta in ciascuna posizione: un codice con lettere al posto delle cifre di data o
  luogo, se il carattere di controllo torna, passa sia la forma sia la coerenza.

---

### Codici errore

Non solleva. I motivi che rende portano i codici `E_CF_INCOERENTE_COGNOME`, `E_CF_INCOERENTE_NOME`,
`E_CF_INCOERENTE_DATA_NASCITA`, `E_CF_INCOERENTE_SESSO`, `E_CF_INCOERENTE_LUOGO_NASCITA`, che il guard solleva.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-cf-coerente-v1.sql` — le parti, la check (coerente, omocodico, i cinque
  motivi in ordine, sesso e luogo non giudicati, codice di altra forma) e il guard (il rifiuto dell'operatore, la
  forma che parla prima, il SUPER_ADMIN).
* `db/pgtap/script/test-codice-fiscale-calcolato-v1.sql` — il codice calcolato è coerente coi dati da cui nasce.

---

{% include-markdown "signature-core.md" %}
