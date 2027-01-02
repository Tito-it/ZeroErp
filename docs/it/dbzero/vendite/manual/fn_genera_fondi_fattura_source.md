## 📘 Documentazione Concettuale – Funzione `vendite.fn_genera_fondi_fattura_source`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — le fatture sorgenti
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — gli atti che qui nascono
> * [anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) — le due soglie della banda
>
> Approfondimento viste:
>
> * [vendite.vw_fondi_fattura_da_decidere](/dbzero/vendite/views/vw_fondi_fattura_da_decidere) — l'elenco, che legge la stessa regola
>
> Approfondimento funzioni:
>
> * [vendite.fn_fondo_fattura_proponibile](/dbzero/vendite/funzioni/fn_fondo_fattura_proponibile) — se una fattura merita un fondo, e di quanto
> * [vendite.fn_genera_fondi_fattura_lotto](/dbzero/vendite/funzioni/fn_genera_fondi_fattura_lotto) — il giro sulle chiavi di un lotto
> * [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura) — è lei che **scrive** `minimo`
> * [vendite.fn_applica_fondi_fattura](/dbzero/vendite/funzioni/fn_applica_fondi_fattura) — il passo dopo: il fondo va sulla figlia
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la fattura minima, le soglie e il fondo che la riporta

---

### 🎯 Scopo Principale

Crea gli atti di fondo delle fatture **«di minimo»** di una chiave: quelle il cui importo cade dentro la banda configurata per
azienda e utility, che **non si incassano da sole** e il cui valore passa alla fattura successiva. Restituisce quanti ne ha creati.

---

### ⭐ Che cos'è la «banda», e perché un fondo può essere negativo

Le due soglie (`minimo_soglia_min` e `minimo_soglia_max`) **non sono un minimo e un tetto**: sono i due capi di un intervallo che di
solito **contiene lo zero**. Per esempio, da −500 a +10:

```text
                −500 €              0              +10 €
    ────────────────┼───────────────┼───────────────┼──────────────
     RIMBORSO       │      F O N D O   F A T T U R A     │  PAGAMENTO
     (credito       │  a credito  ·  a debito            │  ordinario
      troppo grande)│  si riporta sulla fattura dopo     │  del cliente
```

| Totale della fattura | Esito |
| --- | --- |
| **sopra il massimo** | pagamento ordinario del cliente: nessun fondo |
| fra il massimo e **zero** | troppo piccola per essere incassata da sola: **fondo a debito** |
| fra zero e **il minimo** | credito troppo piccolo per un rimborso: **fondo a credito** |
| **sotto il minimo** | credito da **rimborsare**, che si governa nei pagamenti |

⚠️ **Un fondo di importo negativo è quindi normale, non un difetto.** Un filtro «solo importi positivi» spegnerebbe metà del
meccanismo, e lo farebbe in silenzio: il fondo continuerebbe a funzionare nell'altro verso.

Il flag `minimo` non lo imposta questa funzione: lo riscrive il ricalcolo dei totali, ogni volta, confrontando il totale a pagare con le
due soglie. Qui si legge soltanto.

---

### ⛔ Crea soltanto: un atto non si aggiorna

Il fondo di una fattura definitiva è un **atto**: si scrive una volta, con l'importo letto in quel momento, e non si ricalcola. Un secondo giro
sulla stessa chiave non tocca gli atti che trova.

Nessun automatismo di questa funzione annulla un fondo: che la sorgente lo regga ancora si verifica **quando si applica**, dove il denaro
si muove davvero.

L'atto nasce `DISPONIBILE` e di origine `AUTOMATICA`.

---

### ⭐ La regola non è scritta qui: si chiede

Che cosa serve per meritare un fondo (sorgente definitiva, dentro la banda, utility presente, atto unico, importo che corrisponde al documento) sta
in [vendite.fn_fondo_fattura_proponibile](/dbzero/vendite/funzioni/fn_fondo_fattura_proponibile). Questa funzione inserisce la sua risposta.

La stessa risposta la mostra l'elenco dei fondi da decidere: due copie della regola si vedrebbero come un elenco che propone ciò che il giro non
crea.

⛔ **Qui non c'è un filtro in più sul minimo**, benché costerebbe poco: sarebbe un pezzo di regola in un secondo posto, e il giorno in cui la regola
cambiasse continuerebbe a tagliare in silenzio. Lo scope riduce già i candidati. Nella vista invece quel filtro c'è, perché lì uno scope non
esiste.

---

### I cinque filtri di scope dicono quali fatture guardare

Billing account, **utility**, tipo di documento, emittente e valuta. Una fattura senza utility non si raggiunge da nessuna chiamata: è un dato
incompleto, e un'attribuzione non si indovina. Non sparisce nel nulla: l'elenco la mostra col motivo `UTILITY_NON_ATTRIBUIBILE`.

⭐ L'utility è nel filtro e non solo in ciò che si scrive. Altrimenti, su un billing account con due utility, l'attribuzione del fondo
dipenderebbe dall'ordine dei giri.

La chiave completa fra sorgente e figlia si confronta più avanti, in
[vendite.fn_applica_fondi_fattura](/dbzero/vendite/funzioni/fn_applica_fondi_fattura), che ha entrambe le fatture.

---

### Chi la può eseguire

Gira coi diritti di chi la chiama e **non chiede un permesso suo**: la row security limita fatture e atti al suo perimetro. È un passo del
giro di fatturazione.

---

### ⚠️ Che cosa oggi non copre

* **Accetta qualunque tipo di fondo, ma il resto della catena ne conosce uno**, `F_F_ADD_ACC`: gli atti di un altro tipo non li seguono il sync contabile,
  il reset e l'elenco dei fondi da decidere (FO-3).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — uno dei sei parametri manca o non è positivo.
* Dai guard della tabella, se un atto non rispetta le sue regole.

---

### Test

* `db/pgtap/vendite/test-fondi-fattura-governo.sql` — solo la sorgente definitiva genera un fondo, e un fondo esistente non si riallinea.
* `db/pgtap/vendite/test-fondi-fattura.sql` — il ciclo intero, dalla generazione al reset.
* `db/pgtap/rls/test-rls-fondi-fattura-source-functional.sql` — la scrittura degli atti sotto la row security.

---

### Note di migrazione

* 2026-08-15 — prima la generazione riallineava a ogni giro l'importo dei fondi non assegnati, anche di fatture già stampate, annullava quelli a saldo zero,
  e non guardava né lo stato della sorgente né la sua utility (brief-db-fondo-fattura-ricalcolo-e-governo).

---

{% include-markdown "signature-core.md" %}
