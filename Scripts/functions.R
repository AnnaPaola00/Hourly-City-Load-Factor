# ============================================================
# R/functions.R
# Shared utility functions used across the project notebooks.
# Sourced at the top of each .Rmd with: source("R/functions.R")
# ============================================================

# ------------------------------------------------------------
# Part 1 (EDA) — data loading
# ------------------------------------------------------------

# Load the hourly load factor dataset.
# Path is relative to the project root, so it works on any
# group member's machine as long as the .Rproj is opened.
load_load_factor <- function() {
  read.csv("Data/hourly_load_factor.csv", stringsAsFactors = FALSE)
}

# ------------------------------------------------------------
# Save the current plot to Output/figures/ as a PDF.
# Call it right AFTER drawing a plot.
# Example:
#   hist(lf$load_factor, ...)
#   save_pdf("histogram")
# ------------------------------------------------------------
save_pdf <- function(name, width = 7, height = 5) {
  dir.create("Output/figures", recursive = TRUE, showWarnings = FALSE)
  file <- file.path("Output", "figures", paste0(name, ".pdf"))
  dev.copy2pdf(file = file, width = width, height = height)
}

# ------------------------------------------------------------
# Parts 3-4
# ------------------------------------------------------------
# Get the saved mixture fit for a specific number of components.
get_mixture_fit <- function(mixture_fits, H) {
  possible_names <- c(paste0("H_", H), paste0("H", H), as.character(H))
  for (name in possible_names) {
    if (!is.null(mixture_fits[[name]])) {
      return(mixture_fits[[name]])
    }
  }
  stop(paste("Could not find saved mixture fit for H =", H))
}

# Extract posterior samples for a Beta mixture model.
extract_mixture_samples <- function(fit, H) {
  samples <- as.matrix(fit)
  S <- nrow(samples)
  
  pi_mat <- matrix(NA_real_, nrow = S, ncol = H)
  a_mat  <- matrix(NA_real_, nrow = S, ncol = H)
  b_mat  <- matrix(NA_real_, nrow = S, ncol = H)
  
  for (h in 1:H) {
    pi_mat[, h] <- samples[, paste0("pi[", h, "]")]
    a_mat[, h]  <- samples[, paste0("a[", h, "]")]
    b_mat[, h]  <- samples[, paste0("b[", h, "]")]
  }
  
  pi_mat <- pmax(pi_mat, 1e-12)
  pi_mat <- pi_mat / rowSums(pi_mat)
  
  list(samples = samples, pi = pi_mat, a = a_mat, b = b_mat)
}


# compute relabelling given a key, and move the corresponding groups
relabel_by <- function(samp_mat, H, key_cols, move_groups) {
  out <- samp_mat
  for (i in seq_len(nrow(samp_mat))) {
    o <- order(samp_mat[i, key_cols])
    for (g in move_groups) out[i, g] <- samp_mat[i, g[o]]
  }
  out
}

