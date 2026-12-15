## 📘 Documentazione Concettuale – Funzione `script.fn_check_importo_in_capienza`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Chi la legge, sulle rate:
>
> * [pagamenti.trgfn_vendite_contabili_righe_guard_rata](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_rata) — il guard della rata, che rifiuta
> * [pagamenti.fn_get_ripensamento_fuori_capienza](/dbzero/pagamenti/funzioni/fn_get_ripensamento_fuori_capienza) — la lettura che annuncia il rifiuto
>
> Chi la legge, sui fondi fattura:
>
> * [vendite.fn_applica_fondi_fattura](/dbzero/vendite/funzioni/fn_applica_fondi_fattura) — se il fondo non ci sta, non lo applica
> * [vendite.vw_fondi_fattura_da_decidere](/dbzero/vendite/views/vw_fondi_fattura_da_decidere) — se il fondo non ci sta, lo mostra
>
> Da dove viene il residuo:
>
> * [pagamenti.fn_get_saldo_rata](/dbzero/pagamenti/funzioni/fn_get_saldo_rata) · [vendite.fn_saldo_sorgente_fondo](/dbzero/vendite/funzioni/fn_saldo_sorgente_fondo)
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — «La coerenza si rifiuta, la capienza si segnala e si forza»

---

### 🎯 Scopo Principale

È la regola della capienza, in un posto solo: un importo ci sta se **riduce** ciò che resta e **non
lo scavalca**. Riceve l'importo e il residuo, e risponde vero o falso.

| Residuo | Importo | Ci sta |
| --- | --- | --- |
| 100 | 60 | sì |
| 100 | 100 | sì, la salda |
| 100 | 120 | no, scavalca |
| 100 | −20 | no, va nel verso opposto |
| −50 (nota di credito) | −50 | sì, la rimborsa |
| 0 | qualunque, diverso da zero | no, non c'è spazio |

Non nomina né fatture né note di credito: guarda il rapporto fra l'importo e ciò che resta. Per
questo confronta il segno e il valore assoluto, e non i due numeri così come sono: su un documento a
credito il residuo è negativo, e un confronto diretto risponderebbe al rovescio.

---

### ⚠️ Se manca un valore decide chi chiama

Con un valore nullo la risposta è nulla, non falsa. I lettori la prendono in due modi:

| Chi | Che cosa fa | Perché |
| --- | --- | --- |
| Il guard della rata | tace | un importo mancante lo rifiuta il vincolo della colonna: chiamarlo «capienza» offrirebbe di forzare un dato che non c'è |
| La lettura del ripensamento, i due lettori dei fondi | «non ci sta» | un fondo senza residuo non si applica, e resta visibile nell'elenco |

La vista dei fondi usa la regola **negata**: senza trattare il nullo, il caso più anomalo sparirebbe
dall'elenco.

---

### ⭐ Perché è una funzione sola

La regola vale per le rate e per i fondi. Scritta due volte, prima o poi darebbe due risposte alla
stessa domanda: un elenco che dichiara inapplicabile un fondo che il giro applica, o una lettura che
promette uno spazio che il guard nega.

Non confronta l'importo col **totale** di un documento: quella è un'altra domanda, e la fanno
[fn_fondo_fattura_proponibile](/dbzero/vendite/funzioni/fn_fondo_fattura_proponibile) e il guard
sull'importo del fondo.

---

### Come legge

È `IMMUTABLE` e `LANGUAGE sql`: riceve due numeri, non legge tabelle, e dentro una vista non costa
niente.

---

### Test

* `db/pgtap/script/test-fn-check-importo-in-capienza-v1.sql` — la regola coi numeri, il valore
  mancante, una sede sola.
* `db/pgtap/pagamenti/test-abbinamento-rata.sql` e `db/pgtap/vendite/test-nc-rata-unica-v1.sql` —
  la regola vista dal guard, su fattura e nota di credito.
* `db/pgtap/pagamenti/test-ripensamento-capienza-v1.sql` — la lettura e il guard rispondono uguale;
  l'importo mancante.
* `db/pgtap/vendite/test-fondi-fattura-governo.sql` — il fondo che non ci sta non si applica, e
  compare nell'elenco.

---

### Note di migrazione

* 2026-12-15 — nasce come sede unica: prende il posto di `fn_check_fondo_fattura_capiente` dello
  schema `vendite` (2026-08-15) e della copia dello stesso giorno in `pagamenti`.

---

{% include-markdown "signature-core.md" %}
