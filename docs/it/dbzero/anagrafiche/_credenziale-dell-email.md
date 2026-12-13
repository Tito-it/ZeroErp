### 🧩 La credenziale dell'email

> **Ultimo aggiornamento**: 12 dicembre 2026

Una **credenziale** è la riga di `django.auth_user`: lo username e la password con cui una persona, o un processo,
si autentica. È una sola per tutte le porte: le vesti dicono da quali porte entra. Quando una veste nasce per
un'email, la credenziale di quell'email si **trova o si crea** in un posto solo, e chi la riusa lo fa con due
regole: il consenso e la stessa persona.

#### ⭐ Una persona, una credenziale

L'email della credenziale è unica, senza distinguere maiuscole, minuscole e spazi ai lati; la lettura per email
è una sola, `script.fn_get_auth_user_id_for_email`. Creare una veste su un'email che ha già una credenziale
**riusa quella**: la persona che è già cliente e diventa operatore entra con la stessa password da due porte.

La credenziale la trova o la crea la **madre** `anagrafiche.fn_applica_credenziale_dell_email`:

* prende un lucchetto sull'email normalizzata, la stessa chiave dell'indice unico. Due nascite insieme sulla
  stessa email non arrivano all'indice: la seconda aspetta, e trova la credenziale della prima;
* se la credenziale c'è, la blocca e la rende così com'è, con l'indicazione che è riusata: password, username e
  nome restano i suoi, e ciò che chi chiama aveva passato per una credenziale nuova si ignora;
* se non c'è, la crea (`anagrafiche.fn_crea_auth_user`). Lo username, se non arriva, è quello di default
  (`script.fn_username_di_default`, l'email in minuscolo, o un nome derivato se è troppo lunga o già presa); la
  password, se non arriva, è **inutilizzabile** (`script.fn_password_inutilizzabile`): la persona la sceglie dal
  link dell'invito, e nessuno gliela comunica.

Un'email vuota non ha credenziale: `E_ADMIN_VALIDAZIONE`. La madre non chiede il consenso e non giudica la
persona: lo fanno i due guard qui sotto, che chi la chiama invoca. È interna: la chiamano la creazione
dell'operatore, l'invito di una veste e la conferma di una domanda d'iscrizione, e l'applicazione non la esegue.

#### Il riuso vuole il consenso

Il riuso non avviene in silenzio. La prima volta il database ferma la creazione con
`E_CREDENZIALE_DA_CONFERMARE`, campo `email`, e mette nel contesto lo username e le vesti della credenziale
trovata; chi crea vede quella credenziale, conferma, e ripete la creazione **dichiarando l'id** della
credenziale confermata. Lo controlla `anagrafiche.fn_guard_riuso_credenziale_confermato`: la dichiarazione deve
essere la credenziale trovata, oppure vuota se l'email è nuova.

Un id e non un sì: se nel frattempo la credenziale è cambiata, o è sparita, o l'email non ne ha più una, la
dichiarazione non torna e la creazione si ferma di nuovo, prima che il riuso diventi definitivo. Username e vesti
del rifiuto li legge `script.fn_get_credenziale_per_email`, la stessa lettura del dialogo di conferma del backend:
il rifiuto e il dialogo mostrano la stessa cosa.

#### ⛔ Mai la credenziale di un'altra persona

Il consenso non basta quando la credenziale è di **un'altra persona**: vuol dire che l'email è sbagliata, e il
riuso farebbe entrare una persona con la password di un'altra. Lo rifiuta
`anagrafiche.fn_guard_credenziale_stessa_persona` con `E_CREDENZIALE_ALTRA_PERSONA`, campo `email`, anche col
consenso, e prima di chiederlo. La regola sta in `anagrafiche.fn_credenziale_di_altra_persona`: la credenziale
ha una veste su una persona fisica diversa dalla persona indicata?

* La persona indicata è il **soggetto**, se c'è già; altrimenti il suo **codice fiscale** (l'operatore che nasce
  insieme al suo soggetto, la domanda d'iscrizione).
* Sullo stesso soggetto è la stessa persona.
* Su un altro soggetto decide il codice fiscale, quando ce l'hanno tutti e due: il privato e la sua ditta
  individuale hanno lo stesso codice e sono la stessa persona. Quando un codice manca, due soggetti diversi
  sono due persone.
* Contano le vesti su persone fisiche, accese o spente. Una credenziale che ha vesti solo su società non è mai
  «di un'altra persona».
* Se il soggetto indicato non è una persona fisica (il referente di una società), la risposta è no: non si sa
  dire chi sia la persona, e decide il consenso.

#### Chi usa le regole

| Chi | Madre | Consenso | Stessa persona |
| --- | --- | --- | --- |
| La creazione dell'operatore | sì | sì | sì, sul soggetto o sul codice fiscale del soggetto che nasce |
| L'invito di una veste (`anagrafiche.fn_invita_veste`) | sì | sì | sì, sul soggetto del ruolo invitato |
| La conferma di una domanda d'iscrizione | sì | no: ha la sua decisione | la regola senza il guard, col codice fiscale della domanda quando il soggetto non c'è: l'altra persona non è un rifiuto, la domanda passa all'operatore |
