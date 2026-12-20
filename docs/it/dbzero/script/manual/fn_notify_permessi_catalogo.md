## 📘 Documentazione Concettuale – Funzione `script.fn_notify_permessi_catalogo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.trgfn_notify_permessi_catalogo](/dbzero/script/funzioni/trgfn_notify_permessi_catalogo) — i trigger del catalogo dei permessi, che la chiamano
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — la cache dei permessi fra una richiesta e l'altra

---

### 🎯 Scopo Principale

Avvisa il backend che i permessi sono cambiati, perché svuoti la cache dei permessi di tutti gli utenti.

Senza questo avviso, chi cambia il catalogo dei permessi fuori dall'applicazione (l'aggiornamento del seed, una correzione a mano) lascerebbe gli utenti a lavorare coi permessi vecchi fino alla scadenza della cache.

---

### L'avviso parte alla conferma

L'avviso è una notifica PostgreSQL sul canale `permessi_catalogo`, con dentro il nome della tabella cambiata. La raccoglie il processo sempre acceso del backend che ascolta quel canale.

| Che cosa succede alla scrittura | Avviso |
| --- | --- |
| la transazione viene confermata | parte, al momento della conferma |
| la transazione viene annullata | non parte |
| più avvisi uguali nella stessa transazione | uno solo |

---

### 🛠️ La leva manuale

Dopo una correzione fatta a mano su una tabella che **non** avvisa da sé (per esempio l'identità digitale di un operatore, o i suoi override), chi l'ha fatta chiama questa funzione con un nome che dica la provenienza (per esempio «manuale»): la cache di tutti si svuota. Costa un ricalcolo dei permessi per ogni utente, alla sua richiesta successiva.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — il nome della tabella è nullo o vuoto.

---

### Test

`db/pgtap/script/test-notify-permessi-catalogo-v1.sql`: l'avviso alla conferma, nessun avviso all'annullamento, il rifiuto del nome vuoto.

---

### Note di migrazione

* 2026-10-04 — nasce con i trigger del catalogo dei permessi, perché le scritture fuori dall'applicazione svuotino la cache.

---

{% include-markdown "signature-core.md" %}
