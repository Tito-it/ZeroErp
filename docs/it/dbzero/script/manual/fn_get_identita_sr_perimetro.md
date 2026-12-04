## 📘 Documentazione Concettuale – Funzione `script.fn_get_identita_sr_perimetro(...)`

> **Ultimo aggiornamento**: 4 dicembre 2026
>
> 👀 **Vedi anche**
>
> [fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — «utilizzabile oggi»
> [fn_scope_ef_perimetro](fn_scope_ef_perimetro.md) — la stessa forma, per l'operatore
> [fn_get_identita_ba_perimetro](/dbzero/script/funzioni/fn_get_identita_ba_perimetro) — il perimetro della veste `CLIENTE`, sui conti
> [Linee guida SQL — §10 RLS](/linee-guida-sql#10-row-level-security-rls)

---

### 🎯 Scopo Principale

(nata il 2026-10-21, `20261021-29`)

**Che cosa può vedere chi guarda da fornitore?** La veste `FORNITORE_PORTALE` vede
solo le righe del **proprio** soggetto. Questa funzione restituisce quel soggetto
(`soggetto_ruolo_id` dell'identità), se l'identità è in una delle vesti indicate ed è
utilizzabile oggi. Altrimenti restituisce `NULL`, e la policy non mostra niente.

⚠️ **La veste `CLIENTE` non passa di qui** (dal 2026-12-04, `20261203-28…-34`): la
veste del cliente è per azienda, e il suo perimetro sono i conti del cliente con
l'azienda della veste, non il soggetto. Lo dà
[`fn_get_identita_ba_perimetro`](/dbzero/script/funzioni/fn_get_identita_ba_perimetro),
con la stessa forma (una sottoquery per istruzione) e la stessa convenzione (`NULL`
vuol dire nessuno). Fino ad allora le vesti `CLIENTE_PORTALE` e `SHOP_CUSTOMER`, oggi
ritirate, passavano di qui.

La risposta **non dipende dalla riga**. La policy la chiede una volta per
istruzione, in una sottoquery, e per ogni riga confronta soltanto:

```text
fn_scope_sr_perimetro(
    (SELECT fn_get_identita_sr_perimetro(<identità>, ARRAY['<veste della policy>'])),
    <soggetto della riga>)
```

`script.fn_scope_sr_perimetro` è il confronto: puro, incorporato dal
pianificatore, `false` quando uno dei due manca. Il soggetto della riga lo portano in
colonna le tabelle del fornitore (`acquisti.ddt.mittente_soggetto_ruolo_id`,
`acquisti.ordini.soggetto_ruolo_id`); il risolutore che lo cercava per le righe del
cliente, `fn_resolve_controparte_sr_id`, è ritirato col perimetro sui conti.

⚠️ **Convenzione opposta a quella dell'operatore**: qui `NULL` vuol dire
**nessuno** (una controparte non ha mai «tutto»); nel perimetro dell'operatore
`NULL` vuol dire tutti (il super admin).

⭐ La policy passa **la propria veste**: l'identità deve essere quella della
sessione. Il middleware imposta `app.ruolo_applicativo` e
`app.current_identita_id` dalla stessa riga di `identita_digitali`, quindi in un
contesto coerente le due coincidono; un contesto incoerente non vede niente.

---

### Parametri e risultato

| Parametro | Tipo | Descrizione |
|-----------|------|-------------|
| `p_identita_id` | `anagrafiche.identita_digitali.id%TYPE` | L'identità della sessione. |
| `p_vesti` | `config.ruolo_applicativo[]` | Le vesti ammesse. |

Risultato: `anagrafiche.identita_digitali.soggetto_ruolo_id%TYPE`, oppure `NULL`.

### Chi la usa

* le policy del fornitore su `acquisti.ddt` e `acquisti.ordini`
  (`rls_acquisti_ddt_fornitore_ownership`, `rls_acquisti_ordini_fornitore_ownership`).

Le policy del cliente e `fn_scope_ba_ownership`, che la chiamavano fino al
2026-12-04, sono passate al perimetro sui conti.

Presidio: `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1` (test 1, 3,
4 e 6: forma, piano e debito delle famiglie ancora per riga).

---

{% include-markdown "signature-core.md" %}
