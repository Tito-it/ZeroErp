## 📘 Documentazione Concettuale – Funzione `script.fn_check_fatture_recuperabili`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.tipi_legami_fattura](/dbzero/vendite/tabelle/tipi_legami_fattura) — il vocabolario: chi disfa ogni tipo di legame
>
> Approfondimento funzioni:
>
> * [vendite.fn_recupero_fatture_insieme](/dbzero/vendite/funzioni/fn_recupero_fatture_insieme) — compone il gruppo e la chiama
> * [vendite.fn_fattura_partita_sdi](/dbzero/vendite/funzioni/fn_fattura_partita_sdi) — la regola «partita per lo SDI»
> * [script.fn_motivo_fatture_legami_fermano](/dbzero/script/funzioni/fn_motivo_fatture_legami_fermano) — il motivo dei legami
> * [script.fn_check_fatture_recupero_avvisi](/dbzero/script/funzioni/fn_check_fatture_recupero_avvisi) — ciò che avvisa e non ferma
> * [script.fn_check_fatture_legami_fermano_pulizia](/dbzero/script/funzioni/fn_check_fatture_legami_fermano_pulizia) — la check sorella, per i verbi d'uscita ordinari
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione)

---

### 🎯 Scopo Principale

Dice che cosa impedisce di recuperare un gruppo di fatture, cioè di togliere loro il numero e riportarle in bozza
col loro lotto. Risponde con un elenco vuoto se niente ferma, altrimenti con i motivi in ordine.

Il gruppo è quello delle fatture che si libererebbero insieme. La funzione non lo compone: lo riceve. Non guarda
numeri, contatori e lotti.

---

### I cinque motivi, in quest'ordine

1. **Fattura non trovata** (`E_FATTURA_NON_TROVATA`). Una fattura del gruppo non esiste, oppure chi chiede non la
   vede. Le due cose rispondono uguale, di proposito.
2. **Partita per lo SDI** (`E_RECUPERO_FATTURA_PARTITA_SDI`). Il numero è noto fuori dall'azienda e non si riusa.
3. **Fuori dal ciclo del lotto** (`E_RECUPERO_FATTURA_FUORI_DAL_LOTTO`). La fattura è in uno stato che il lotto non
   governa più, per esempio registrata in contabilità: il lotto non la può riportare in bozza.
4. **Fondo già in contabilità** (`E_RECUPERO_FONDO_CONTABILIZZATO`). La fattura riceve un fondo da un'altra, e quel
   passaggio è già scritto in contabilità.
5. **Legami che fermano** (`E_FATTURE_LEGAMI_FERMANO`). La fattura ha un legame che il recupero non scioglie: un
   incasso, una riga di distinta, un riporto, una nota di credito o un fondo verso una fattura fuori dal gruppo.

---

### ⭐ Chi ferma lo dice il vocabolario

Per il quinto motivo la check non ha un elenco suo. Legge i legami delle fatture e tiene quelli che il vocabolario dà
per «ferma il recupero», senza escluderne nessuno a mano.

La regola è diversa da quella della pulizia ordinaria. Il numero, il PDF, il tentativo SDI ancora da inviare e il
consumo di plafond fermano un verbo ordinario, ma non il recupero: è proprio la procedura di recupero a disfarli.

Un legame con una fattura che sta nello stesso gruppo non ferma: le due si liberano insieme.

---

### Codici errore

* Non ne solleva: i codici sono quelli dei suoi motivi, e li solleva chi la chiama, col primo.

---

### Test

* `vendite/test-recupero-fatture-domanda-v1.sql` — la fattura che non esiste, quella registrata, l'incasso, il
  tentativo SDI da inviare e quello inviato.

⚠️ Il quarto motivo non ha ancora un caso costruito: manca la fixture di un fondo passato in contabilità.

---

### Note di migrazione

* 2026-12-23 — nasce, con la domanda della procedura di recupero dei numeri.

---

{% include-markdown "signature-core.md" %}
