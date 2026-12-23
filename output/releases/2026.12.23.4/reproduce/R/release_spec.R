# Change the release ID when intentionally producing a different finalized edition.
release_spec <- function() {
  list(
    release_id = "2026.12.23.4",
    feeds = list(
      historical_2024 = list(zip_name = "metro_bh_2024.zip", periods = character(), description = "Reconstrução modelada de 2024, Eldorado–Vilarinho"),
      historical_2025 = list(zip_name = "metro_bh_2025.zip", periods = character(), description = "Reconstrução modelada de 2025, Eldorado–Vilarinho"),
      main = list(zip_name = "metro_bh.zip",
                  periods = c("l1_only", "nova_suica", "assisted", "commercial_weekday", "current"),
                  description = "Reconstrução modelada de 2026 e extensão da rede até dezembro de 2027"),
      future = list(zip_name = "metro_bh_future.zip", periods = "future",
                    description = "Projeção não oficial da L2 completa desde 01/01/2028 até 2031")
    ),
    limitations = c(
      "Feed não oficial. Tempos, plataformas e transferências são estimativas.",
      "A L2 é representada desde 04/07/2026; primeiro serviço em 06/07 (dias úteis).",
      "2026 em diante: não representa fechamentos pontuais de obras/manutenção.",
      "2026 em diante: L1 mantém frequências modeladas herdadas; não reconstrói todas as exceções de feriados.",
      "2027 estende a rede selecionada; 01/01/2028 é hipótese de abertura da L2 completa.",
      "2024–2025: fases documentadas e serviço habitual como hipótese nas lacunas; não é histórico completo.",
      "Históricos: extras/retornos e partidas estimados; julho/2025 usa 7,5 minutos como média agregada, não espaçamento uniforme.",
      "Históricos: velocidade comercial assumida de 39,5 km/h, sem reduções históricas adicionais.",
      "Feriados históricos: calendário BH/nacional aplicado à linha como hipótese; sem tratar pontos facultativos como feriados."
    )
  )
}

check_release_spec <- function(release, spec) {
  stopifnot(length(release$release_id) == 1L,
            grepl("^[0-9]+([.][0-9]+)*$", release$release_id),
            !anyDuplicated(vapply(release$feeds, `[[`, "", "zip_name")))
  labels <- unlist(lapply(release$feeds, `[[`, "periods"), use.names = FALSE)
  stopifnot(length(labels) > 0L, all(labels %in% spec$periods$label), !anyDuplicated(labels))
  invisible(release)
}
