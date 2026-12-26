## 📘 Documentazione Concettuale – Funzione `script.fn_categoria_accesso`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento viste:
>
> * [anagrafiche.vw_accessi_altri](/dbzero/anagrafiche/views/vw_accessi_altri) — la lista «Altri accessi»
> * [anagrafiche.vw_accessi_sistema](/dbzero/anagrafiche/views/vw_accessi_sistema) — la lista «Di sistema»
> * [dbops.vw_credenziali_da_sanare](/dbzero/dbops/views/vw_credenziali_da_sanare) — le credenziali nate prima del guard sulla natura
>
> Approfondimento funzioni:
>
> * [script.fn_categorie_accesso](/dbzero/script/funzioni/fn_categorie_accesso) — la regola, per tutte le credenziali
> * [script.fn_veste_di_sistema](/dbzero/script/funzioni/fn_veste_di_sistema) — quando una veste è di una macchina
> * [anagrafiche.trgfn_identita_digitali_guard_natura_credenziale](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_natura_credenziale) — persona e macchina non stanno sulla stessa credenziale
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — le tre liste degli accessi

---

### 🎯 Scopo Principale

Dice in quale lista dell'area Accessi sta una credenziale: «Operatori», «Altri accessi» o «Di sistema».

---

### ⭐ Le tre liste sono una partizione

Ogni credenziale sta in una lista sola, e nessuna resta fuori: un valore solo per credenziale rende la partizione vera per costruzione. Le liste e il backend chiedono a questa regola invece di avere ciascuno un predicato suo.

| Categoria | Quando |
| --- | --- |
| `SISTEMA` | la credenziale ha almeno una veste di sistema |
| `OPERATORE` | altrimenti, ha almeno una veste OPERATORE |
| `ALTRO` | tutte le altre, comprese le credenziali senza alcuna veste |

Contano anche le vesti spente: una persona disattivata resta nella sua lista, non scivola in un'altra perché si è spenta.

---

### La precedenza fra SISTEMA e OPERATORE

Non sceglie fra due casi del modello: una credenziale che sia insieme persona e macchina il modello non la ammette (una password per tutte le porte, e bloccare la persona fermerebbe il processo), e la rifiuta il guard sulla natura della credenziale. Per una riga nata prima di quel guard vince `SISTEMA`, perché la lista «Di sistema» è in sola lettura; la riga compare fra le credenziali da sanare.

---

### Una credenziale, non una lista

La regola sta in `fn_categorie_accesso`, che la dà per tutte le credenziali; questa risponde per una. Una credenziale che lì non ha riga (senza vesti, o con vesti che chi guarda non vede, o un id che non esiste) qui è `ALTRO`. Una lista che filtra per categoria legge `fn_categorie_accesso`, non questa a ogni riga.

---

### Test

* `db/pgtap/anagrafiche/test-area-accessi-v1.sql`: la partizione, le vesti spente, la precedenza di `SISTEMA`.
* `db/pgtap/anagrafiche/test-accessi-altri-costo-sulla-pagina-v1.sql`: l'accordo con la regola per tutte le credenziali.

---

### Note di migrazione

* 2026-10-02 — nasce con l'area Accessi, per dare alle tre liste una regola sola.

---

{% include-markdown "signature-core.md" %}
