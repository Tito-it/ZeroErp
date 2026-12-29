// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: le voci di menu di chi e' entrato, uguali in ogni layout: lingua,
//        tema, «Informazioni» (licenza e codice sorgente, AGPL §13), uscita.
//        Ognuna e' un computed `{ label, icon, command }`: il chiamante le
//        mette nel suo menu, nel suo ordine e con la sua classe.
// Note: regola del 2 (ok Tid, 2026-12-29): erano in `AppTopbar` e, uguali, in
//       `AreaClientiLayout`.
//       ⚠️ Chi usa `informazioni` monta `<InformazioniDialog>` legato a
//       `informazioniVisibile`: un composable non rende niente.
//       ⛔ `SicurezzaView` esce per conto suo, e non e' una copia: sta fuori dai
//       layout e il rifiuto lo scrive nella pagina, non in un toast.
// ------------------------------------------------------------
import { computed, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import { useRouter } from 'vue-router'
import { useAuthStore } from '../../stores/auth'
import { useUiStore } from '../../stores/ui'
import { MANAGE_ICONS } from '../constants'
import { setAppLanguage, SUPPORTED_LOCALES } from '../i18n'
import { useNotify } from './useNotify'

export function useVociUtente() {
  const { t, locale } = useI18n()
  const router = useRouter()
  const auth = useAuthStore()
  const ui = useUiStore()
  const notify = useNotify()

  const informazioniVisibile = ref(false)

  async function esci() {
    // `false` = la sessione è ancora aperta: si resta qui e lo si dice.
    if (await auth.logout()) router.push('/login')
    else notify.error(t('auth.logout_non_completato'))
  }

  // Scopo: passa alla prossima lingua di SUPPORTED_LOCALES. La persiste
  //        `setAppLanguage`, che prima carica il chunk delle traduzioni; le
  //        chiamate successive mandano l'Accept-Language nuovo (`core/api.js`),
  //        che popola la GUC `myapp.user_language`.
  function cambiaLingua() {
    const i = SUPPORTED_LOCALES.indexOf(locale.value)
    return setAppLanguage(SUPPORTED_LOCALES[(i + 1) % SUPPORTED_LOCALES.length])
  }

  const lingua = computed(() => ({
    label: `${t('common.language')} · ${locale.value.toUpperCase()}`,
    icon: MANAGE_ICONS.LINGUA,
    command: () => cambiaLingua(),
  }))
  const tema = computed(() => ({
    label: ui.isDark ? t('common.light_mode') : t('common.dark_mode'),
    icon: ui.isDark ? MANAGE_ICONS.TEMA_CHIARO : MANAGE_ICONS.TEMA_SCURO,
    command: () => ui.toggleDarkMode(),
  }))
  const informazioni = computed(() => ({
    label: t('informazioni.titolo'),
    icon: MANAGE_ICONS.INFORMAZIONI,
    command: () => { informazioniVisibile.value = true },
  }))
  const uscita = computed(() => ({
    label: t('auth.logout'),
    icon: MANAGE_ICONS.LOGOUT,
    command: () => esci(),
  }))

  return { lingua, tema, informazioni, uscita, informazioniVisibile, esci }
}
