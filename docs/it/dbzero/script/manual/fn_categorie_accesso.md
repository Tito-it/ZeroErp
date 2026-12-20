## 📘 Documentazione Concettuale – Funzione `script.fn_categorie_accesso`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento viste:
>
> * [anagrafiche.vw_accessi_altri](/dbzero/anagrafiche/views/vw_accessi_altri) — la lista che la legge per insieme
> * [anagrafiche.vw_accessi_sistema](/dbzero/anagrafiche/views/vw_accessi_sistema) — la lista «Di sistema», che la legge anche lei
>
> Approfondimento funzioni:
>
> * [script.fn_categoria_accesso](/dbzero/script/funzioni/fn_categoria_accesso) — la stessa risposta per una credenziale sola
> * [script.fn_veste_di_sistema](/dbzero/script/funzioni/fn_veste_di_sistema) — quando una veste è di una macchina
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — le tre liste degli accessi

---

### 🎯 Scopo Principale

Dice la categoria di **tutte** le credenziali in una lettura: `SISTEMA`, `OPERATORE` o `ALTRO`, cioè in quale delle tre
liste dell'area Accessi cade ognuna. È la sede unica della regola: `script.fn_categoria_accesso`, che risponde per una
credenziale, la legge di qui.

---

### Quale delle due usare

| Serve | Si usa |
| --- | --- |
| la categoria di **una** credenziale | `script.fn_categoria_accesso` |
| filtrare una **lista** per categoria | questa, legata alla lista per credenziale |

Chiamare la funzione per id a ogni riga di una lista ricalcola ogni volta le regole di visibilità di chi guarda, e il
costo cresce con le credenziali.

---

### ⚠️ Chi non c'è è `ALTRO`

Una credenziale senza vesti visibili a chi guarda **non ha una riga** qui, e la sua categoria è `ALTRO`. Chi cerca gli «altri accessi» esclude quindi le credenziali che qui hanno una categoria diversa da `ALTRO`; se cercasse solo quelle con categoria `ALTRO` perderebbe le credenziali senza vesti.

---

### ⛔ Niente `SECURITY DEFINER` e niente `SET`

PostgreSQL incorpora la funzione nella query che la chiama: il filtro su una credenziale arriva alla tabella delle
vesti e usa il suo indice. Con `SECURITY DEFINER`, o con una clausola `SET`, non la incorporerebbe più, e ogni
chiamata leggerebbe tutte le vesti.

---

### Test

`db/pgtap/anagrafiche/test-accessi-altri-costo-sulla-pagina-v1.sql` — le categorie, l'accordo con la funzione per id su
ogni credenziale, la sede unica, l'incorporazione.

---

{% include-markdown "signature-core.md" %}
