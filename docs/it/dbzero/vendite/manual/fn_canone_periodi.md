## 📘 Documentazione Concettuale – Funzione `vendite.fn_canone_periodi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.periodicita](/dbzero/config/tabelle/periodicita) — quanti mesi dura un periodo
>
> Approfondimento funzioni:
>
> * [vendite.fn_contratto_canone_pezzi](/dbzero/vendite/funzioni/fn_contratto_canone_pezzi) — cammina i periodi di un contratto col listino e con ciò che è già addebitato
> * [vendite.fn_contratti_addebiti_maturati_con_provenienza](/dbzero/vendite/funzioni/fn_contratti_addebiti_maturati_con_provenienza) — la usa per misurare gli storni
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — il canone, per chi non sviluppa

---

### 🎯 Scopo Principale

Il calendario del canone: date la validità di un contratto, la periodicità, il mese di partenza e la data del giro, dice quali pezzi di periodo sono dovuti e quanto vale ciascuno.

È la sede unica della regola dei periodi. Non conosce contratti, articoli, prezzi o listini: lavora solo sui valori che riceve.

---

### I periodi sono del calendario, non del contratto

I periodi cominciano sempre il giorno 1, e si contano dal **mese di partenza**: con gennaio i trimestri sono gennaio-marzo, aprile-giugno e così via; con febbraio, febbraio-aprile. Un contratto che
comincia a metà di un periodo ne prende solo la parte che gli tocca.

---

### Anticipato o normale: quando un periodo è dovuto

* **Anticipato** (`INIZIO_PERIODO`): appena è cominciato, entro la data del giro.
* **Normale** (`FINE_PERIODO`): appena è finito. L'ultimo giorno del periodo non basta: si addebita dal giorno dopo.

Inizio e fine si intendono già tagliati sulla validità del contratto. I periodi arretrati escono **tutti**, non solo l'ultimo. Chi ne ha già addebitati alcuni indica il giorno da cui ripartire.

---

### Quanto vale un pezzo

Ogni pezzo porta una **frazione** del periodo intero: uno è un periodo pieno. Un mese intero conta uno; un mese a metà conta i giorni coperti sui giorni di quel mese; la somma si divide per i mesi del
periodo.

Per esempio un trimestre che il contratto comincia a metà febbraio di un anno non bisestile vale mezzo febbraio e marzo, cioè metà.

---

### ⭐ Il periodo che scavalca l'anno si spezza

Un periodo a cavallo del 31 dicembre esce in un pezzo per anno, perché ogni anno abbia la sua competenza contabile. I pezzi sommano **esattamente** la frazione del periodo: il resto
dell'arrotondamento va sull'ultimo.

---

### Periodo e mese di competenza sono due cose

Le date del pezzo dicono quale periodo si paga. Il mese di competenza è invece quello **del giro**, uguale per tutti i pezzi: la fattura di quel mese li prende tutti, arretrati compresi.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — manca l'inizio o la data del giro, la fine viene prima dell'inizio, il mese di partenza non è fra 1 e 12, la generazione o la periodicità non esistono. Il contesto nomina quale.
  È un errore di chi chiama: non si corregge da soli un valore incoerente.

---

### Test

* `db/pgtap/vendite/test-canone-periodi-v1.sql` — anticipati e normali, mese di partenza, pezzi dell'anno, frazioni e resto, ripartenza, parametri incoerenti.
* `db/pgtap/vendite/test-push-contratto-canoni-v1.sql` — la regola dentro il giro dei contratti.

---

### Note di migrazione

* 2026-10-29 — nasce col canone a periodi dei contratti (brief-db-contratto-righe-periodiche-in-commessa).

---

{% include-markdown "signature-core.md" %}
