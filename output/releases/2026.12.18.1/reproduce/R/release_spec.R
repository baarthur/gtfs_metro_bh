# Change the release ID when intentionally producing a different finalized edition.
release_spec <- function() {
  list(
    release_id = "2026.12.18.1",
    feeds = list(
      main = list(zip_name = "metro_bh.zip",
                  periods = c("l1_only", "nova_suica", "assisted", "commercial_weekday", "current"),
                  description = "Reconstrução modelada de 2026 e extensão da rede até dezembro de 2027"),
      future = list(zip_name = "metro_bh_future.zip", periods = "future",
                    description = "Projeção não oficial da L2 completa desde 01/01/2028 até 2031")
    ),
    limitations = c(
      "Feed não oficial. Tempos, plataformas e transferências são estimativas.",
      "A L2 é representada desde 04/07/2026; primeiro serviço em 06/07 (dias úteis).",
      "Não representa fechamentos pontuais de obras/manutenção.",
      "L1 mantém frequências modeladas herdadas; não reconstrói todas as exceções de feriados.",
      "2027 estende a rede selecionada; 01/01/2028 é hipótese de abertura da L2 completa.",
      "2024 e 2025 ficam para reconstrução posterior de fases prolongadas de reforma."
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
