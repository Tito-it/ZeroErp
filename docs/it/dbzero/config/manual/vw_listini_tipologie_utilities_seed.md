## 📘 Documentazione Concettuale – Vista `config.vw_listini_tipologie_utilities_seed`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> [config.listini_tipologie_utilities](/dbzero/config/manual/listini_tipologie_utilities) — la tabella ·
> [config.fn_imposta_tipo_listino_utility](/dbzero/config/manual/fn_imposta_tipo_listino_utility) — il verbo che la scrive ·
> [dbops.fn_seed_superficie](/dbzero/dbops/manual/fn_seed_superficie) ·
> [dbops.automazione_seed_primo_impianto](/dbzero/dbops/manual/automazione_seed_primo_impianto) ·
> [config.vw_email_template_seed](/dbzero/config/manual/vw_email_template_seed) — la stessa forma, sui template delle mail ·
> [Configurare il sistema senza perdere le modifiche agli aggiornamenti](/guide/configurazione-iniziale-e-aggiornamenti)

### 🎯 Scopo

**Il segno del seed di primo impianto sui tipi di listino ammessi per utility**: una riga per riga della matrice
(`listini_tipologie_utilities_id`), con ciò che la pagina deve sapere di una combinazione proposta dal programma.
Il backend la legge accanto a `config.listini_tipologie_utilities`.

| Colonna | Che cosa |
| --- | --- |
| `listini_tipologie_utilities_id` | l'`id` della riga della matrice |
| `nata_dal_seed` | la combinazione l'ha proposta il programma, non l'azienda |
| `campi_del_software` | sempre vuoto, mai `NULL`: la matrice è un seed **per riga**, senza colonne riservate al programma |

### La regola

* ⭐ **Il giudizio viene da `dbops.fn_seed_superficie`**, la sede comune a tutte le superfici del seed: la vista
  non tiene nessuna regola sua.
* `campi_del_software` vuoto non vuol dire che tutto si modifica: l'utility e il tipo di una riga che c'è sono fermi
  per **lucchetto di colonna** (`E_LISTINO_TIPOLOGIA_UTILITY_IMMUTABILE`), che questa vista non elenca. Li espone
  `dbops.vw_non_editable_fields`.
* Una combinazione nata dal seed e poi spenta dall'azienda resta `nata_dal_seed`: è il programma che smette di
  riscriverla agli aggiornamenti.
* `security_invoker`: chi guarda vede le righe che vede nella tabella.

### Test

* `db/pgtap/config/test-tipi-listino-utility-v1.sql`, asserzioni 7 e 16 — una riga per riga della matrice, e la
  combinazione creata dall'installazione non nata dal seed.

### Note di migrazione

* 2026-12-29 — nasce (`brief-db-be-fe-tipi-di-listino-per-utility`).

---

{% include-markdown "signature-core.md" %}
