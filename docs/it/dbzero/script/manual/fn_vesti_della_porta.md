## 📘 Documentazione Concettuale – Funzione `script.fn_vesti_della_porta`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_porte](/dbzero/anagrafiche/tabelle/emittenti_fiscali_porte) — le porte delle aziende
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le vesti di una credenziale
>
> Approfondimento funzioni:
>
> * [script.fn_porta_dell_indirizzo](/dbzero/script/funzioni/fn_porta_dell_indirizzo) — la porta da cui arriva la richiesta
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — la regola di una veste che vale oggi
> * [script.fn_veste_della_sessione](/dbzero/script/funzioni/fn_veste_della_sessione) — la veste scelta, rivalidata a ogni richiesta
>
> Guide:
>
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — le porte e le vesti
> * [Gli Emittenti Fiscali](/guide/emittenti-fiscali) — le porte: da dove entrano i clienti dell'azienda

---

### 🎯 Scopo Principale

Dice quali vesti una porta apre a una credenziale: le vesti `CLIENTE` sull'azienda della porta e le vesti
`FORNITORE_PORTALE`, purché utilizzabili oggi. Il login le offre, e controlla con questa funzione la veste scelta.

---

### Che cosa apre una porta

* Le vesti **`CLIENTE`** sull'azienda della porta: un cliente non sceglie di quale azienda è cliente, lo dice
  l'indirizzo da cui entra.
* Le vesti **`FORNITORE_PORTALE`**, che non hanno un'azienda: la porta le apre ovunque.
* ⛔ L'operatore e l'API non entrano da una porta: le loro vesti non escono mai.

Solo le vesti utilizzabili oggi (`script.fn_veste_utilizzabile`). La porta non apre niente di nuovo: sceglie fra le
vesti che la credenziale ha già. Il backend non le filtra da sé.

Quale porta sia lo dice `script.fn_porta_dell_indirizzo`, la sede unica della regola.

---

### Porta sconosciuta e credenziale senza vesti

* Una porta sconosciuta, spenta, o un indirizzo che non ha la forma di un indirizzo di porta: `E_PORTA_NON_TROVATA`.
* Una credenziale assente, o senza vesti che la porta apre: nessuna riga, senza errore.

---

### ⭐ Perché gira come proprietario

Chi entra non ha ancora una veste, e le GUC della sessione non sono scritte: sotto la row level security le vesti
non gli si mostrerebbero. Per questo è `SECURITY DEFINER`, col `search_path` fissato.

---

### Codici errore

* `E_PORTA_NON_TROVATA` — nessuna porta accesa combacia con l'indirizzo, o l'indirizzo non ha una forma valida.

---

### Test

* `db/pgtap/anagrafiche/test-porte-emittente-v1.sql` — dalla porta di un'azienda la veste `CLIENTE` su
  quell'azienda e il fornitore, non quella sull'altra; una veste spenta non entra, e la credenziale di un operatore
  non ha vesti da porta; porta sconosciuta o spenta: `E_PORTA_NON_TROVATA`.
* `db/pgtap/script/test-fn-veste-utilizzabile-v1.sql` — risponde come la regola di utilizzabilità.

---

{% include-markdown "it/dbzero/anagrafiche/_porte-azienda.md" %}

---

{% include-markdown "signature-core.md" %}
