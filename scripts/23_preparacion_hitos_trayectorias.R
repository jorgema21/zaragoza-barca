library(readr)
library(dplyr)
library(tibble)

hitos_deportivos <- tribble(
  ~id_hito, ~id_equipo, ~fecha, ~temporada, ~tipo, ~titulo, ~descripcion, ~criterio_fecha, ~url_fuente,
  "zgz_descenso_2013", "39", "2013-06-01", "2012-13",
  "descenso", "Descenso a Segunda",
  "El Zaragoza desciende a Segunda tras perder 1-3 contra el Atlético de Madrid.",
  "partido_decisivo",
  "https://www.realzaragoza.com/noticias/derrota-ante-el-atletico-por-1-3-que-supone-el-descenso",
  
  "zgz_promocion_2015", "39", "2015-06-21", "2014-15",
  "promocion", "Sin ascenso en la final",
  "Las Palmas gana 2-0 la vuelta de la final de promoción y deja al Zaragoza sin ascenso.",
  "partido_decisivo",
  "https://www.realzaragoza.com/noticias/el-real-zaragoza-cae-ante-las-palmas-por-dos-a-cero-y-dice-adios-al-ascenso",
  
  "zgz_promocion_2018", "39", "2018-06-09", "2017-18",
  "promocion", "Eliminado en semifinales",
  "El Zaragoza cae 1-2 ante el Numancia en la vuelta de las semifinales de promoción.",
  "partido_decisivo",
  "https://www.laliga.com/partido/temporada-2017-2018-laliga-1-2-3-r-zaragoza-cd-numancia-44",
  
  "zgz_promocion_2020", "39", "2020-08-16", "2019-20",
  "promocion", "El ascenso vuelve a escaparse",
  "El Elche elimina al Zaragoza en semifinales de promoción tras ganar 0-1 en La Romareda.",
  "partido_decisivo",
  "https://www.realzaragoza.com/noticias/el-real-zaragoza-cae-ante-el-elche-en-un-cruel-final",
  
  "zgz_descenso_2026", "39", "2026-05-24", "2025-26",
  "descenso", "Descenso a Primera Federación",
  "El empate 1-1 en Las Palmas certifica el descenso del Zaragoza a Primera Federación.",
  "partido_decisivo",
  "https://www.infobae.com/espana/agencias/2026/05/24/los-propietarios-del-real-zaragoza-empiezan-a-poner-las-bases-de-un-proyecto-de-ascenso/",
  
  "bar_liga_2013", "1", "2013-05-11", "2012-13",
  "titulo_liga", "Campeón de Liga",
  "El empate del Real Madrid ante el Espanyol asegura el título al Barcelona.",
  "titulo_matematico",
  "https://www.fcbarcelona.es/es/club/noticias/3345713/tercer-doblete-de-ligas-en-la-historia-del-club/featured",
  
  "bar_liga_2015", "1", "2015-05-17", "2014-15",
  "titulo_liga", "Campeón de Liga",
  "El Barcelona asegura el título con su victoria en el campo del Atlético de Madrid.",
  "titulo_matematico",
  "https://www.fcbarcelona.es/es/club/noticias/3345713/tercer-doblete-de-ligas-en-la-historia-del-club/featured",
  
  "bar_liga_2016", "1", "2016-05-14", "2015-16",
  "titulo_liga", "Campeón de Liga",
  "El Barcelona gana 0-3 en Granada y asegura el campeonato en la última jornada.",
  "titulo_matematico",
  "https://www.laliga.com/noticias/el-fc-barcelona-campeon-de-la-liga-bbva-201516",
  
  "bar_liga_2018", "1", "2018-04-29", "2017-18",
  "titulo_liga", "Campeón de Liga",
  "El Barcelona se proclama campeón de Liga en la temporada 2017/18.",
  "titulo_matematico",
  "https://www.fcbarcelona.es/es/noticias/704108/este-lunes-rua-de-campeones-de-liga-y-copa-por-las-calles-de-barcelona/amp",
  
  "bar_liga_2019", "1", "2019-04-27", "2018-19",
  "titulo_liga", "Campeón de Liga",
  "La victoria ante el Levante asegura el título al Barcelona con tres partidos por disputar.",
  "titulo_matematico",
  "https://www.fcbarcelona.es/es/noticias/1196234/campeones-de-liga",
  
  "bar_tercero_2021", "1", "2021-05-22", "2020-21",
  "posicion_final", "Tercero en Liga",
  "El Barcelona termina tercero, su peor puesto final entre 2012/13 y 2025/26.",
  "ultimo_partido_liga",
  "https://www.fcbarcelona.es/es/noticias/2153616/eibar-fc-barcelona-griezmann-cierra-la-liga-con-victoria-0-1",
  
  "bar_liga_2023", "1", "2023-05-14", "2022-23",
  "titulo_liga", "Campeón de Liga",
  "El Barcelona asegura el campeonato en el campo del Espanyol.",
  "titulo_matematico",
  "https://www.fcbarcelona.es/es/news/3344756",
  
  "bar_liga_2025", "1", "2025-05-15", "2024-25",
  "titulo_liga", "Campeón de Liga",
  "El Barcelona gana 0-2 al Espanyol y asegura el título a falta de dos jornadas.",
  "titulo_matematico",
  "https://www.laliga.com/es-US/noticias/el-fc-barcelona-se-proclama-campeon-de-laliga-ea-sports-2024-25",
  
  "bar_liga_2026", "1", "2026-05-10", "2025-26",
  "titulo_liga", "Campeón de Liga",
  "El Barcelona asegura el título al ganar 2-0 al Real Madrid.",
  "titulo_matematico",
  "https://www.fcbarcelona.es/es/futbol/primer-equipo/noticias/4501689/fc-barcelona-real-madrid-un-clasico-y-una-liga-para-flick-2-0"
)

hitos_personas <- tribble(
  ~id_hito, ~id_equipo, ~fecha, ~temporada, ~tipo, ~titulo, ~descripcion, ~criterio_fecha, ~url_fuente,
  "bar_xavi_salida_2015", "1", "2015-05-21", "2014-15",
  "salida_jugador", "Xavi anuncia su marcha",
  "Xavi anuncia que dejará el Barcelona al terminar la temporada.",
  "anuncio",
  "https://www.laliga.com/noticias/es-el-momento-de-irme-del-fc-barcelona",
  
  "bar_iniesta_salida_2018", "1", "2018-04-27", "2017-18",
  "salida_jugador", "Iniesta anuncia su marcha",
  "Iniesta anuncia que dejará el Barcelona al finalizar el curso.",
  "anuncio",
  "https://www.fcbarcelona.com/en/football/first-team/news/703976",
  
  "bar_messi_salida_2021", "1", "2021-08-05", "2021-22",
  "salida_jugador", "El Barcelona anuncia la salida de Messi",
  "El club comunica que Messi no continuará; su última temporada como jugador azulgrana fue 2020/21.",
  "anuncio",
  "https://www.fcbarcelona.es/es/noticias/2207655/leo-messi-no-seguira-ligado-al-fc-barcelona/amp",
  
  "zgz_zapater_regreso_2016", "39", "2016-06-19", "2016-17",
  "regreso_jugador", "Zapater vuelve al Zaragoza",
  "Se anuncia el regreso de Zapater para la temporada 2016/17; será presentado al día siguiente.",
  "anuncio",
  "https://www.heraldo.es/noticias/deportes/futbol/real-zaragoza/2016/06/19/el-real-zaragoza-hace-oficial-fichaje-zapater-918293-611027.amp.html",
  
  "zgz_zapater_despedida_2023", "39", "2023-05-26", "2022-23",
  "salida_jugador", "La despedida de Zapater",
  "Zapater disputa su último partido con el Zaragoza y recibe el homenaje de La Romareda.",
  "ultimo_partido_y_homenaje",
  "https://www.laliga.com/videos/el-homenaje-del-real-zaragoza-a-alberto-zapater-en-su-despedida",
  
  "zgz_cani_regreso_2016", "39", "2016-07-06", "2016-17",
  "regreso_jugador", "Cani vuelve al Zaragoza",
  "Se anuncia el regreso de Cani para la temporada 2016/17.",
  "anuncio",
  "https://aupazaragoza.com/articulo/cani-ficha-real-zaragoza",
  
  "zgz_cani_retirada_2017", "39", "2017-07-04", "2016-17",
  "retirada_jugador", "Cani se retira",
  "Cani anuncia su retirada tras disputar la temporada 2016/17 con el Zaragoza.",
  "anuncio",
  "https://www.aragondigital.es/articulo/deportes/cani-cuelga-botas/20170704201600567894.html",
  
  "zgz_victor_regreso_2018", "39", "2018-12-17", "2018-19",
  "regreso_entrenador", "Víctor Fernández regresa al banquillo",
  "El club anuncia un principio de acuerdo para el regreso de Víctor Fernández.",
  "principio_de_acuerdo",
  "https://www.realzaragoza.com/noticias/principio-de-acuerdo-para-la-incorporacion-de-victor-fernandez-como-nuevo-entrenador",
  
  "zgz_victor_salida_2020", "39", "2020-08-18", "2019-20",
  "salida_entrenador", "Final de la tercera etapa de Víctor",
  "Víctor Fernández anuncia su salida después de la eliminación en la promoción de 2019/20.",
  "anuncio",
  "https://www.europapress.es/deportes/futbol-00162/noticia-victor-fernandez-abandona-real-zaragoza-20200818125147.html",
  
  "zgz_victor_regreso_2024", "39", "2024-03-11", "2023-24",
  "regreso_entrenador", "Cuarta etapa de Víctor Fernández",
  "El Zaragoza anuncia el regreso de Víctor Fernández como entrenador.",
  "anuncio",
  "https://www.eldesmarque.com/futbol/20240311/victor-fernandez-vuelve-real-zaragoza_18_017178914.html",
  
  "zgz_victor_salida_2024", "39", "2024-12-18", "2024-25",
  "salida_entrenador", "Final de la cuarta etapa de Víctor",
  "Se oficializa la dimisión de Víctor Fernández como entrenador del Zaragoza.",
  "oficializacion_salida",
  "https://www.europapress.es/deportes/futbol-00162/noticia-victor-fernandez-deja-ser-entrenador-real-zaragoza-20241218144422.html",
  
  "zgz_ander_regreso_2026", "39", "2026-07-14", "2026-27",
  "regreso_jugador", "Ander Herrera vuelve al Zaragoza",
  "Se anuncia el regreso de Ander Herrera, que firma por una temporada.",
  "anuncio",
  "https://www.abc.com.py/deportes/futbol/internacional/2026/07/14/ander-herrera-ex-del-athletic-boca-y-manchester-united-regresa-al-real-zaragoza/?outputType=amp"
)

hitos_institucionales <- tribble(
  ~id_hito, ~id_equipo, ~fecha, ~temporada, ~tipo, ~titulo, ~descripcion, ~criterio_fecha, ~url_fuente,
  "zgz_propiedad_2014", "39", "2014-07-24", "2014-15",
  "propiedad", "La Fundación Zaragoza 2032 toma el relevo",
  "Se firma el traspaso de la mayoría accionarial a la Fundación Zaragoza 2032.",
  "firma_operacion",
  "https://www.heraldo.es/noticias/deportes/futbol/real-zaragoza/2014/07/25/el-nuevo-consejo-del-real-zaragoza-pide-union-y-sacrificio-286823.html",
  
  "zgz_lapetra_presidencia_2014", "39", "2014-07-25", "2014-15",
  "presidencia", "Nuevo consejo presidido por Lapetra",
  "El nuevo consejo de administración celebra su primera reunión con Christian Lapetra como presidente.",
  "primera_reunion_consejo",
  "https://www.heraldo.es/noticias/deportes/futbol/real-zaragoza/2014/07/25/el-nuevo-consejo-del-real-zaragoza-pide-union-y-sacrificio-286823.html",
  
  "zgz_lapetra_dimision_2022", "39", "2022-02-19", "2021-22",
  "presidencia", "Lapetra presenta su dimisión",
  "Christian Lapetra presenta al consejo su renuncia inmediata e irrevocable a la presidencia.",
  "presentacion_dimision",
  "https://www.heraldo.es/noticias/deportes/futbol/real-zaragoza/2022/02/20/christian-lapetra-dimite-como-presidente-del-real-zaragoza-1554360.html",
  
  "zgz_mas_presidencia_2022", "39", "2022-05-24", "2021-22",
  "propiedad_y_presidencia", "Jorge Mas encabeza la nueva etapa",
  "Se firma la compraventa y Jorge Mas figura como presidente del nuevo consejo.",
  "firma_y_comunicacion",
  "https://as.com/futbol/2022/05/24/segunda/1653411514_740049.html",
  
  "zgz_junta_2022", "39", "2022-06-27", "2021-22",
  "consejo", "Ratificación de la nueva etapa",
  "La junta de accionistas formaliza la nueva estructura institucional y ratifica los nombramientos.",
  "junta_accionistas",
  "https://www.heraldo.es/noticias/deportes/futbol/real-zaragoza/2022/06/27/jorge-mas-asume-la-presidencia-del-real-zaragoza-1584217.html",
  
  "zgz_again_gestion_2026", "39", "2026-07-14", "2026-27",
  "gestion", "A.GAIN asume la gestión",
  "Se anuncia el proyecto de A.GAIN y la asunción de la gestión del club, antes de la firma definitiva de la operación.",
  "anuncio_y_asuncion_gestion",
  "https://www.realzaragoza.com/noticias/again-rubrica-la-operacion-para-convertirse-en-accionista-mayoritario-del-real-zaragoza",
  
  "zgz_again_propiedad_2026", "39", "2026-11-04", "2026-27",
  "propiedad", "Firma de la operación de A.GAIN",
  "El club comunica la firma definitiva por la que A.GAIN se convierte en accionista mayoritario; quedan actuaciones previstas para la junta de diciembre.",
  "firma_operacion",
  "https://www.realzaragoza.com/noticias/again-rubrica-la-operacion-para-convertirse-en-accionista-mayoritario-del-real-zaragoza",
  
  "bar_bartomeu_relevo_2014", "1", "2014-01-23", "2013-14",
  "presidencia", "Bartomeu releva a Rosell",
  "Bartomeu asume la presidencia tras la dimisión de Sandro Rosell.",
  "relevo_presidencial",
  "https://www.fcbarcelona.es/es/noticias/672566/josep-maria-bartomeu-i-floreta-2014-2020",
  
  "bar_gestora_2015", "1", "2015-06-09", "2014-15",
  "gestora", "Gestora durante el proceso electoral",
  "Se constituye una Comisión Gestora para preparar las elecciones de julio.",
  "constitucion_gestora",
  "https://www.fcbarcelona.es/es/club/history/presidents",
  
  "bar_bartomeu_posesion_2015", "1", "2015-07-20", "2015-16",
  "presidencia", "Bartomeu toma posesión",
  "Bartomeu recibe los poderes de la gestora tras ganar las elecciones del 18 de julio.",
  "toma_posesion",
  "https://www.estadiodeportivo.com/futbol-primera-division/2015/07/20/bartomeu-toma-posesion-como-presidente-del-barcelona/45270.html",
  
  "bar_bartomeu_dimision_2020", "1", "2020-10-27", "2020-21",
  "presidencia", "Dimisión de Bartomeu y su junta",
  "Bartomeu anuncia su dimisión y la de toda la junta directiva.",
  "anuncio_dimision",
  "https://www.fcbarcelona.es/es/noticias/672566/josep-maria-bartomeu-i-floreta-2014-2020",
  
  "bar_tusquets_gestora_2020", "1", "2020-10-28", "2020-21",
  "gestora", "Tusquets preside la Comisión Gestora",
  "Carles Tusquets asume la presidencia de la Comisión Gestora tras la dimisión de la junta.",
  "asuncion_cargo",
  "https://www.fcbarcelona.es/es/club/noticias/1878923/los-integrantes-de-la-comision-gestora-del-fc-barcelona",
  
  "bar_laporta_posesion_2021", "1", "2021-03-17", "2020-21",
  "presidencia", "Laporta vuelve a la presidencia",
  "Laporta toma posesión tras ganar las elecciones del 7 de marzo y recibe el relevo de la gestora.",
  "toma_posesion",
  "https://www.fcbarcelona.es/es/futbol/primer-equipo/noticias/2070667",
  
  "bar_yuste_presidencia_2026", "1", "2026-02-09", "2025-26",
  "presidencia", "Yuste asume la presidencia",
  "Rafael Yuste asume la presidencia durante el periodo electoral, hasta el inicio del nuevo mandato en julio.",
  "asuncion_cargo",
  "https://www.fcbarcelona.es/es/club/noticias/4505890/rafael-yuste-no-tomaremos-ninguna-decision-que-ponga-al-barca-en-riesgo",
  
  "bar_laporta_posesion_2026", "1", "2026-07-01", "2026-27",
  "presidencia", "Nuevo mandato de Laporta",
  "Laporta toma posesión y recibe el relevo de la junta presidida por Rafael Yuste.",
  "toma_posesion",
  "https://www.fcbarcelona.es/es/club/noticias/4529331/joan-laporta-toma-posesin-de-la-presidencia-del-fc-barcelona"
)

hitos_trayectorias <- bind_rows(
  hitos_deportivos |>
    mutate(
      grupo_hito = "deportivo",
      uso_previsto = "anotacion_y_consulta"
    ),
  hitos_personas |>
    mutate(
      grupo_hito = "personas",
      uso_previsto = "consulta"
    ),
  hitos_institucionales |>
    mutate(
      grupo_hito = "institucional",
      uso_previsto = "consulta"
    )
) |>
  mutate(
    fecha = as.Date(fecha),
    equipo = case_when(
      id_equipo == "1" ~ "Barcelona",
      id_equipo == "39" ~ "Zaragoza"
    ),
    estado_texto = "borrador",
    fecha_revision_fuentes = as.Date("2026-12-11")
  ) |>
  arrange(fecha, id_hito) |>
  select(
    id_hito, id_equipo, equipo, fecha, temporada,
    grupo_hito, tipo, titulo, descripcion,
    criterio_fecha, uso_previsto, estado_texto,
    url_fuente, fecha_revision_fuentes
  )

trayectorias_grafico <- read_csv(
  "data/clean/trayectorias_grafico.csv",
  col_types = cols(.default = col_character())
)

hitos_sin_temporada <- hitos_trayectorias |>
  anti_join(
    trayectorias_grafico |>
      distinct(id_equipo, temporada),
    by = c("id_equipo", "temporada")
  )

stopifnot(
  nrow(hitos_trayectorias) == 41L,
  anyDuplicated(hitos_trayectorias$id_hito) == 0L,
  !anyNA(hitos_trayectorias),
  all(hitos_trayectorias$titulo != ""),
  all(grepl("^https://", hitos_trayectorias$url_fuente)),
  nrow(hitos_sin_temporada) == 0L,
  sum(hitos_trayectorias$grupo_hito == "deportivo") == 14L,
  sum(hitos_trayectorias$grupo_hito == "personas") == 12L,
  sum(hitos_trayectorias$grupo_hito == "institucional") == 15L,
  all(
    hitos_trayectorias$uso_previsto[
      hitos_trayectorias$grupo_hito == "deportivo"
    ] == "anotacion_y_consulta"
  ),
  all(
    hitos_trayectorias$uso_previsto[
      hitos_trayectorias$grupo_hito != "deportivo"
    ] == "consulta"
  )
)

dir.create(
  "data/manual",
  recursive = TRUE,
  showWarnings = FALSE
)

write_csv(
  hitos_trayectorias,
  "data/manual/hitos_trayectorias.csv"
)

hitos_trayectorias |>
  count(grupo_hito, uso_previsto) |>
  print(n = Inf, width = Inf)