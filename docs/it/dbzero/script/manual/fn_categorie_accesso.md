## 📘 Documentazione Concettuale – Funzione `script.fn_categorie_accesso()`

> **Ultimo aggiornamento**: 11 dicembre 2026
>
> 👀 **Vedi anche**
>
> * [script.fn_categoria_accesso](/dbzero/script/funzioni/fn_categoria_accesso) — la stessa risposta per una credenziale sola
> * [script.fn_veste_di_sistema](/dbzero/script/funzioni/fn_veste_di_sistema) — quando una veste è di una macchina
> * [anagrafiche.vw_accessi_altri](/dbzero/anagrafiche/views/vw_accessi_altri) — la lista che la legge per insieme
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
| la categoria di **una** credenziale | `script.fn_categoria_accesso(id)` |
| filtrare una **lista** per categoria | questa, con un join o un `EXISTS` |

Chiamare la funzione per id a ogni riga di una lista ricalcola ogni volta le regole di visibilità di chi guarda, e il
costo cresce con le credenziali.

---

### ⚠️ Chi non c'è è `ALTRO`

Una credenziale senza vesti visibili a chi guarda **non ha una riga** qui. La sua categoria è `ALTRO`. Chi cerca gli
«altri accessi» esclude quindi le altre due categorie; se cercasse `categoria = 'ALTRO'` perderebbe le credenziali
senza vesti.

```sql
WHERE NOT EXISTS (SELECT 1
                    FROM script.fn_categorie_accesso() k
                   WHERE k.auth_user_id = c.auth_user_id
                     AND k.categoria <> 'ALTRO')
```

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
