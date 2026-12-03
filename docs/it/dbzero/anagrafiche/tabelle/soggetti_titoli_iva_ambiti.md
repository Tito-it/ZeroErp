{% include-markdown "it/dbzero/anagrafiche/manual/soggetti_titoli_iva_ambiti.md" %}
# 📚 Tabella `soggetti_titoli_iva_ambiti`

> 📝 **Descrizione**
>
> Per che cosa vale un titolo IVA ristretto: una riga per oggetto coperto, su tre livelli, articolo (catalogo.articoli), gruppo voce (vendite.articoli_gruppi) e tipologia voce (vendite.articoli_tipologie), le classificazioni che catalogo.articoli porta gia'. Senza l'ambito un'agevolazione che vale su certe merci si applicherebbe a tutto il documento. livello e' dichiarato, non dedotto dalla colonna piena: un CHECK a tre rami (chk_soggetti_titoli_iva_ambiti_livello) lega il livello alla sua colonna e vuole vuote le altre due, e la UNIQUE e' NULLS NOT DISTINCT (uq_soggetti_titoli_iva_ambiti_oggetto). Nessuna colonna attivo: l'ambito e' la definizione del titolo, e una riga si aggiunge o si toglie; un titolo con righe di ambito non si spegne (lo ferma il trigger delle figlie su anagrafiche.soggetti_titoli_iva). Righe di ambito su un titolo che vale per TUTTO, e due titoli che si pareggiano sullo stesso oggetto, le rifiuta anagrafiche.fn_check_titolo_iva_ambito. ON DELETE CASCADE dal titolo: una clausola senza il suo titolo non significa niente. Il livello e' anche la specificita' con cui il risolutore arbitra due titoli sulla stessa riga: articolo, poi categoria di merce, poi tutto.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| titolo_iva_id | bigint | NO |  |
| livello | character varying(16) | NO |  |
| articolo_id | uuid | YES |  |
| gruppo_voce_id | bigint | YES |  |
| tipo_voce_id | bigint | YES |  |
| note | character varying(255) | YES |  |
| meta | jsonb | NO | '{}'::jsonb |
| tx_id | uuid | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_soggetti_titoli_iva_ambiti_livello |  |
| FOREIGN KEY | fk_soggetti_titoli_iva_ambiti_articolo | articolo_id |
| FOREIGN KEY | fk_soggetti_titoli_iva_ambiti_gruppo | gruppo_voce_id |
| FOREIGN KEY | fk_soggetti_titoli_iva_ambiti_tipo_voce | tipo_voce_id |
| FOREIGN KEY | fk_soggetti_titoli_iva_ambiti_titolo | titolo_iva_id |
| PRIMARY KEY | pk_soggetti_titoli_iva_ambiti | id |
| UNIQUE | uq_soggetti_titoli_iva_ambiti_oggetto | titolo_iva_id, livello, articolo_id, gruppo_voce_id, tipo_voce_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_soggetti_titoli_iva_ambiti | `CREATE UNIQUE INDEX pk_soggetti_titoli_iva_ambiti ON anagrafiche.soggetti_titoli_iva_ambiti USING btree (id)` |
| uq_soggetti_titoli_iva_ambiti_oggetto | `CREATE UNIQUE INDEX uq_soggetti_titoli_iva_ambiti_oggetto ON anagrafiche.soggetti_titoli_iva_ambiti USING btree (titolo_iva_id, livello, articolo_id, gruppo_voce_id, tipo_voce_id) NULLS NOT DISTINCT` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_soggetti_titoli_iva_ambiti_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_soggetti_titoli_iva_ambiti_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_soggetti_titoli_iva_ambiti_a10_articoli_gruppi_requi_a02454 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('vendite', 'articoli_gruppi', 'attivo', 'gruppo_voce_id', 'id')` |
| trg_soggetti_titoli_iva_ambiti_a10_articoli_gruppi_requi_a02454 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('vendite', 'articoli_gruppi', 'attivo', 'gruppo_voce_id', 'id')` |
| trg_soggetti_titoli_iva_ambiti_a10_articoli_require_atti_b48ce2 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('catalogo', 'articoli', 'attivo', 'articolo_id', 'id')` |
| trg_soggetti_titoli_iva_ambiti_a10_articoli_require_atti_b48ce2 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('catalogo', 'articoli', 'attivo', 'articolo_id', 'id')` |
| trg_soggetti_titoli_iva_ambiti_a10_articoli_tipologie_re_30578a | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('vendite', 'articoli_tipologie', 'attivo', 'tipo_voce_id', 'id')` |
| trg_soggetti_titoli_iva_ambiti_a10_articoli_tipologie_re_30578a | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('vendite', 'articoli_tipologie', 'attivo', 'tipo_voce_id', 'id')` |
| trg_soggetti_titoli_iva_ambiti_a10_soggetti_titoli_iva_r_ead690 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'soggetti_titoli_iva', 'attivo', 'titolo_iva_id', 'id')` |
| trg_soggetti_titoli_iva_ambiti_a10_soggetti_titoli_iva_r_ead690 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'soggetti_titoli_iva', 'attivo', 'titolo_iva_id', 'id')` |
| trg_soggetti_titoli_iva_ambiti_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_soggetti_titoli_iva_ambiti_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_soggetti_titoli_iva_ambiti_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_soggetti_titoli_iva_ambiti_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_soggetti_titoli_iva_ambiti_z90_guard_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_soggetti_titoli_iva_ambiti_guard()` |
| trg_soggetti_titoli_iva_ambiti_z90_guard_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_soggetti_titoli_iva_ambiti_guard()` |
| trg_soggetti_titoli_iva_ambiti_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('soggetti_titoli_iva_ambiti_id')` |
| trg_soggetti_titoli_iva_ambiti_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('soggetti_titoli_iva_ambiti_id')` |

---
{% include-markdown "signature-core.md" %}
