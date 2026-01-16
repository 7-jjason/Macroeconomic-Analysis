# #############################################################################
# # Standardize (Subtract Means and Divide by SD) # 
# #############################################################################

stdBlocksMat <- lapply(blocksMat, function(mat) {
    apply(mat, 2, function(col) {
      (col - mean(col)) / sd(col)
    })
  })

# #############################################################################
# # Split into Training and Testing Data # 
# #############################################################################

# Set Parameters
test_proportion <- 0.25
rows <- nrow(standardMat)

# Calculate Sizes
# using round sets this to 0 ?
testSize <- rows * test_proportion # |>
# round(digits = 0)
trainSize <- rows - testSize

# Assign Training and Testing Data
matTest <- tail(standardMat, testSize)
matTrain <- head(standardMat, trainSize)

# #############################################################################
# # Compute Covariance Matrix # 
# #############################################################################

matTrainCov <- cov(matTrain)

# #############################################################################
# # Compute Eigenvalues and Eigenvectors of Covariance Matrix # 
# #############################################################################

eigens <- eigen(matTrainCov)

# already ordered and formatted as a feature vector
eigenvalues <- eigens$values
eigenvectors <- eigens$vectors

# #############################################################################
# # Compute Component Contribution to Percentage of Variance (information) # 
# #############################################################################

eigenvalues <- eigenvalues |>
  as.data.frame() |>
  mutate(contribution = eigenvalues / sum(eigenvalues))

# #############################################################################
# # Drop Components of Lesser Significance # 
# #############################################################################

# For now, because there's a natural break after the 10th eigenvalue 
# (jumps from n*e-01 to e*e--16)

# first n eigenvalues / eigenvectors (ranked in order of magnitude)
# doesn't change with or without filter, so filtered components aren't
# too important 

n <- 3

eigenvalues |>
  filter(row_number() <= n) |>
  summarize(sum(contribution))

eigenvectors <- eigenvectors[, 1:n]

# #############################################################################
# # Derive the New Data Set # 
# #############################################################################

# transpose feature vector (matrix with eigenvectors as rows, most significant
# eigenvecors at the top)
eigenvectors_t <- eigenvectors |>
  t() 

# transposed (original demeaned data set transposed)
matTrain_t <- matTrain |>
  t() 

# multiply the transposed feature vector by the mean adjusted data set 
# it misses training on pandemic period but multiplies it here? 
# eigenvectors doesn't have those dates (na.omit) but standardMat does
pca <- eigenvectors_t %*% matTrain_t |>
  t() |>
  cbind(data.frame(
    date = seq.Date(from = start_date,
                    to = pull(end_date - months(1)),
                    by = "1 month")
    )
  ) |>
  relocate(
    date,
    .before = 1
  )

# #############################################################################