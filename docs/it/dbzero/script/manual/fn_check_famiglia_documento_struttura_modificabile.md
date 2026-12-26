## 📘 Documentazione Concettuale – Funzione `script.fn_check_famiglia_documento_struttura_modificabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — la riga di cui si vuole cambiare la struttura
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — i registri che, se esistono, la bloccano
>
> Approfondimento viste:
>
> * [vendite.vw_famiglie_documento_lista](/dbzero/vendite/views/vw_famiglie_documento_lista) — la maschera, che tiene il gruppo di campi in sola lettura e dice perché
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_famiglie_documento_guard_struttura](/dbzero/vendite/funzioni/trgfn_famiglie_documento_guard_struttura) — il guard, che la chiama e solleva il primo motivo
> * [script.fn_check_famiglia_documento_disattivabile](/dbzero/script/funzioni/fn_check_famiglia_documento_disattivabile) — l'altro divieto sulla stessa riga
> * [script.fn_check_registro_forma_modificabile](/dbzero/script/funzioni/fn_check_registro_forma_modificabile) — lo stesso genere di divieto, un piano più sotto
> * [script.fn_check_registro_serie_ammessa](/dbzero/script/funzioni/fn_check_registro_serie_ammessa) — legge la colonna della serie a ogni scrittura su un registro
>
> Guide:
>
> * [Numerazione dei documenti e codici](/guide/numerazione-documenti-e-codici) — famiglie, registri e contatori

---

### 🎯 Scopo Principale

Dice perché non si possono più cambiare le colonne che spiegano come il documento di una famiglia porta numero, cliente
e serie; se si può, risponde con un elenco vuoto.

Le colonne protette sono tre: `colonna_numero`, `colonna_billing_account` e `colonna_serie`. La tabella del documento
non è fra queste: la dichiara la sorgente della famiglia, che ne è l'identità e non si cambia.

La stessa risposta serve alla **maschera della famiglia**, che tiene in sola lettura l'intero gruppo di campi e mostra il
motivo, e al **guard** sulla tabella, che rifiuta il cambio col primo motivo.

---

### ⛔ Non sono colonne descrittive

Non descrivono la famiglia: la fanno funzionare. La colonna del billing account la legge il presidio sul cambio
emittente del cliente; la colonna della serie la legge `script.fn_check_registro_serie_ammessa` a ogni scrittura su un
registro; la colonna del numero la legge la check sullo spegnimento della famiglia.

⭐ Il caso peggiore è la colonna della serie portata a vuoto su una famiglia che ce l'aveva: da quel momento la serie
risulta non ammessa, e i registri che una serie ce l'hanno restano con un contatore che il documento non sa più
distinguere. Il contatore continua a contare, e nessun vincolo se ne accorge.

---

### ⭐ Il predicato: «esiste un registro», non «esiste un numero»

È deliberatamente più largo di quello sulla forma del numero (`fn_check_registro_forma_modificabile`, che chiede se il
registro ha già consegnato un numero): un registro appena nato ha già copiato dentro di sé i default della famiglia,
quindi la divergenza comincia prima del primo documento.

⚠️ E i registri spenti contano: uno spento si riaccende, e si riaccende con la forma che aveva.

---

### ⛔ `codice_interno` non è fra le colonne protette, ed è voluto

Lo presidia il lock automatico delle colonne (`script.trgfn_lock_columns`, con `E_CODICE_NON_MODIFICABILE`). Due presidi
sulla stessa colonna con due messaggi diversi sono la cosa da non fare: quale dei due parli dipenderebbe dall'ordine dei
trigger, un dettaglio che nessuno ha scelto.

---

### ⚠️ Il nome della colonna toccata non sta nella frase

La check non prende la colonna come parametro: la domanda a cui risponde è «si può toccare la struttura?», ed è quella
che serve alla maschera per spegnere tutto il gruppo di campi. Il motivo porta nei **valori** la famiglia e quanti
registri la portano, i due argomenti della frase. Quale colonna sia stata toccata lo sceglie il guard, che indica la
prima davvero cambiata come campo da accendere nel modulo.

Il motivo è uno solo, `HA_REGISTRI`, col codice `E_FAMIGLIA_DOCUMENTO_CHIAVE_IMMUTABILE`; la reason_key sta sotto
`amministrazione.famiglie_documento.struttura_blocco`, e il dettaglio porta la famiglia, il codice interno e il numero di
registri.

---

### Gira coi privilegi di chi chiama, ed è motivato

Legge solo le famiglie e i registri, e nessuna delle due tabelle ha la RLS. Non vale qui la ragione della gemella sullo
spegnimento, che conta documenti in tabelle con la RLS ed è per questo `SECURITY DEFINER`: un privilegio si chiede
quando serve, non per simmetria.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — identificativo assente o non positivo, oppure famiglia inesistente: qui si solleva
  invece di rispondere vuoto.
* `E_FAMIGLIA_DOCUMENTO_CHIAVE_IMMUTABILE` — non lo solleva: è il codice che porta nel motivo.

---

### Test

* `test-famiglie-documento-crud-v1.sql` — la struttura non si cambia su una famiglia con registri e si cambia senza;
  quando cambiano più cose insieme parla questo guard e non quello dei riferimenti; una colonna del billing account
  portata da vuota a un valore conta come cambio.

---

### Note di migrazione

* 2026-09-01 — nasce col CRUD dei registri di numerazione.
* 2026-10-20 — le colonne con schema e nome della tabella del documento sono ritirate: la tabella è quella della
  sorgente, e le colonne protette scendono da cinque a tre.

---

{% include-markdown "signature-core.md" %}
