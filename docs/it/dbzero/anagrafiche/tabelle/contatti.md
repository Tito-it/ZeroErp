{% include-markdown "it/dbzero/anagrafiche/manual/contatti.md" %}
# 📚 Tabella `contatti`

> 📝 **Descrizione**
>
> I contatti di un soggetto (nominativo, email, telefono, cellulare, PEC) in uno di tre contesti: il soggetto, un suo ruolo (soggetto_ruolo_id), un'istanza di quel ruolo (istanza_utility_id, col ruolo: chk_contatti_istanza_con_ruolo). Ruolo e istanza sono del soggetto del contatto. Uno per tipo di contatto in ogni contesto (uq_contatti_soggetto_tipo, uq_contatti_ruolo_tipo_no_istanza, uq_contatti_ruolo_istanza_tipo), e un predefinito per contesto (is_default, uq_contatti_predefinito_contesto). Un soggetto ha sempre almeno un contatto. Si scrive con anagrafiche.fn_crea_contatto.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| tipo_contatto_id | integer | NO |  |
| soggetto_id | uuid | NO |  |
| soggetto_ruolo_id | bigint | YES |  |
| nominativo | character varying(100) | NO |  |
| email | character varying(254) | YES |  |
| telefono | character varying(20) | YES |  |
| cellulare | character varying(20) | YES |  |
| pec | character varying(100) | YES |  |
| note | text | YES |  |
| user_insert | text | NO | CURRENT_USER |
| user_update | text | NO | CURRENT_USER |
| is_default | boolean | NO | false |
| data_insert | timestamp with time zone | NO | now() |
| data_update | timestamp with time zone | NO | now() |
| titolo_cortesia_id | integer | YES |  |
| default_context | character varying(20) | YES |  |
| tx_id | uuid | YES |  |
| unita_organizzativa_id | integer | YES |  |
| istanza_utility_id | bigint | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_contatti_istanza_con_ruolo |  |
| FOREIGN KEY | fk_contatti_istanze_utilities | istanza_utility_id |
| FOREIGN KEY | fk_contatti_unita_organizzative_config | unita_organizzativa_id |
| FOREIGN KEY | fk_soggetti_anagrafiche | soggetto_id |
| FOREIGN KEY | fk_soggetti_ruoli_anagrafiche | soggetto_ruolo_id |
| FOREIGN KEY | fk_tipi_contatti_config | tipo_contatto_id |
| FOREIGN KEY | fk_titoli_cortesia_config | titolo_cortesia_id |
| PRIMARY KEY | pk_contatti | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_anagrafiche_contatti_soggetto_id | `CREATE INDEX ix_anagrafiche_contatti_soggetto_id ON anagrafiche.contatti USING btree (soggetto_id)` |
| ix_anagrafiche_contatti_soggetto_ruolo_id | `CREATE INDEX ix_anagrafiche_contatti_soggetto_ruolo_id ON anagrafiche.contatti USING btree (soggetto_ruolo_id)` |
| ix_anagrafiche_contatti_tipo_contatto_id | `CREATE INDEX ix_anagrafiche_contatti_tipo_contatto_id ON anagrafiche.contatti USING btree (tipo_contatto_id)` |
| ix_anagrafiche_contatti_titolo_cortesia_id | `CREATE INDEX ix_anagrafiche_contatti_titolo_cortesia_id ON anagrafiche.contatti USING btree (titolo_cortesia_id)` |
| ix_anagrafiche_contatti_unita_organizzativa_id | `CREATE INDEX ix_anagrafiche_contatti_unita_organizzativa_id ON anagrafiche.contatti USING btree (unita_organizzativa_id)` |
| ix_contatti_istanza_utility_id | `CREATE INDEX ix_contatti_istanza_utility_id ON anagrafiche.contatti USING btree (istanza_utility_id)` |
| pk_contatti | `CREATE UNIQUE INDEX pk_contatti ON anagrafiche.contatti USING btree (id)` |
| uq_contatti_predefinito_contesto | `CREATE UNIQUE INDEX uq_contatti_predefinito_contesto ON anagrafiche.contatti USING btree (soggetto_id, soggetto_ruolo_id, istanza_utility_id) NULLS NOT DISTINCT WHERE is_default` |
| uq_contatti_ruolo_istanza_tipo | `CREATE UNIQUE INDEX uq_contatti_ruolo_istanza_tipo ON anagrafiche.contatti USING btree (soggetto_id, soggetto_ruolo_id, istanza_utility_id, tipo_contatto_id) WHERE ((soggetto_ruolo_id IS NOT NULL) AND (istanza_utility_id IS NOT NULL))` |
| uq_contatti_ruolo_tipo_no_istanza | `CREATE UNIQUE INDEX uq_contatti_ruolo_tipo_no_istanza ON anagrafiche.contatti USING btree (soggetto_id, soggetto_ruolo_id, tipo_contatto_id) WHERE ((soggetto_ruolo_id IS NOT NULL) AND (istanza_utility_id IS NULL))` |
| uq_contatti_soggetto_tipo | `CREATE UNIQUE INDEX uq_contatti_soggetto_tipo ON anagrafiche.contatti USING btree (soggetto_id, tipo_contatto_id) WHERE ((soggetto_ruolo_id IS NULL) AND (istanza_utility_id IS NULL))` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_contatti_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_contatti_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_contatti_a10_guard_contesto_soggetto_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_contatti_guard_contesto_soggetto()` |
| trg_contatti_a10_guard_contesto_soggetto_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_contatti_guard_contesto_soggetto()` |
| trg_contatti_a10_guard_predefinito_upd_dlt | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_contatti_guard_predefinito()` |
| trg_contatti_a10_guard_predefinito_upd_dlt | BEFORE | DELETE | `EXECUTE FUNCTION anagrafiche.trgfn_contatti_guard_predefinito()` |
| trg_contatti_a10_unita_organizzative_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'unita_organizzative', 'attivo', 'unita_organizzativa_id', 'id')` |
| trg_contatti_a10_unita_organizzative_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'unita_organizzative', 'attivo', 'unita_organizzativa_id', 'id')` |
| trg_contatti_a20_set_default_contatto_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_contatti_set_default_contatto()` |
| trg_contatti_a20_set_default_contatto_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_contatti_set_default_contatto()` |
| trg_contatti_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_contatti_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_contatti_def_guard_email_azienda_negozio_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION anagrafiche.trgfn_contatti_guard_email_azienda_negozio()` |
| trg_contatti_def_guard_email_azienda_negozio_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_contatti_guard_email_azienda_negozio()` |
| trg_contatti_def_guard_soggetto_senza_contatti_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION anagrafiche.trgfn_contatti_guard_soggetto_senza_contatti()` |
| trg_contatti_def_guard_soggetto_senza_contatti_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_contatti_guard_soggetto_senza_contatti()` |
| trg_contatti_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_contatti_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
