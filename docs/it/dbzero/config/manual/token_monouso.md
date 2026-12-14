## Documentazione Concettuale -- Tabella `config.token_monouso`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> Vedi anche
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — l'invito, il reset della password, i token monouso
> * [Framework di automazione DB §4.5](/guide/automazione-db) — la scadenza delle righe (CLEANUP)
> * [anagrafiche.iscrizioni](/dbzero/anagrafiche/tabelle/iscrizioni) — la domanda d'iscrizione, che ha il suo token di conferma
> * [config.tipi_token_monouso](/dbzero/config/tabelle/tipi_token_monouso) — l'elenco dei tipi

---

### 🎯 Scopo Principale

La tabella `config.token_monouso` è la **sede unica dei token monouso**: un link sicuro, con una scadenza,
che vale una volta sola. La usano l'invito di una veste, il reset della password e la conferma di una
domanda d'iscrizione.

---

### Sicurezza: solo l'hash

Il token in chiaro **non si salva e non passa per il database**. Lo genera il backend (32 byte casuali,
64 caratteri esadecimali), ne calcola l'hash SHA-256 e manda il token in chiaro per email. Il database
riceve e confronta solo l'hash (`token_hash`, unico). Un accesso al database (backup, dump) non espone
token validi.

---

### Di chi è un token

Un token è di **una credenziale** (`auth_user_id`) **oppure** di **una domanda d'iscrizione**
(`iscrizione_id`), mai di tutte e due: chi si iscrive non ha ancora una credenziale. Lo dice il
vincolo `chk_token_monouso_di_chi`.

Il token dell'invito porta anche **la veste** che il link accende (`identita_id`). Una chiave esterna
composita la vuole della credenziale del token.

Un token cade con chi lo possiede: con la credenziale, con la veste, con la domanda.

La veste sta solo nella colonna. `meta` porta i dati che non sono chiavi: chi ha invitato, chi ha
chiesto il reset.

---

### Chi scrive e chi legge

Un link si emette, si legge e si usa **solo dai verbi**. Il backend genera il token e passa l'hash.

⛔ L'applicazione non ha **nessun privilegio** sulla tabella, nemmeno la lettura: un token scritto a mano vale
una password o una veste. I verbi girano come proprietario. Per questo la tabella non ha la row level
security, pur avendo due chiavi esterne verso tabelle protette: non c'è un lettore a cui filtrare. Chi le
desse un privilegio la farebbe ricomparire in
[dbops.vw_rls_perimetro_scoperto](/dbzero/dbops/views/vw_rls_perimetro_scoperto).

| Flusso | Emettere | Chiedere se vale, senza consumarlo | Usare il link |
| --- | --- | --- | --- |
| Invito di una veste | [fn_emetti_invito_veste](/dbzero/anagrafiche/funzioni/fn_emetti_invito_veste) | [fn_invito_del_token](/dbzero/anagrafiche/funzioni/fn_invito_del_token) | [fn_accetta_invito_veste](/dbzero/anagrafiche/funzioni/fn_accetta_invito_veste) |
| Reset della password | [fn_emetti_reset_password](/dbzero/anagrafiche/funzioni/fn_emetti_reset_password) | [fn_reset_del_token](/dbzero/anagrafiche/funzioni/fn_reset_del_token) | [fn_conferma_reset_password](/dbzero/anagrafiche/funzioni/fn_conferma_reset_password) |
| Domanda d'iscrizione | [fn_registra_iscrizione](/dbzero/anagrafiche/funzioni/fn_registra_iscrizione) | [fn_iscrizione_del_token](/dbzero/anagrafiche/funzioni/fn_iscrizione_del_token) | [fn_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_conferma_iscrizione) |

Tre verbi leggono il token nello stesso modo, con
[config.fn_leggi_token](/dbzero/config/funzioni/fn_leggi_token): non usato, non scaduto, di uno dei tipi
ammessi. Lo stato dell'accesso legge invece solo le due date dell'invito pendente, con
[config.fn_invito_pendente_della_veste](/dbzero/config/funzioni/fn_invito_pendente_della_veste).

---

### Il consumo

Un token si consuma in un punto solo,
[config.fn_consuma_token](/dbzero/config/funzioni/fn_consuma_token): per hash e tipi ammessi, il token
non usato e non scaduto si segna usato in un'istruzione sola. Se due richieste lo consumano insieme,
una sola vince. Il token che non vale (scaduto, usato, inesistente, di un altro tipo) dà la stessa
risposta, `E_TOKEN`, senza dire quale dei casi.

L'app non la esegue: la chiamano i verbi, che fanno anche ciò che il token promette.
[anagrafiche.fn_accetta_invito_veste](/dbzero/anagrafiche/funzioni/fn_accetta_invito_veste) consuma il
token dell'invito e accende la sua veste;
[anagrafiche.fn_conferma_reset_password](/dbzero/anagrafiche/funzioni/fn_conferma_reset_password) consuma
quello del reset e scrive la password; la conferma della domanda d'iscrizione crea l'accesso. Se il gesto
viene rifiutato, si annulla anche il consumo.

⭐ **L'ordine dei lucchetti.** Prima chi possiede il token (la veste o la credenziale), poi il token. È lo
stesso per chi usa il link, per chi revoca e per chi emette un link nuovo: così due gesti insieme si
mettono in fila invece di bloccarsi a vicenda.

---

### Ciclo di vita

```text
Creazione  → il token vale (utilizzato = false), cleanup_at = scadenza + 30 giorni
  → consumato o invalidato → utilizzato = true, utilizzato_at (e ip_utilizzo se consumato)
  → scaduto                → non vale più
  → cleanup_at passato     → il purge delle automazioni cancella la riga
```

La scadenza della riga la scrive un trigger alla nascita, dalla regola `CLEANUP_AT` della tabella (30
giorni dalla scadenza del token). Un token usato si conserva fino a 30 giorni dopo la sua scadenza.

---

### Tipi

| tipo                        | Di chi        | Uso                                             |
| --------------------------- | ------------- | ----------------------------------------------- |
| `INVITO_OPERATORE`          | credenziale   | invito dell'operatore, primo accesso            |
| `INVITO_PORTALE`            | credenziale   | invito di una veste del portale, primo accesso  |
| `ATTIVAZIONE_*_CROSS`       | credenziale   | invito di una veste a chi ha già una password   |
| `RESET_PASSWORD`            | credenziale   | reset della password dimenticata                |
| `ISCRIZIONE`                | domanda       | la conferma dell'email di chi si iscrive        |

Il tipo è una riga di [config.tipi_token_monouso](/dbzero/config/tabelle/tipi_token_monouso), che dice se il token
è un invito e se il reset lo spegne; un tipo che l'elenco non ha si rifiuta con `E_PADRE_INESISTENTE`. Lo sceglie
chi scrive il token, e chi lo consuma dice quali tipi accetta.

---

### Invalidazione

Un link nuovo spegne quelli di prima: li segna usati senza consumarli
([config.fn_spegni_token_pendenti](/dbzero/config/funzioni/fn_spegni_token_pendenti)).

* Un invito nuovo spegne gli inviti pendenti **di quella veste**. Quelli di un'altra veste della stessa
  persona restano.
* Un reset nuovo spegne i token pendenti della credenziale dei tipi che il reset spegne (`spento_dal_reset`
  dell'elenco dei tipi): fra quelli del seed, i reset di prima. Non i suoi inviti.
* La revoca di una veste spegne i suoi inviti.

Un link di reset vale finché la credenziale è accesa. Una credenziale spenta non ne riceve, e se si spegne
dopo l'invio il link risponde `E_TOKEN`.
