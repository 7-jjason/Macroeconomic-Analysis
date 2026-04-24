# #############################################################################
# # Standardize # 
# #############################################################################

stdBlocksMat <- lapply(blocksMat, function(mat) {
  dates <- select(mat, date)
  
  mat <- mat |>
    as.data.frame() |>
    select(-date) |>
    as.matrix() |>
    apply(2, function(col) {
      (col - mean(col, na.rm = TRUE)) / sd(col, na.rm = TRUE)
    })
  
  mat <- bind_cols(date = dates, mat)
  })

# #############################################################################
# # Split into Training and Testing Data # 
# #############################################################################

portioned_date <- lapply(blocks, function(x) {
  x |>
    filter(date >= startDate & date < end_date) |>
    portion_date(date = date, prop = 0.80)
})


stdBlocksMatList <- testNtrain(data = stdBlocksMat, train_proportion = 0.80)
stdBlocksMatTrain <- stdBlocksMatList[[1]]
stdBlocksMatTest <- stdBlocksMatList[[2]]

# #############################################################################
# # Compute Covariance Matrix # 
# #############################################################################

stdBlocksMatTrainCov <- lapply(stdBlocksMatTrain, function(x) cov(x[, sapply(x, is.numeric)])) 

# #############################################################################
# # Compute Eigenvalues and Eigenvectors of Covariance Matrix # 
# #############################################################################

eigens <- lapply(stdBlocksMatTrainCov, eigen)

# already ordered and formatted as a feature vector
eigenvalues <- lapply(eigens, function(x) {x$values})
eigenvectors <- lapply(eigens, function(x) {x$vectors})

# #############################################################################
# # Compute Component Contribution to Percentage of Variance (information) # 
# #############################################################################

eigenvalues <- lapply(eigenvalues, function(x) {
  total = sum(x)
  as.data.frame(x) %>%
    mutate(contributions = x / total) |>
    rename("eigenvalues" = "x")
})

# #############################################################################
# # Drop Components of Lesser Significance # 
# #############################################################################

# For now, because there's a natural break after the 10th eigenvalue 
# (jumps from n*e-01 to e*e--16)

# first n eigenvalues / eigenvectors (ranked in order of magnitude)
# doesn't change with or without filter, so filtered components aren't
# too important 

n <- 1

eigenvectors <- lapply(eigenvectors, function(x) {x[, 1:n]})

# #############################################################################
# # Derive the New Data Set # 
# #############################################################################

# transpose feature vector (matrix with eigenvectors as rows, most significant
# eigenvecors at the top)
eigenvectors_t <- lapply(eigenvectors, t)

# transposed (original demeaned data set transposed)
stdBlocksMatTrain_t <- lapply(stdBlocksMatTrain, t)

stdBlocksMatTrain_t <- lapply(stdBlocksMatTrain_t, function(x) {
  mat <- x[rownames(x) != "date", ]  # remove date row
  matrix(as.numeric(mat), nrow = nrow(mat), dimnames = list(rownames(mat), colnames(mat)))
})

pca <- mapply('%*%', eigenvectors_t, stdBlocksMatTrain_t, SIMPLIFY = FALSE)
factorLoadingsList <- lapply(pca, function(mat) {
  mat |>
    t()
  })

# #############################################################################
# # Reshape Data # 
# #############################################################################

factorLoadingsList <- lapply(names(factorLoadingsList), function(name) {
  mat <- factorLoadingsList[[name]]
  colnames(mat) <- paste0(name, "_", seq_len(ncol(mat)))
  mat
})

factorLoadingsWide <- do.call(cbind, factorLoadingsList) |>
  as.data.frame() |> 
  cbind(data.frame(
    date = seq.Date(from = startDate,
                    to = yearmonth(portioned_date[[1]]),
                    by = "1 month")
  )) |>
  relocate(date, .before = 1) |>
  as_tsibble()

factorLoadingsLong <- pivot_longer(
  factorLoadingsWide,
  cols = -date,
  names_to = "factor",
  values_to = "value"
)

# #############################################################################