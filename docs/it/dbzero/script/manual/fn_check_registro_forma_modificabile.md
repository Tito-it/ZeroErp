## 📘 Documentazione Concettuale – Funzione `script.fn_check_registro_forma_modificabile`

> **Ultimo aggiornamento**: 21 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro di cui si vuole cambiare la forma del numero
> * [vendite.registri_fatturazione_progressivi](/dbzero/vendite/tabelle/registri_fatturazione_progressivi) — i contatori che dicono se ha già numerato
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_registri_fatturazione_guard_forma_numero](/dbzero/vendite/funzioni/trgfn_registri_fatturazione_guard_forma_numero) — il guard, che la chiama e solleva il primo motivo
> * [script.fn_check_registro_disattivabile](/dbzero/script/funzioni/fn_check_registro_disattivabile) — l'altro divieto sullo stesso registro
> * [script.fn_check_registro_serie_ammessa](/dbzero/script/funzioni/fn_check_registro_serie_ammessa) — il divieto sulla serie, che qui non è coperta
> * [script.fn_check_famiglia_documento_struttura_modificabile](/dbzero/script/funzioni/fn_check_famiglia_documento_struttura_modificabile) — lo stesso genere di divieto, un piano più sopra
>
> Guide:
>
> * [Numerazione dei documenti e codici](/guide/numerazione-documenti-e-codici) — registri, forma del numero e contatori

---

### 🎯 Scopo Principale

Dice perché la forma del numero di un registro non si può più cambiare; se si può, risponde con un elenco vuoto.

La forma del numero sono quattro colonne del registro: `prefisso`, `suffisso`, `lunghezza_numero` e `anno_nel_numero`.
La stessa risposta serve alla **maschera del registro**, che tiene quei campi in sola lettura e mostra il motivo, e al
**guard** sulla tabella, che rifiuta il cambio col primo motivo.

Il secondo parametro, facoltativo, porta le **cifre nuove** quando sono l'unica cosa della forma che cambia. Se sono più
di quelle di adesso, la risposta è vuota anche su un registro che ha numerato.

---

### ⭐ Le cifre si possono aumentare

Con prefisso, suffisso e anno invariati, un numero con una cifra in più non può uguagliare uno già consegnato: le due
stringhe hanno lunghezze diverse. Diminuire le cifre resta vietato, perché i numeri lunghi si taglierebbero. È la via
d'uscita di un registro che ha finito le cifre: la numerazione si ferma con `E_NUMERO_DOCUMENTO_CIFRE_ESAURITE`, si
aumentano le cifre e si riparte, coi documenti già numerati che restano come sono.

Chi chiama decide se le cifre sono l'unica cosa che cambia: il guard le passa solo in quel caso.

---

### ⛔ Il difetto che il divieto impedisce

Cambiare la forma non fa ripartire il contatore: lo lascia proseguire. Il documento successivo uscirebbe con una forma
nuova e un numero che continua la serie vecchia, e sullo stesso registro, nello stesso anno, convivrebbero due forme con
numeri consecutivi. Nessun vincolo se ne accorgerebbe, perché la coppia forma e numero non è vincolata da nessuna parte.

È la stessa specie di difetto di una forma che resta identica mentre il contatore riparte da 1, presa dal verso opposto.

---

### ⭐ Il predicato: «ha consegnato un numero», non «ha una riga di contatore»

Chi assegna il numero inserisce la riga di contatore a zero e nella stessa chiamata la porta almeno a uno: una riga
ferma a zero significa che da quel contatore non è mai uscito un numero. Il divieto scatta quindi se esiste un contatore
del registro con un ultimo numero maggiore di zero, acceso o spento: un contatore spento che ha già numerato ha prodotto
documenti con la forma di adesso, e quelli non si disfano.

⚠️ È di proposito diverso dal predicato dello spegnimento del registro (`fn_check_registro_disattivabile`, motivo
`HA_PROGRESSIVI`), che guarda i contatori accesi a prescindere dal numero: là si protegge il contatore in quanto tale,
qui il danno comincia col primo numero consegnato. Sono due divieti imparentati, non lo stesso divieto.

---

### ⛔ La serie non è coperta

La serie entra nella chiave del contatore (registro, anno, serie). Cambiare la serie del registro non fa proseguire un
contatore sotto una forma nuova: apre un contatore nuovo che riparte da 1, sotto una serie che distingue i documenti da
quelli di prima. Dove il documento registra la serie è il modo legittimo di aprirne una nuova; dove non la registra, a
vietarla è `script.fn_check_registro_serie_ammessa`.

⚠️ Il commento della tabella dice che cambiare la serie su un registro vivo «sposta il sezionale»: resta vero, e sulle
famiglie che ammettono la serie resta senza presidio. È una scelta di modello, non un compito di questa check.

---

### ⭐ Il guard la chiama, non la riscrive

Il guard non contiene il predicato: chiama la check e solleva il codice del primo motivo, così il campo spento nella
maschera e il rifiuto non possono divergere. Prima di chiamarla lascia passare l'aggiornamento che nomina le colonne
senza cambiarle, perché il file dei registri caricato a ogni migrazione le riscrive con gli stessi valori.

Il motivo è uno solo, `HA_NUMERATO`, col codice `E_REGISTRO_FORMA_NUMERO_IMMUTABILE`; la reason_key sta sotto
`amministrazione.registri_fatturazione.forma_blocco`. I **valori** sono gli argomenti della frase, il codice del
registro e l'ultimo numero consegnato; il **dettaglio** porta anche quanti contatori hanno numerato.

---

### 🚪 Che cosa dice il messaggio

Le cifre si aumentano sempre. Per una forma diversa, sulla famiglia `FATTURA` si apre un registro nuovo con la forma
voluta, perché il modello ne ammette più di uno per emittente. Sulle altre famiglie no: l'indice unico su famiglia,
emittente e utility ne ammette uno solo, e spegnere quello che c'è è a sua volta bloccato. Il messaggio dice questo,
senza promettere un rimedio che per quelle famiglie non esiste.

---

### Gira coi privilegi di chi chiama, ed è motivato

Legge solo i registri e i loro contatori, e nessuna delle due tabelle ha la RLS. La gemella sullo spegnimento è
`SECURITY DEFINER` perché conta documenti in tabelle che la RLS ce l'hanno.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — identificativo assente o non positivo, oppure registro inesistente: qui si solleva
  invece di rispondere vuoto.
* `E_REGISTRO_FORMA_NUMERO_IMMUTABILE` — non lo solleva: è il codice che porta nel motivo.

---

### Test

* `test-registro-forma-numero-immutabile-v1.sql` — un registro che non ha numerato cambia forma, uno che ha numerato no;
  la check e il rifiuto dicono la stessa cosa; l'aggiornamento a valori invariati passa; la serie resta fuori dal
  divieto; il guard non contiene il predicato; le cifre si aumentano, non si diminuiscono, e non insieme a un cambio di
  prefisso.

---

### Note di migrazione

* 2026-09-01 — nasce col CRUD dei registri: prima la forma del numero non era presidiata da niente, e il rischio era
  nato quando il prefisso aveva cominciato a essere letto dal registro.
* 2026-09-08 — `anno_nel_numero` entra nella forma del numero, presidiata dal guard.
* 2026-12-21 — il secondo parametro, le cifre nuove: l'aumento delle cifre è ammesso anche dopo il primo numero.

---

{% include-markdown "signature-core.md" %}
